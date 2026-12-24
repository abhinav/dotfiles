const std = @import("std");
const Io = std.Io;
const builtin = @import("builtin");

pub fn main(init: std.process.Init.Minimal) !u8 {
    var args_iter = init.args.iterate();
    _ = args_iter.skip(); // program name

    const tty_path: [:0]const u8 = args_iter.next() orelse {
        std.log.err("usage: is_vim <tty> [pane-pid]", .{});
        return 1;
    };
    const pane_pid = args_iter.next();

    var threaded: Io.Threaded = .init_single_threaded;
    var processes = try ProcessesByTty.open(threaded.io(), tty_path, pane_pid);
    defer processes.deinit();

    while (try processes.next()) |process| {
        if (process.state != .active) continue;
        // Git can lead the foreground group while its Vim child handles input.
        const foreground_group = process.foreground_group orelse continue;
        if (process.process_group != foreground_group) continue;
        if (isVimName(process.name)) return 0;
    }
    return 1;
}

fn isVimName(name: []const u8) bool {
    // gvim => vim
    const without_gui_prefix = std.mem.cutPrefix(u8, name, "g") orelse name;

    // vimdiff => vim
    const base = std.mem.cutSuffix(u8, without_gui_prefix, "diff") orelse without_gui_prefix;

    for ([_][]const u8{ "view", "vi", "vim", "nvi", "nvim" }) |vim_name| {
        if (std.mem.eql(u8, base, vim_name)) return true;
    }
    return false;
}

const ProcessInfo = struct {
    /// Name of the process.
    /// Valid until next() is called again.
    name: []const u8,

    process_group: u32,
    foreground_group: ?u32,

    /// Active includes sleeping processes
    /// that can resume reading the terminal.
    state: enum { active, stopped, exited },
};

const ProcessesByTty = struct {
    const Impl = switch (builtin.os.tag) {
        .macos => MacOsProcessesByTty,
        .linux => LinuxProcessesByTty,
        else => @compileError("unsupported platform " ++ @tagName(builtin.os.tag)),
    };

    inner: Impl,

    pub fn open(io: Io, tty_path: [:0]const u8, pane_pid: ?[]const u8) !ProcessesByTty {
        return .{
            .inner = try (switch (Impl) {
                MacOsProcessesByTty => Impl.open(tty_path),
                LinuxProcessesByTty => Impl.open(io, tty_path, pane_pid),
                else => unreachable,
            }),
        };
    }

    pub fn next(self: *ProcessesByTty) !?ProcessInfo {
        return self.inner.next();
    }

    pub fn deinit(self: *ProcessesByTty) void {
        if (Impl == LinuxProcessesByTty) {
            self.inner.deinit();
        }
    }
};

/// Uses libproc to identify processes.
pub const MacOsProcessesByTty = struct {
    const c = @import("macos_c");

    tty_device: u32,
    pid_count: usize = 0,
    index: usize = 0,

    // proc_listpids offers no pagination,
    // so request 128 matches and hope that's enough.
    pids: [128]c_int = undefined,

    // Information for the last process returned by next.
    process_info: c.struct_proc_bsdinfo = undefined,

    pub fn open(tty_path: [:0]const u8) !MacOsProcessesByTty {
        var stat_info: c.struct_stat = undefined;
        if (c.stat(tty_path.ptr, &stat_info) != 0) {
            std.log.err("unable to inspect {s}", .{tty_path});
            return error.Stat; // TODO: more error details?
        }

        // Preserve the device ID bits
        // from stat's signed dev_t for libproc.
        var processes: MacOsProcessesByTty = .{
            .tty_device = @bitCast(stat_info.st_rdev),
        };

        // Look for processes attached to the tty.
        const pid_bytes = c.proc_listpids(
            c.PROC_TTY_ONLY,
            processes.tty_device,
            &processes.pids,
            @sizeOf(@TypeOf(processes.pids)),
        );
        if (pid_bytes > 0) {
            processes.pid_count = @as(usize, @intCast(pid_bytes)) / @sizeOf(c_int);
        }
        return processes;
    }

    pub fn next(self: *MacOsProcessesByTty) !?ProcessInfo {
        const info = &self.process_info;
        const info_size = @sizeOf(c.struct_proc_bsdinfo);
        while (self.index < self.pid_count) {
            const pid = self.pids[self.index];
            self.index += 1;

            const info_bytes = c.proc_pidinfo(pid, c.PROC_PIDTBSDINFO, 0, info, info_size);
            if (info_bytes != info_size or info.e_tdev != self.tty_device) {
                // A process can exit or change terminals
                // after the PID snapshot, so check again at iteration time.
                continue;
            }

            const foreground_group: i32 = @bitCast(info.e_tpgid);
            return .{
                .name = std.mem.sliceTo(std.mem.asBytes(&info.pbi_comm), 0),
                .process_group = info.pbi_pgid,
                .foreground_group = if (foreground_group > 0) @intCast(foreground_group) else null,
                .state = switch (info.pbi_status) {
                    c.SSTOP => .stopped,
                    c.SZOMB => .exited,
                    else => .active,
                },
            };
        }
        return null;
    }
};

/// Scans /proc/.. for matching processes.
pub const LinuxProcessesByTty = struct {
    const linux = std.os.linux;

    io: Io,
    proc_dir: Io.Dir,
    entries: Io.Dir.Iterator,
    tty_number: u32,
    pane_pid_hint: ?u32,
    stat_buffer: [4096]u8 = undefined,

    pub fn open(io: Io, tty_path: [:0]const u8, pane_pid: ?[]const u8) !LinuxProcessesByTty {
        var tty_stat: linux.Statx = undefined;
        const result = linux.statx(linux.AT.FDCWD, tty_path.ptr, 0, .{
            .TYPE = true,
        }, &tty_stat);
        if (linux.errno(result) != .SUCCESS) return error.Stat;

        const proc_dir = try Io.Dir.openDirAbsolute(io, "/proc", .{ .iterate = true });
        // /proc/<pid>/stat packs the major
        // between the minor's low and high bits.
        const tty_number =
            (tty_stat.rdev_minor & 0xff) |
            (tty_stat.rdev_major << 8) |
            ((tty_stat.rdev_minor & ~@as(u32, 0xff)) << 12);

        return .{
            .io = io,
            .proc_dir = proc_dir,
            .entries = proc_dir.iterateAssumeFirstIteration(),
            .tty_number = tty_number,
            .pane_pid_hint = if (pane_pid) |pid| std.fmt.parseUnsigned(u32, pid, 10) catch null else null,
        };
    }

    pub fn next(self: *LinuxProcessesByTty) !?ProcessInfo {
        if (self.pane_pid_hint) |pane_pid| {
            self.pane_pid_hint = null;
            const leader = self.readForegroundLeader(pane_pid) catch null;
            if (leader) |process| return process;
        }

        while (try self.entries.next(self.io)) |entry| {
            // Look for /proc/<pid>/stat.
            const pid = std.fmt.parseInt(u32, entry.name, 10) catch continue;
            const process = self.readProcessInfo(pid) catch |err| switch (err) {
                error.FileNotFound, error.AccessDenied, error.PermissionDenied => continue,
                else => return err,
            };

            if (process != null) return process;
        }
        return null;
    }

    pub fn deinit(self: *LinuxProcessesByTty) void {
        self.proc_dir.close(self.io);
    }

    fn readForegroundLeader(self: *LinuxProcessesByTty, pane_pid: u32) !?ProcessInfo {
        const pane_record = try self.readProcessInfo(pane_pid);
        const pane = pane_record orelse return null;
        const leader_pid = pane.foreground_group orelse return null;

        if (leader_pid == pane_pid) {
            return pane;
        }

        return self.readProcessInfo(leader_pid);
    }

    fn readProcessInfo(self: *LinuxProcessesByTty, pid: u32) !?ProcessInfo {
        var path_buffer: [32]u8 = undefined;
        const path = std.fmt.bufPrint(&path_buffer, "{d}/stat", .{pid}) catch unreachable;
        const file = try self.proc_dir.openFile(self.io, path, .{});
        defer file.close(self.io);

        // procfs emits one stat record. Its final newline saves a read just to check for EOF.
        // The command name can contain newlines, so allow for the PID and all 64 bytes of comm.
        const max_bytes_through_comm = 10 + " ()".len + 64;
        var len: usize = 0;
        while (len < self.stat_buffer.len) {
            len += file.readStreaming(self.io, &.{self.stat_buffer[len..]}) catch |err| switch (err) {
                error.EndOfStream => break,
                else => return err,
            };
            if (len > max_bytes_through_comm and self.stat_buffer[len - 1] == '\n') break;
        }
        return parseProcessInfo(self.stat_buffer[0..len], self.tty_number);
    }

    fn parseProcessInfo(stat_line: []const u8, tty_number: u32) ?ProcessInfo {
        // A /proc/<pid>/stat record starts with these fields (see proc_pid_stat(5)).
        // pid (comm) state ppid pgrp session tty_nr tpgid ...
        // The command name (comm) can contain spaces and parentheses.
        // The first '(' and last ')' enclose the entire name.
        const name_start = std.mem.findScalar(u8, stat_line, '(') orelse return null;
        const name_end = std.mem.findScalarLast(u8, stat_line, ')') orelse return null;
        if (name_end <= name_start) return null;

        // The fields after the command name are separated by spaces.
        var fields = std.mem.tokenizeScalar(u8, stat_line[name_end + 1 ..], ' ');
        const state_field = fields.next() orelse return null; // One-letter process state.
        _ = fields.next() orelse return null; // Parent process ID (ppid).
        const group_field = fields.next() orelse return null; // This process's group ID (pgrp).
        _ = fields.next() orelse return null; // Session ID (session).

        // tty_nr is the controlling terminal's device number printed as a signed integer.
        const tty_field = fields.next() orelse return null;
        const tty = std.fmt.parseInt(i32, tty_field, 10) catch return null;
        if (@as(u32, @bitCast(tty)) != tty_number) return null;

        // tpgid is the terminal's foreground process group ID, if positive.
        const foreground_field = fields.next() orelse return null;
        const foreground_group = std.fmt.parseInt(i32, foreground_field, 10) catch return null;
        return .{
            .name = stat_line[name_start + 1 .. name_end],
            .process_group = std.fmt.parseInt(u32, group_field, 10) catch return null,
            .foreground_group = if (foreground_group > 0) @intCast(foreground_group) else null,
            .state = switch (state_field[0]) {
                'T', 't' => .stopped,
                'Z', 'X', 'x' => .exited,
                else => .active,
            },
        };
    }
};

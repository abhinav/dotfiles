# Retake

Retake wraps [Lumiere](https://github.com/aduverger/lumiere)
so you can review a diff with Codex and turn the discussion into a plan for the next edit.
Ask questions on individual lines, change your mind, and submit when you're ready.
The agent making the edits gets the decisions and their rationale.
The back-and-forth stays in the review.

For example, you might ask to remove a cache, discover why one caller needs it,
and settle on hoisting a lookup out of a loop instead.
The plan explains where to move the lookup and which caller still needs the cache.

## From Codex

Say **“let’s do a $retake”** in the conversation that produced the changes.
The skill opens the review in a separate terminal
and leaves the original thread free.
A temporary fork of that thread answers your comments with the context
of the work so far.

- Press `i` on a line or selection and `Enter` to send feedback.
  Use `Shift+Enter` for a new line. Replies appear inline.
- Retake treats feedback as actionable by default.
  Prefix a question with `Q:` when you want an answer only.
- Press `S` in a thread or `q` from the diff to submit.
  Only sent comments count. Drafts and queued comments stay in Lumiere.

The fork takes one final turn to write the instructions.
They appear as a new message in the original conversation, where Codex
can pick up the work. If there's nothing to change, Retake sends nothing.

## From a terminal

Run `retake review` in a checkout to discuss your working changes
with a fresh Codex session. Pass a revision or range to change the diff.

```sh
retake review > plan.md
retake review main...-                       # Include branch and working changes
retake review --from "$source"               # Borrow context from a thread
retake review --to "$destination"            # Send a fresh review to a thread
retake review --from "$source" --to "$destination"
```

Both flags take Codex thread IDs. They can be the same or different.
Retake uses only the IDs you pass, even inside a Codex shell.

The command runs in the foreground.
The terminal UI and diagnostics go to stderr.
By default stdout contains just the Markdown plan, which may be empty.
With `--to`, Retake leaves stdout empty and exits once Codex accepts the message
into the queue. If delivery fails, look on stderr for the saved plan's path.

## How it works

```text
┌────────────────┐     ┌───────────────────────┐
│     Shell      │     │      Codex skill      │
└───────┬────────┘     └───────────┬───────────┘
        │                          │
        └────────────┬─────────────┘
                     ↓
          ┌─────────────────┐    open diff    ┌───────────────────┐
          │                 ├────────────────→│                   │
          │  retake review  │                 │      Lumiere      │
          │                 │←────────────────┤                   │
          └──────────┬──────┘   final plan    └────┬──────────────┘
                     │                             │         ↑
         ┌───────────┴────────────┐       comments │         │ replies
         │                        │                ↓         │
         │ default                │ --to      ┌──────────────┴────┐
         ↓                        ↓           │  Temporary Codex  │
┌────────────────┐     ┌───────────────────┐  │  session          │
│     stdout     │     │   Codex thread    │  │                   │
│ Markdown plan  │     │  Queued message   │  │  Fresh by default │
└────────────────┘     └───────────────────┘  │  Fork with --from │
                                              └───────────────────┘
```

The review session ends on submission.
Lumiere keeps the discussion history locally and resolves submitted threads
unless they still have drafts or queued comments.

## Requirements

The [Nix package](tool.nix) includes a patched Lumiere.
You'll need a signed-in Codex CLI on `PATH`.
Thread delivery uses the experimental Codex app-server queue,
tested with Codex CLI 0.180.0.

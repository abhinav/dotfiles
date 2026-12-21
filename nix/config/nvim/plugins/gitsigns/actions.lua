local gitsigns = require('gitsigns')
local M = {}

--- Return a callback that uses Vim's own hunk motion in diff windows.
local function navigate(direction, diff_motion)
	return function()
		if vim.wo.diff then
			vim.cmd.normal({ diff_motion, bang = true })
		else
			gitsigns.nav_hunk(direction)
		end
	end
end

M.next_hunk = navigate('next', ']c')
M.previous_hunk = navigate('prev', '[c')

--- Return a callback that prompts for a base and applies it at the chosen scope.
function M.prompt_base(global)
	return function()
		vim.ui.input({ prompt = 'Base commit: ' }, function(input)
			if input and input ~= '' then
				gitsigns.change_base(input, global)
			end
		end)
	end
end

--- Register the Gitsigns toggles with Snacks so WhichKey can show their state.
function M.setup_toggles()
	local toggle = require('snacks').toggle
	local config = require('gitsigns.config').config

	--- Read the live Gitsigns option and use its setter to refresh the display.
	local function map_toggle(key, option, name, set)
		toggle.new({
			id = 'gitsigns_' .. option,
			name = name,
			get = function()
				return config[option]
			end,
			set = set,
		}):map('<leader>ug' .. key)
	end

	map_toggle('b', 'current_line_blame', 'Blame current line', gitsigns.toggle_current_line_blame)
	map_toggle('d', 'show_deleted', 'Show deleted hunks', gitsigns.toggle_deleted)
	map_toggle('w', 'word_diff', 'Word-level diff', gitsigns.toggle_word_diff)
end

return M

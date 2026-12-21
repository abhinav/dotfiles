local diffview = require('diffview')
local M = {}

--- Open Diffview against the current global Gitsigns base, if one is set.
function M.open_with_gitsigns_base()
	local base = require('gitsigns.config').config.base
	diffview.open(base and { base } or {})
end

--- Open Diffview against a revision supplied at the prompt.
function M.prompt_for_base()
	vim.ui.input({ prompt = 'Base commit: ' }, function(input)
		if input and input ~= '' then
			diffview.open({ input })
		end
	end)
end

--- Open history for the current file. Warn if its buffer has no filename.
function M.open_current_file_history()
	local file = vim.fn.expand('%')
	if file == '' then
		require('snacks').notify.warn('No file', { title = 'Diffview' })
		return
	end

	diffview.file_history(nil, { file })
end

return M

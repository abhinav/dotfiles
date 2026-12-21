local cmp = require 'cmp'
local copilot_disabled = vim.env.GITHUB_COPILOT_DISABLED
local has_copilot, copilot_suggestion = false, nil
if copilot_disabled ~= '1' and copilot_disabled ~= 'true' then
  has_copilot, copilot_suggestion = pcall(require, 'copilot.suggestion')
end

local handleTab = function(fallback)
	-- Completion suggestions take precedence over Copilot suggestions.
	-- Copilot suggestions are still accessible with <C-e>.
	if cmp.visible() then
		if cmp.get_selected_entry() ~= nil then
			cmp.confirm()
		else
			cmp.select_next_item()
		end
	-- TODO: Use native inline completion once Copilot is configured for it.
	elseif has_copilot and copilot_suggestion.is_visible() then
		copilot_suggestion.accept()
	elseif vim.snippet.active({direction = 1}) then
		vim.snippet.jump(1)
	else
		fallback()
	end
end

local handleCancel = function(cancelFn)
	return function(fallback)
		local used = false
		if cmp.visible() then
			cancelFn()
			used = true
		end
		if has_copilot and copilot_suggestion.is_visible() then
			copilot_suggestion.dismiss()
			used = true
		end
		if not used then
			fallback()
		end
	end
end

local handleShiftTab = function(fallback)
	if cmp.visible() then
		cmp.select_prev_item()
	elseif vim.snippet.active({direction = -1}) then
		vim.snippet.jump(-1)
	else
		fallback()
	end
end

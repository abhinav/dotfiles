-- Reformat and organize imports on save.

local goFormatAndImports = function(wait_ms)
	vim.lsp.buf.format({
		timeout_ms = wait_ms,
	})

	local params = vim.lsp.util.make_range_params(0, 'utf-8')
	params.context = {only = {"source.organizeImports"}}
	local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, wait_ms)
	for client_id, res in pairs(result or {}) do
		local client = vim.lsp.get_client_by_id(client_id)
		for _, action in ipairs(res.result or {}) do
			if action.edit then
				vim.lsp.util.apply_workspace_edit(action.edit, "utf-8")
			elseif client and action.command then
				local command = type(action.command) == "table" and action.command or action
				client:exec_cmd(command)
			end
		end
	end
end


if not vim.env.VIM_GOPLS_DISABLED then
	vim.api.nvim_create_autocmd("BufWritePre", {
		pattern = "*.go",
		callback = function(_)
			goFormatAndImports(3000)
		end,
	})
end

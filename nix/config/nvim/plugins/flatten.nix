{ pkgs, ... }:
{
  extraPlugins = [ pkgs.vimPlugins.flatten-nvim ];

  # Run before other editor setup, as the client may hand off this buffer.
  extraConfigLuaPre = ''
    -- Delete blocking buffers after they're closed.
    -- This ensures that buffers like git-rebase-todo, COMMIT_MSG, etc.
    -- don't remain open after the commit is finished,
    -- allowing another commit to be started.
    local blocking_buffers = {}
    require('flatten').setup {
      window = {
        open = 'split',
      },
      block_for = {gitcommit = true, gitrebase = true},
      hooks = {
        post_open = function(bufnr, _, _, is_blocking)
          if is_blocking then
            table.insert(blocking_buffers, bufnr)
          end
        end,
        block_end = function()
          for _, bufnr in ipairs(blocking_buffers) do
            vim.api.nvim_buf_delete(bufnr, {})
          end
          blocking_buffers = {}
        end,
      },
    }
  '';
}

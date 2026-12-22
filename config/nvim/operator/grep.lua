local M = {}

-- Search all files for the single-line character range selected by gs{motion}.
function M.search(kind)
  if kind ~= 'char' then
    print("Can only grep on lines")
    return
  end

  -- (0, 0)-indexed row-col positions
  local start = vim.api.nvim_buf_get_mark(0, '[')
  local stop = vim.api.nvim_buf_get_mark(0, ']')

  -- nvim_buf_get_mark returns (1, 0)-indexed row-col.
  start[1] = start[1] - 1
  stop[1] = stop[1] - 1

  -- If we cross line-wise boundaries, do nothing
  -- since we can't grep across lines.
  if start[1] ~= stop[1] then
    return
  end

  stop[2] = stop[2] + 1 -- get_text is exclusive
  local text = vim.api.nvim_buf_get_text(
    0, start[1], start[2], stop[1], stop[2], {}
  )
  if not text then
    return
  end

  Snacks.picker.grep_word {
    search = text[1],
  }
end

return M

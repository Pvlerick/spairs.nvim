local M = {}

local pairs = {
  [string.byte("(")] = ')',
  [string.byte("{")] = '}',
  [string.byte("[")] = ']',
  [string.byte("\"")] = '"',
  [string.byte("'")] = '\'',
}

local get_char_at = function(buf, line, offset)
  local lines = vim.api.nvim_buf_get_text(buf, line, offset, line, offset + 1, {})
  return string.byte(lines[1])
end

M.setup = function()
  vim.schedule(function()
    vim.api.nvim_buf_attach(0, false, {
      on_bytes = vim.schedule_wrap(function(_, buf, _, line, offset)
        local closing_char = pairs[get_char_at(buf, line, offset)]
        if (closing_char) then
          vim.api.nvim_put({ closing_char }, "c", true, false)
        end
      end)
    })
  end)
end

return M

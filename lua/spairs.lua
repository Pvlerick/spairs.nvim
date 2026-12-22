local M = {}

local log = require('lib.log')

local pairs = {
  ["("] = ')',
  ["{"] = '}',
  ["["] = ']',
  ["\""] = '"',
  ["'"] = '\'',
}
local get_char_at = function(buf, line, offset)
  local lines = vim.api.nvim_buf_get_text(buf, line, offset, line, offset + 1, {})
  return lines[1]
end


M.setup = function()
  vim.schedule(function()
    vim.api.nvim_create_autocmd('InsertCharPre', {
      buffer = 0,
      callback = function()
        log.fmt_trace("'%s' inserted in buffer", vim.v.char)
        local closing_char = pairs[vim.v.char]
        if (closing_char) then
          log.fmt_trace("inserting '%s'", closing_char);
          vim.v.char = string.format("%s%s", vim.v.char, closing_char)
        end
        if (string.byte(vim.v.char) == 08) then
          log.trace("backspace typed")
        end
      end
    })
  end)

  vim.schedule(function()
    vim.api.nvim_buf_attach(0, false, {
      on_bytes = function(_, buf, _, line, col, _, old_end_line, old_end_col, _, new_end_line, new_end_col, _)
        if (old_end_line == new_end_line and old_end_col == 1 and new_end_col == 0) then
          log.fmt_trace("backspace or deletion: '%s'", vim.v.char)
          log.fmt_trace("delete char: %s", get_char_at(buf, line, col))
        end
      end
    })
  end)
end

return M

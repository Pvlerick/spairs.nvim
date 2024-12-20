local M = {}

local log = require('lib.log')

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

local process_on_bytes_events = true

local insert_closing = function(buf, line, col, char)
  log.fmt_info("inserting '%s' at %d:%d", char, line, col)
  process_on_bytes_events = false
  -- vim.api.nvim_buf_set_text(buf, line, col, line, col, { char })
  vim.api.nvim_put({ char }, "c", true, false)
  process_on_bytes_events = true
end

M.setup = function()
  vim.schedule(function()
    vim.api.nvim_buf_attach(0, false, {
      on_bytes = function(_, buf, _, line, col)
        local closing_char = pairs[get_char_at(buf, line, col)]
        if (closing_char and process_on_bytes_events) then
          vim.schedule(function()
            insert_closing(buf, line, col, closing_char)
          end)
        end
      end
    })
  end)
end

return M

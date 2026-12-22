local config = require("spairs.config")

local M = {}

--- Find the closing character of the pair enclosing `col` on `line`.
---@param line string
---@param col integer 0-based byte column of the cursor (insert mode: between characters)
---@return integer? col 0-based byte column just behind the closing character
function M.find_closing(line, col)
  local pairs_cfg = config.options.pairs
  local closers = {}
  for open, close in pairs(pairs_cfg) do
    closers[close] = open
  end

  -- Openers seen after the cursor whose closer we have not reached yet.
  local stack = {}
  -- First closing bracket after the cursor, used as a fallback when the line
  -- is unbalanced (e.g. `( | ( )`): its last closer belongs to a nested pair.
  local first_closer
  for i = col + 1, #line do
    local char = line:sub(i, i)
    local opener = closers[char]

    if opener and opener == char then
      -- Symmetric pair (quotes): closes the enclosing pair only when nothing
      -- nested is open.
      if #stack == 0 then
        return i
      end
    elseif opener then
      if stack[#stack] == opener then
        -- Closes a pair opened after the cursor.
        table.remove(stack)
        first_closer = first_closer or i
      else
        -- Nothing nested is open, or this closer does not match the innermost
        -- nested opener (mismatched pairs like `( [ )`): either way it closes
        -- the pair we are in.
        return i
      end
    elseif pairs_cfg[char] then
      table.insert(stack, char)
    end
  end

  return first_closer
end

--- Move the cursor behind the closing character of the enclosing pair.
--- When the cursor is not inside a pair, applies `jump_out.fallback`.
function M.jump_out()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local target = M.find_closing(line, col)
  if target then
    vim.api.nvim_win_set_cursor(0, { row, target })
    return
  end

  local fallback = config.options.jump_out.fallback
  if type(fallback) == "function" then
    fallback()
  elseif fallback == "end_of_line" then
    vim.api.nvim_win_set_cursor(0, { row, #line })
  end
end

return M

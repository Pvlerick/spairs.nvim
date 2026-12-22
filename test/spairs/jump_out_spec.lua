local spairs = require("spairs")

--- Load `text` into a fresh buffer. The "X" in `text` marks the cursor and is
--- removed; returns the buffer contents and the 0-based column of the marker.
local function set_buffer(text)
  local col = assert(text:find("X", 1, true), "text needs an X cursor marker") - 1
  local line = text:sub(1, col) .. text:sub(col + 2)

  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
  vim.api.nvim_win_set_cursor(0, { 1, col })
  return line, col
end

--- Enter insert mode in front of the cursor, run `keys`, record the cursor
--- position while still in insert mode, then leave insert mode.
local function cursor_after(keys)
  local pos
  _G.__spairs_record = function()
    pos = vim.api.nvim_win_get_cursor(0)
  end

  local termcodes = vim.api.nvim_replace_termcodes(
    "i" .. keys .. "<Cmd>lua _G.__spairs_record()<CR><Esc>",
    true,
    false,
    true
  )
  vim.api.nvim_feedkeys(termcodes, "mx", false)

  _G.__spairs_record = nil
  return pos
end

describe("jump out", function()
  before_each(function()
    spairs.setup()
  end)

  it("moves the cursor behind the closing ) of the enclosing pair", function()
    local line = set_buffer("hello (world)")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, #"hello (world)" }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("is only available in insert mode", function()
    local plug = "<Plug>(spairs-jump-out)"

    assert.are_not.equal("", vim.fn.maparg(plug, "i"), "expected an insert mode mapping")
    for _, mode in ipairs({ "n", "x", "s", "o", "c", "t" }) do
      assert.are.equal("", vim.fn.maparg(plug, mode), "unexpected mapping in mode " .. mode)
    end
  end)
end)

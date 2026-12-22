local spairs = require("spairs")

--- Load `text` into a fresh buffer and put the cursor on the "X" marker.
--- "X" marks the starting cursor position, "Y" the expected one. Both markers
--- are removed from the buffer text.
---@return string line buffer contents, without markers
---@return integer expected_col 0-based column of Y in `line`
local function set_buffer(text)
  local x = assert(text:find("X", 1, true), "text needs an X (starting cursor) marker")
  local y = assert(text:find("Y", 1, true), "text needs a Y (expected cursor) marker")

  -- Remove both markers; the one further right shifts left by one.
  local first, second = math.min(x, y), math.max(x, y)
  local line = text:sub(1, first - 1) .. text:sub(first + 1, second - 1) .. text:sub(second + 1)
  local starting_col = (x < y) and (x - 1) or (x - 2)
  local expected_col = (y < x) and (y - 1) or (y - 2)

  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
  vim.api.nvim_win_set_cursor(0, { 1, starting_col })
  return line, expected_col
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
    local line, expected_col = set_buffer("hello (woXrld)Y")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("moves the cursor behind the closing \" of the enclosing pair", function()
    local line, expected_col = set_buffer("to you \"tXoo\"Y and out")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("moves the cursor behind the closing ] of the enclosing pair", function()
    local line, expected_col = set_buffer("a[thisX_is_my_index]Y += b;")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("moves the cursor behind the closing ' of the enclosing pair", function()
    local line, expected_col = set_buffer("a['myX_name'Y] += b;")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("moves the cursor at the end of the line when called in a row", function()
    local line, expected_col = set_buffer("(this [is X where] it should) moveY")

    -- All jumps in a single insert session, like pressing the key repeatedly:
    -- behind ']', behind ')', then the end-of-line fallback.
    local pos = cursor_after(string.rep("<Plug>(spairs-jump-out)", 3))

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("moves the cursor to the end of the line when no surrounding pair", function()
    local line, expected_col = set_buffer("a X+= b;Y")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("does not move the cursor when no surrounding pair and fallback is none", function()
    spairs.setup({ jump_out = { fallback = "none" } })
    local line, expected_col = set_buffer("a XY+= b;")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("calls the fallback function when no surrounding pair", function()
    local called = 0
    spairs.setup({
      jump_out = {
        fallback = function()
          called = called + 1
        end,
      },
    })
    local line, expected_col = set_buffer("a XY+= b;")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.equal(1, called)
    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("does not call the fallback function inside a pair", function()
    local called = 0
    spairs.setup({
      jump_out = {
        fallback = function()
          called = called + 1
        end,
      },
    })
    set_buffer("hello (woXrld)Y")

    cursor_after("<Plug>(spairs-jump-out)")

    assert.are.equal(0, called)
  end)

  it("move the cursor to closest pair end in mismatched pairs", function()
    local line, expected_col = set_buffer("this (is a wXeird [ test)Y case]")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
    assert.are.same({ line }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)

  it("move the cursor to closest pair end in uneven pairs", function()
    local line, expected_col = set_buffer("this (is a wXeird ( test)Y case")

    local pos = cursor_after("<Plug>(spairs-jump-out)")

    assert.are.same({ 1, expected_col }, pos)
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

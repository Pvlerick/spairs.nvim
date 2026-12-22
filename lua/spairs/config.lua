local M = {}

---@class spairs.Config
---@field enabled? boolean Enable the plugin.
---@field pairs? table<string, string> Opening character -> closing character.
---@field jump_out? spairs.JumpOutConfig
---@field log_level? "trace"|"debug"|"info"|"warn"|"error"|"fatal" Minimum level for log messages.

---@class spairs.JumpOutConfig
--- What to do when the cursor is not inside a pair:
--- "end_of_line" moves to the end of the line, "none" does nothing, a function
--- is called instead (with the cursor untouched).
---@field fallback? "end_of_line"|"none"|fun()

---@type spairs.Config
M.defaults = {
  enabled = true,
  pairs = {
    ["("] = ")",
    ["["] = "]",
    ["{"] = "}",
    ['"'] = '"',
    ["'"] = "'",
    ["`"] = "`",
  },
  jump_out = {
    fallback = "end_of_line",
  },
  log_level = "warn",
}

---@type spairs.Config
M.options = vim.deepcopy(M.defaults)

---@param opts? spairs.Config
function M.setup(opts)
  opts = opts or {}
  vim.validate("opts", opts, "table")

  M.options = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts)

  vim.validate("enabled", M.options.enabled, "boolean")
  vim.validate("pairs", M.options.pairs, "table")
  vim.validate("jump_out", M.options.jump_out, "table")
  vim.validate("jump_out.fallback", M.options.jump_out.fallback, function(v)
    return type(v) == "function" or v == "end_of_line" or v == "none"
  end, '"end_of_line", "none" or a function')
  vim.validate("log_level", M.options.log_level, "string")

  require("spairs.log").set_level(M.options.log_level)
end

return M

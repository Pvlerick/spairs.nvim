local M = {}

---@class spairs.Config
---@field enabled? boolean Enable the plugin.
---@field pairs? table<string, string> Opening character -> closing character.
---@field log_level? "trace"|"debug"|"info"|"warn"|"error"|"fatal" Minimum level for log messages.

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
  vim.validate("log_level", M.options.log_level, "string")

  require("spairs.log").set_level(M.options.log_level)
end

return M

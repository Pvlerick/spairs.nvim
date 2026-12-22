-- Run with :checkhealth spairs
local M = {}

function M.check()
  vim.health.start("spairs.nvim")

  if vim.fn.has("nvim-0.11") == 1 then
    vim.health.ok("Neovim >= 0.11")
  else
    vim.health.error("spairs.nvim requires Neovim >= 0.11")
  end

  local ok, err = pcall(require("spairs.config").setup, require("spairs.config").options)
  if ok then
    vim.health.ok("Configuration is valid")
  else
    vim.health.error("Invalid configuration: " .. tostring(err))
  end
end

return M

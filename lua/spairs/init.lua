---@mod spairs spairs.nvim
---@brief [[
--- A simple, minimal but effective pairs plugin for Neovim.
---@brief ]]

local config = require("spairs.config")

local M = {}

--- Configure and enable spairs.
---@param opts? spairs.Config User options, merged over the defaults.
function M.setup(opts)
  config.setup(opts)

  if not config.options.enabled then
    return
  end

  -- TODO: register autocommands / keymaps here.
end

return M

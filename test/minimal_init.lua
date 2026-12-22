-- Minimal init used by `make test`: puts this plugin and plenary.nvim on the
-- runtimepath, nothing else.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
local plenary = vim.env.PLENARY_DIR or (root .. "/.tests/plenary.nvim")

vim.opt.runtimepath:prepend(root)
vim.opt.runtimepath:append(plenary)
vim.opt.swapfile = false

vim.cmd("runtime plugin/plenary.vim")
vim.cmd("runtime plugin/spairs.lua")

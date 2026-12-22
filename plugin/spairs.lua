-- Sourced automatically at startup. Keep this file cheap: modules are only
-- required when a mapping is actually used.
if vim.g.loaded_spairs then
  return
end
vim.g.loaded_spairs = true

-- Insert mode only. Bind it yourself, e.g.:
--   vim.keymap.set("i", "<C-l>", "<Plug>(spairs-jump-out)")
vim.keymap.set("i", "<Plug>(spairs-jump-out)", function()
  require("spairs.jump").jump_out()
end, { desc = "spairs: jump behind the closing character of the enclosing pair" })

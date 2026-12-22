# spairs.nvim

A simple, minimal but effective pairs plugin for Neovim.

> **Status:** early development — not functional yet.

## Goals

- Simple implementation
- Fast
- Sane defaults
- Jump out of last scope/pairs shortcut

## Requirements

- Neovim >= 0.11

## Installation

[lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "<your-github-user>/spairs.nvim",
  event = "InsertEnter",
  opts = {},
}
```

Built-in `vim.pack` (Neovim 0.12+):

```lua
vim.pack.add({ "https://github.com/<your-github-user>/spairs.nvim" })
require("spairs").setup()
```

## Usage

Jump behind the closing character of the pair the cursor is in (insert mode only).
Outside a pair it moves to the end of the line (configurable via `jump_out.fallback`).
No key is bound by default, pick your own:

```lua
vim.keymap.set("i", "<C-l>", "<Plug>(spairs-jump-out)")
```

## Configuration

Defaults:

```lua
require("spairs").setup({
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
    -- When not inside a pair: "end_of_line", "none" or a function
    fallback = "end_of_line",
  },
  log_level = "warn", -- "trace" | "debug" | "info" | "warn" | "error" | "fatal"
})
```

See `:help spairs` and `:checkhealth spairs`.

## Development

```
lua/spairs/init.lua     public API (setup)
lua/spairs/config.lua   defaults, option merging & validation
lua/spairs/log.lua      logger (vlog.nvim)
lua/spairs/health.lua   :checkhealth spairs
plugin/spairs.lua       startup file (load guard only)
doc/spairs.txt          :help spairs
test/                   plenary.nvim busted specs
```

```sh
make test                                   # run all specs (clones plenary into .tests/)
make test FILE=test/spairs/setup_spec.lua   # run one spec
make format                                 # format with stylua
make lint                                   # check formatting
```

## License

MIT

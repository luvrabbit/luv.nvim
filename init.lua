require("vim._core.ui2").enable({})

-- bootstrap nvim and your plugins
require("config.keymaps")
require("config.options")
require("plugins")

-- for my opencode.nvim plugin
-- vim.opt.runtimepath:prepend(vim.fn.expand("~/develop/neovim_plugin/opencode.nvim"))

-- clipboard connect with system
vim.opt.clipboard = "unnamedplus"

-- for tmux color
vim.opt.termguicolors = true

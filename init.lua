require("vim._core.ui2").enable({})

-- bootstrap nvim and your plugins
require("config.keymaps")
require("config.options")
require("plugins")

-- clipboard connect with system
vim.opt.clipboard = "unnamedplus"

-- for tmux color
vim.opt.termguicolors = true

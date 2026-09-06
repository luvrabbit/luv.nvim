vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
  { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" },
  { src = "https://github.com/ellisonleao/gruvbox.nvim", name = "gruvbox.nvim" },
  { src = "https://github.com/sainnhe/everforest", name = "everforest" },
})

vim.g.everforest_background = "soft"
-- vim.cmd.colorscheme("catppuccin-macchiato")
-- vim.cmd.colorscheme("rose-pine-moon")
-- vim.cmd.colorscheme("gruvbox")
-- vim.cmd.colorscheme("tokyonight-moon")
vim.cmd.colorscheme("everforest")

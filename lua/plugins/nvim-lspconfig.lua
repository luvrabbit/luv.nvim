vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
})

vim.lsp.enable("pyright")
vim.lsp.enable("lua_ls")

vim.pack.add({
  { src = "https://github.com/stevearc/oil.nvim", name = "oil" },
})

require("oil").setup()

vim.keymap.set({ "n" }, "<Leader>e", "<Cmd>Oil<CR>", { silent = true }, { desc = "open Oil explorer" })

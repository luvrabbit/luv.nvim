vim.pack.add({
  {src = "https://github.com/ibhagwan/fzf-lua", name = "fzf-lua"},
})

require("fzf-lua").setup({ "fzf-native" })

vim.keymap.set("n", "<leader>fg", "<Cmd>FzfLua live_grep<CR>", { desc = "open live grep"})
vim.keymap.set("n", "<leader>ff", "<Cmd>FzfLua files<CR>", { desc = "open files picker"})
vim.keymap.set("n", "<leader>fb", "<Cmd>FzfLua buffers<CR>", { desc = "open buffers picker"})

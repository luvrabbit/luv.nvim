-- esc 映射
vim.keymap.set({ "i", "c", "v" }, "jk", "<Esc>", { desc = "Escape insert mode" })

-- leader key 空格
vim.g.mapleader = " "
vim.keymap.set({ "n" }, " ", "", { silent = true })

-- 撤销
vim.keymap.set({ "n", "i" }, "<C-z>", "<Cmd>undo<CR>", { silent = true })
vim.keymap.set({ "n", "i" }, "<C-r>", "<Cmd>redo<CR>", { silent = true })

-- 保存
vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>w<CR>", { silent = true })

-- buffer
vim.keymap.set({"n"}, "<Leader>bb", "<C-6>", { silent = true }, { desc = "jump last buffer" })

-- esc 映射
vim.keymap.set({ "i", "c" }, "jk", "<Esc>", { desc = "Escape insert mode" })

-- leader key 空格
vim.g.mapleader = " "
vim.keymap.set({ "n" }, " ", "", { silent = true })

-- 撤销
vim.keymap.set({ "n", "i" }, "<C-z>", "<Cmd>undo<CR>", { silent = true })
vim.keymap.set({ "n", "i" }, "<C-r>", "<Cmd>redo<CR>", { silent = true })

-- 保存
vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>w<CR>", { silent = true })

-- buffer
vim.keymap.set({ "n" }, "<Leader>bb", "<C-6>", { silent = true, desc = "jump last buffer" })

-- lsp diagnostic float
vim.keymap.set("n", "gl", vim.diagnostic.open_float, { desc = "show line diagnostics" })

-- restart neovim (0.12+)
vim.keymap.set("n", "<Leader>rr", "<Cmd>restart<CR>", { silent = true, desc = "restart Neovim" })

-- terminal helpers
local function find_term_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buftype == "terminal" then
      return buf
    end
  end
end

local function find_term_win(buf)
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == buf then
      return win
    end
  end
end

-- Ctrl+/  → toggle bottom terminal
vim.keymap.set({ "n", "t" }, "<C-_>", function()
  local buf = find_term_buf()
  if buf then
    local win = find_term_win(buf)
    if win then
      vim.api.nvim_win_close(win, true)
    else
      vim.cmd("botright 12split | buffer " .. buf)
    end
  else
    vim.cmd("botright 12split | terminal")
  end
end, { silent = true, desc = "toggle bottom terminal" })

-- Ctrl+Shift+/  → toggle full-screen terminal
-- 多数终端 Ctrl+/ 和 Ctrl+Shift+/ 发相同键码，若无效可用 <Leader>tf 代替
vim.keymap.set({ "n" }, "<Leader>tt", function()
  local buf = find_term_buf()
  if buf then
    local win = find_term_win(buf)
    if win then
      vim.api.nvim_win_close(win, true)
    else
      vim.cmd("tabnew | buffer " .. buf)
    end
  else
    vim.cmd("tabnew | terminal")
  end
end, { silent = true, desc = "toggle fullscreen terminal" })

vim.keymap.set({ "n", "t" }, "<Leader>tn", "<Cmd>tabnew | terminal<CR>", { desc = "new tab terminal" })

-- terminal mode: Ctrl+h/l to switch tabs without <C-\><C-n>
vim.keymap.set({ "n", "t" }, "<C-h>", "<Cmd>tabprevious<CR>", { desc = "previous tab" })
vim.keymap.set({ "n", "t" }, "<C-l>", "<Cmd>tabnext<CR>", { desc = "next tab" })

-- terminal mode: double Esc to exit
local esc_timer = nil
vim.keymap.set("t", "<Esc>", function()
  if esc_timer then
    esc_timer:close()
    esc_timer = nil
    vim.cmd("stopinsert") -- exit terminal mode
  else
    esc_timer = vim.uv.new_timer()
    esc_timer:start(300, 0, function()
      esc_timer:close()
      esc_timer = nil
    end)
  end
end, { desc = "double Esc → exit terminal mode" })

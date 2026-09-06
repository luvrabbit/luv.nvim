vim.pack.add({
  { src = "https://github.com/stevearc/oil.nvim", name = "oil" },
})

require("oil").setup({
  keymaps = {
    ["<C-h>"] = "actions.toggle_hidden",
    -- NOTE: 覆盖 oil 默认的 <C-l>(刷新目录);刷新可用 :e 重新加载
    ["<C-l>"] = function()
      vim.cmd("tabnext")
    end,
  },
})

vim.keymap.set({ "n" }, "<Leader>e", "<Cmd>Oil<CR>", { silent = true, desc = "open Oil explorer" })

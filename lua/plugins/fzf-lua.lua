vim.pack.add({
  { src = "https://github.com/ibhagwan/fzf-lua", name = "fzf-lua" },
})

local FzfLua = require("fzf-lua")

require("fzf-lua").setup({
  -- everforest 自带 g:fzf_colors;true = 缺失的高亮组也从 hl 组自动生成
  fzf_colors = true,

  winopts = {
    height = 0.90,
    width = 0.90,
    row = 0.5,
    col = 0.5,
    border = "rounded",
    backdrop = 60,
    preview = {
      -- 内置预览 = nvim treesitter 高亮,自动跟随 everforest;bat 预览需另装 everforest-bat 主题
      default = "builtin",
      border = "rounded",
      layout = "flex",
      flip_columns = 130,
      vertical = "down:45%",
      horizontal = "right:60%",
      title = true,
      scrollbar = "border",
    },
  },

  -- 高亮链接(everforest 已定义大部分,这里留作覆盖旋钮)
  hls = {
    normal = "Normal",
    border = "FzfLuaBorder",
    preview_normal = "Normal",
    preview_border = "FzfLuaBorder",
    title = "Title",
  },

  keymap = {
    builtin = {
      true, -- 继承默认(F3-F7 预览相关键位,如 F4 切换预览)
    },
    fzf = {
      true, -- 继承默认(fzf 原生 ctrl-j/k 上下、ctrl-y 确认、ctrl-z 取消等)
      -- 预览滚动(不与任何默认键冲突)
      ["ctrl-alt-j"] = "preview-page-down",
      ["ctrl-alt-k"] = "preview-page-up",
      ["alt-J"] = "preview-down",
      ["alt-K"] = "preview-up",
    },
  },

  actions = {
    files = {
      true, -- 继承 enter/ctrl-s/v/t 分屏、alt-q/Q quickfix 等默认
      -- 显式声明常用开关(写出来方便改键;Alt 系与终端冲突,全部改用 Ctrl 系):
      -- ctrl-o 切换隐藏文件、ctrl-x 忽略 .gitignore、ctrl-r 跟随符号链接
      ["ctrl-o"] = { fn = FzfLua.actions.toggle_hidden, reuse = true, header = false },
      ["ctrl-x"] = { fn = FzfLua.actions.toggle_ignore, reuse = true, header = false },
      ["ctrl-r"] = { fn = FzfLua.actions.toggle_follow, reuse = true, header = false },
    },
  },

  defaults = {
    file_icons = "mini", -- 强制 mini.icons,跳过 devicons 探测
    -- winopts = { treesitter = false }, -- 仅当匹配高亮颜色异常时开启(issue #1824)
  },

  -- bat 预览主题(需安装 everforest-bat 后取消注释)
  -- previewers = {
  --   bat = { theme = "everforest-dark" },
  -- },

  grep = {
    -- 默认参数 + --sort-files 让结果顺序稳定
    rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --sort-files -e",
  },
})

vim.keymap.set("n", "<leader>fg", "<Cmd>FzfLua live_grep<CR>", { desc = "open live grep" })
vim.keymap.set("n", "<leader>ff", "<Cmd>FzfLua files<CR>", { desc = "open files picker" })
vim.keymap.set("n", "<leader>fb", "<Cmd>FzfLua buffers<CR>", { desc = "open buffers picker" })

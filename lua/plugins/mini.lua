vim.pack.add({
  { src = "https://github.com/nvim-mini/mini.nvim", name = "mini", version = "main" },
})

require("mini.icons").setup()
require("mini.trailspace").setup()
require("mini.surround").setup()
require("mini.pairs").setup()
require("mini.ai").setup()
require("mini.jump2d").setup()
require("mini.snippets").setup()
require("mini.completion").setup()
require("mini.keymap").setup()
require("mini.sessions").setup({
  directory = vim.fn.stdpath("data") .. "/session",
})
-- NOTE statusline(everforest soft dark,Archetype B:单条底 + 语义色点缀)
local PILL_R = "" -- 模式 pill 右缘圆角 U+E0B6
local function colorize_diag(s)
  -- 诊断按严重度着色:在 E/W/I/H 符号处插入内联高亮
  local rules = {
    { "E", "MiniStatuslineDiagError" },
    { "W", "MiniStatuslineDiagWarn" },
    { "I", "MiniStatuslineDiagInfo" },
    { "H", "MiniStatuslineDiagHint" },
  }
  for _, r in ipairs(rules) do
    s = s:gsub(r[1], "%%#" .. r[2] .. "#" .. r[1] .. "%%#MiniStatuslineDiagBase#")
  end
  return s
end

local function ministatusline_hl()
  local bg0 = "#2d353b" -- 主题背景
  local bar = "#3d484d" -- 条形底(bg2,同 everforest StatusLine)
  local function set(name, fg, bg, bold)
    vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = bold })
  end
  -- 模式 pill:唯一饱和背景元素
  set("MiniStatuslineModeNormal", bg0, "#a7c080", true) -- 绿
  set("MiniStatuslineModeInsert", bg0, "#e69875", true) -- 橙
  set("MiniStatuslineModeVisual", bg0, "#7fbbb3", true) -- 蓝
  set("MiniStatuslineModeReplace", bg0, "#e67e80", true) -- 红
  set("MiniStatuslineModeCommand", bg0, "#dbbc7f", true) -- 黄
  set("MiniStatuslineModeOther", bg0, "#d699b6", true) -- 紫
  -- pill 圆角 + 右端呼应色:fg=模式色,bg=条形底
  set("MiniStatuslineSepNormal", "#a7c080", bar)
  set("MiniStatuslineSepInsert", "#e69875", bar)
  set("MiniStatuslineSepVisual", "#7fbbb3", bar)
  set("MiniStatuslineSepReplace", "#e67e80", bar)
  set("MiniStatuslineSepCommand", "#dbbc7f", bar)
  set("MiniStatuslineSepOther", "#d699b6", bar)
  set("MiniStatuslineAccentNormal", "#a7c080", bar)
  set("MiniStatuslineAccentInsert", "#e69875", bar)
  set("MiniStatuslineAccentVisual", "#7fbbb3", bar)
  set("MiniStatuslineAccentReplace", "#e67e80", bar)
  set("MiniStatuslineAccentCommand", "#dbbc7f", bar)
  set("MiniStatuslineAccentOther", "#d699b6", bar)
  -- 语义色:字形/文本着色,不铺背景
  set("MiniStatuslineBar", "#d3c6aa", bar) -- 文件名正文
  set("MiniStatuslineGit", "#a7c080", bar) -- git 分支+diff:绿
  set("MiniStatuslineLsp", "#7fbbb3", bar) -- LSP:蓝
  set("MiniStatuslineDiagBase", "#9da9a0", bar) -- 诊断计数:灰
  set("MiniStatuslineDiagError", "#e67e80", bar) -- 错误:红
  set("MiniStatuslineDiagWarn", "#dbbc7f", bar) -- 警告:黄
  set("MiniStatuslineDiagInfo", "#83c092", bar) -- 信息:青
  set("MiniStatuslineDiagHint", "#859289", bar) -- 提示:灰
  set("MiniStatuslineFiletype", "#9da9a0", bar) -- filetype 图标+名称
  set("MiniStatuslineInactive", "#859289", "#343f44")
end

require("mini.statusline").setup({
  content = {
    active = function()
      local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 110 })
      local git = MiniStatusline.section_git({ trunc_width = 50 })
      local diff = MiniStatusline.section_diff({ trunc_width = 70 })
      local lsp = MiniStatusline.section_lsp({ trunc_width = 60 })
      local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 80 })
      local filename = MiniStatusline.section_filename({ trunc_width = 140 })
      local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 500 }) -- 只取图标+名称

      -- 位置:宽窗完整行列,窄窗紧凑为 `行:列 百分比`
      local location = MiniStatusline.is_truncated(150)
          and "%l:%v %p%%"
        or (MiniStatusline.section_location({ trunc_width = 75 }) .. " %p%%")

      -- 模式色派生:pill 圆角 + 右端呼应(未知模式回退 Other)
      local mode_name = mode_hl:find("^MiniStatuslineMode") and mode_hl or "MiniStatuslineModeOther"
      local pill_sep = mode_name:gsub("^MiniStatuslineMode", "MiniStatuslineSep")
      local accent = mode_name:gsub("^MiniStatuslineMode", "MiniStatuslineAccent")

      -- 左:模式|git(分支+diff)|诊断|文件名;右:filetype|位置+百分比|LSP
      return MiniStatusline.combine_groups({
        { hl = mode_name, strings = { mode, "%#" .. pill_sep .. "#" .. PILL_R } },
        { hl = "MiniStatuslineGit", strings = { git, diff } },
        { hl = "MiniStatuslineDiagBase", strings = { diagnostics ~= "" and colorize_diag(diagnostics) or "" } },
        { hl = "MiniStatuslineBar", strings = { filename } },
        "%<", -- 截断点
        "%=", -- 右对齐
        { hl = "MiniStatuslineFiletype", strings = { fileinfo } },
        { hl = accent, strings = { location } },
        { hl = "MiniStatuslineLsp", strings = { lsp } },
      })
    end,
    inactive = function() return "%#MiniStatuslineInactive#%F%r %= %l:%v" end,
  },
})

ministatusline_hl()
-- 换主题后重新应用状态栏配色
vim.api.nvim_create_autocmd("ColorScheme", { callback = ministatusline_hl })
require("mini.cursorword").setup()
require("mini.diff").setup()
require("mini.git").setup() -- 提供 :Git 命令,并在状态栏 section_git 显示分支名
require("mini.cmdline").setup()
require("mini.indentscope").setup({
  symbol = "┃",
})

-- NOTE Hipatterns
require("mini.hipatterns").setup({
  highlighters = {
    -- Highlight standalone 'FIXME', 'HACK', 'TODO', 'NOTE'
    fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
    hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
    todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
    note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNOTE" },

    -- Highlight hex color strings (`#rrggbb`) using that color
    hex_color = require("mini.hipatterns").gen_highlighter.hex_color(),
  },
})

-- NOTE starter
local logo = table.concat({
  "            ██╗       ██╗   ██╗   ██╗   ██╗            ",
  "            ██║       ██║   ██║   ██║   ██║            ",
  "            ██║       ██║   ██║   ██║   ██║            ",
  "            ██║       ██║   ██║   ╚██╗ ██╔╝            ",
  "            ███████╗  ╚██████╔╝    ╚████╔╝             ",
  "            ╚══════╝   ╚═════╝      ╚═══╝              ",
}, "\n")

require("mini.starter").setup({
  header = logo,
  -- content_hooks = {
  --   MiniStarter.gen_hook.aligning("center", "center"),
  --   MiniStarter.gen_hook.adding_bullet(),
  --   MiniStarter.gen_hook.indexing("all", { "Builtin", "File" }),
  --   MiniStarter.gen_hook.padding(0, 1),
  -- },
})

-- NOTE keymap
local map_multistep = require("mini.keymap").map_multistep
map_multistep("i", "<CR>", { "pmenu_accept", "minipairs_cr" })
map_multistep("i", "<BS>", { "minipairs_bs" })

local tab_steps = { "minisnippets_next", "minisnippets_expand", "pmenu_next" }
map_multistep("i", "<Tab>", tab_steps)

local shifttab_steps = { "minisnippets_prev", "pmenu_prev" }
map_multistep("i", "<S-Tab>", shifttab_steps)

-- NOTE clue
local miniclue = require("mini.clue")
miniclue.setup({
  triggers = {
    -- Leader triggers
    { mode = { "n", "x" }, keys = "<Leader>" },

    -- `[` and `]` keys
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },

    -- Built-in completion
    { mode = "i", keys = "<C-x>" },

    -- `g` key
    { mode = { "n", "x" }, keys = "g" },

    -- Marks
    { mode = { "n", "x" }, keys = "'" },
    { mode = { "n", "x" }, keys = "`" },

    -- Registers
    { mode = { "n", "x" }, keys = '"' },
    { mode = { "i", "c" }, keys = "<C-r>" },

    -- Window commands
    { mode = "n", keys = "<C-w>" },

    -- `z` key
    { mode = { "n", "x" }, keys = "z" },
  },

  clues = {
    -- Enhance this by adding descriptions for <Leader> mapping groups
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },

  window = {
    -- Floating window config
    config = {
      width = 45,
    },

    -- Delay before showing clue window
    delay = 200,

    -- Keys to scroll inside the clue window
    scroll_down = "<C-d>",
    scroll_up = "<C-u>",
  },
})

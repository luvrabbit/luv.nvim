vim.pack.add({
  { src = "https://github.com/nvim-mini/mini.nvim", name = "mini", version = "main" },
})

require("mini.icons").setup()
require("mini.surround").setup()
require("mini.pairs").setup()
require("mini.ai").setup()
require("mini.jump2d").setup()
require("mini.snippets").setup()
require("mini.completion").setup()
require("mini.keymap").setup()
require("mini.sessions").setup()
require("mini.statusline").setup()
require("mini.cursorword").setup()
require("mini.hipatterns").setup()
require("mini.diff").setup()

local map_multistep = require("mini.keymap").map_multistep
map_multistep("i", "<Tab>", { "pmenu_next" })
map_multistep("i", "<S-Tab>", { "pmenu_prev" })
map_multistep("i", "<CR>", { "pmenu_accept", "minipairs_cr" })
map_multistep("i", "<BS>", { "minipairs_bs" })

local tab_steps = { "minisnippets_next", "minisnippets_expand", "pmenu_next" }
map_multistep("i", "<Tab>", tab_steps)

local shifttab_steps = { "minisnippets_prev", "pmenu_prev" }
map_multistep("i", "<S-Tab>", shifttab_steps)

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
      width = "45",
    },

    -- Delay before showing clue window
    delay = 200,

    -- Keys to scroll inside the clue window
    scroll_down = "<C-d>",
    scroll_up = "<C-u>",
  },
})

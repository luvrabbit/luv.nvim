# mini.nvim 生态——小而美的插件哲学

在 nvim12 里，有个名字反复出现：`mini.`。打开 `lua/plugins/mini.lua`，你会看到密密麻麻的 18 个 `require("mini.xxx")`。从括号补全到差异对比，它们覆盖了方方面面，占 nvim12 插件数量的一半以上。

这章我完整过一遍 mini.nvim 的 18 个模块，聊聊它们的设计哲学、功能和在 nvim12 里的配置。

## mini.nvim 是什么

mini.nvim 是 Evgeni Chasnovski（GitHub: [echasnovski](https://github.com/echasnovski)）开发的 Neovim 插件集合。它不是单一插件，是一系列独立模块的合集。每个模块只做一件事，做得专精。

核心设计哲学有四条：

- **独立模块**：每个模块在单独仓库开发，各有独立版本号和帮助文档。你可以只装需要的，也可以学 nvim12 一口气装全家桶。
- **单文件**：每个模块的源码就是一个 Lua 文件。读源码不用在目录树里翻来翻去。
- **零外部依赖**：mini.nvim 的模块不依赖其他插件。所有功能要么来自 Neovim 内置 API，要么来自模块自己的实现。
- **统一 API**：所有模块都走 `require("mini.xxx").setup({})` 的模式。学会一个就会全部。

所有模块的代码都在 [echasnovski/mini.nvim](https://github.com/echasnovski/mini.nvim) 这个仓库。注意 nvim12 用的是 `nvim-mini/mini.nvim` 的镜像，走 `vim.pack.add` 直接从 GitHub 拉。

## 设计哲学详解

"单文件、零依赖、统一 API"——听着简单，但背后有很深的考量。

**单文件**意味着每个模块的完整实现都在一个文件里。对开发者来说源码更容易读、实现逻辑更容易理解、提交 issue 时指代码位置更方便。对用户来说就算某个模块出问题，错误栈的跟踪路径也短很多。

**零外部依赖**是最被人低估的亮点。想想 Neovim 插件生态的常见场景：你想装 A 插件，A 依赖 B，B 依赖 C。升级 C 时 A 出问题了，但 C 的作者完全不知道 A 的存在。mini.nvim 没有这个问题。每个模块自给自足，你不会因为"这个插件依赖了另一个插件"而陷入升级灾难。

**统一 API**让学习成本降到最低。你不需要记住每个插件的配置方式。`require("mini.pairs").setup()` 和 `require("mini.ai").setup()` 是一模一样的模式。所有配置项都是 Lua table，没有特例。

这三条加起来的效果：**低学习曲线、低冲突风险、易排障**。这也是个人配置（比如 nvim12）最看重的东西——稳定可靠、不折腾。

## 编辑增强组

这组模块直接改变你在编辑器中操作文字的方式。

### mini.pairs——自动括号补全

```lua
require("mini.pairs").setup()
```

最简单的用法，`setup()` 不传参数，用默认配置。做的事：输入 `(` 时自动补全对应的 `)`，把光标放中间；输入 `"` 时自动补全另一个 `"`；删除时如果是一对空括号就一起删。

默认支持的配对字符：

- `(` ↔ `)`
- `[` ↔ `]`
- `{` ↔ `}`
- `"` ↔ `"`
- `'` ↔ `'`
- `` ` `` ↔ `` ` ``

mini.pairs 的智能之处在特殊情况处理：在已存在的括号前面输入右括号，不会重复插入；在单词中间输入单引号，会判断是撇号还是引号的开端。

### mini.surround——环绕操作

```lua
require("mini.surround").setup()
```

surround 这东西从 vim-surround 插件时代就很受欢迎。让你快速处理成对的分隔符。默认快捷键：

| 快捷键 | 模式      | 操作                                                                               |
| ------ | --------- | ---------------------------------------------------------------------------------- |
| `sa`   | 可视/正常 | 添加环绕（surround add）。选中 `hello` 后按 `sa` 再按 `(`，变成 `(hello)`          |
| `sd`   | 正常      | 删除环绕（surround delete）。光标在 `(hello)` 上按 `sd(`，变成 `hello`             |
| `sr`   | 正常      | 替换环绕（surround replace）。光标在 `(hello)` 上按 `sr(` 再按 `[`，变成 `[hello]` |

mini.surround 支持多种分隔符类型：括号、引号、HTML 标签、代码块等。默认查找方式很灵活——会智能寻找光标附近最近的一对分隔符。

### mini.ai——增强文本对象

```lua
require("mini.ai").setup()
```

文本对象是 Vim 最核心也是最有威力的特性之一。基础的 `iw`（内词）、`i(`（括号内）、`i"`（引号内）已经够强了，mini.ai 又往前推了一大步。

新增的文本对象（部分示例）：

| 对象      | 意义                                 |
| --------- | ------------------------------------ |
| `a` / `i` | 参数（argument），逗号分隔的函数参数 |
| `f` / `F` | 函数体                               |
| `c` / `C` | 注释                                 |
| `t` / `T` | HTML/XML 标签                        |
| `b` / `B` | 大括号块（类似 `{` 但更智能）        |

举个例子：光标在 `foo(bar, baz, qux)` 里的 `bar` 上，按 `daa`（delete around argument）会删掉 `bar,`，变成 `foo(baz, qux)`。重构函数调用时特别顺手。

### mini.jump2d——两键跳转

```lua
require("mini.jump2d").setup()
```

盯着屏幕上某处文字想跳过去时，mini.jump2d 提供"两键到达"的体验。按 `<Leader>j` 触发（或你自己绑定的键），屏幕上每个可见位置出现一个标签，再按标签对应的字符，光标就跳过去了。

工作原理：分析当前窗口所有可见行的起始位置，分配字符标签。默认用单字符标签（26 个字母），位置太多就用双字符。只在当前屏幕内操作，26 个标签通常够用。

和 `f`（行内跳转）的区别：`f` 只能跳一行的某个字符，mini.jump2d 可以跳到屏幕任意位置。

### mini.snippets——代码片段

```lua
require("mini.snippets").setup()
```

mini.snippets 是内置的代码片段引擎，兼容 LSP 的 snippet 协议。既可以执行你自己定义的片段，也可以执行 LSP 服务器发来的补全片段。

配置默认不带内置片段，需要自己定义或从外部加载。nvim12 里它主要配合 mini.completion 用——通过补全菜单选了带片段的补全项时，mini.snippets 接管后续的占位符跳转。

快捷键通过 mini.keymap 配置实现。Tab 键用来在片段的占位符之间跳转，后面 mini.keymap 深度解读会细讲。

## 补全组

### mini.completion——LSP 异步补全

```lua
require("mini.completion").setup()
```

mini.completion 是 mini.nvim 的 LSP 补全方案。监听 `LspCompletion` 事件（LSP 服务器返回补全结果时触发），弹出补全菜单。

和 nvim-cmp 的比较：

- **nvim-cmp**：功能更丰富，社区更大，配置复杂
- **mini.completion**：更轻量，配置更少，自动和 mini.snippets、mini.keymap 配合

补全菜单在插入模式下自动弹出，不需要按任何快捷键。Tab/Shift-Tab 切换选项，回车确认。如果某个补全项带了 snippet（比如函数签名带参数占位符），选中后自动展开并进入占位符跳转模式。

nvim12 里 mini.completion 和上一章讲的 nvim-lspconfig 配合工作：lspconfig 负责连接 LSP 服务器拿补全数据，mini.completion 负责弹出菜单和交互。分工明确。

## 界面组

这组模块改变 Neovim 的视觉呈现。

### mini.icons——统一图标

```lua
require("mini.icons").setup()
```

mini.icons 是个纯图标服务层。自己不显示任何东西，为其他插件提供图标查询 API。`mini.pick` 在文件列表里显示文件夹图标、文件图标时去调 `mini.icons`；`mini.statusline` 显示文件类型图标时也去调它。

支持的图标覆盖了主流文件类型、文件夹、LSP 类型等。走的是 nerd-font 路线，需要终端支持 Nerd Font 才能看到。

### mini.statusline——自定义状态栏

```lua
require("mini.statusline").setup()
```

mini.statusline 接管了 Neovim 底部的状态栏。和 lualine 不同，不追求花哨外观，目标是做一个清晰、信息完整、响应迅速的状态栏。

默认显示的信息：

- 左侧：模式指示器（NORMAL、INSERT、VISUAL 等）、文件名、修改标记（`[+]`）
- 右侧：文件类型、光标位置（行号:列号）、文件编码

设计原则是"用了就忘"。不跳、不闪、不抢眼。你工作时不会注意到它——这恰恰是好的状态栏设计。

### mini.starter——启动页面

```lua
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
})
```

启动页面是 nvim12 最有个性的地方。打开 Neovim 没指定文件时，会看到一幅用 `█` 字符组成的 "LUV" 字样 LOGO。

核心配置项是 `header`（页眉，默认显示 ASCII art）和 `content_hooks`（内容钩子，控制布局）。nvim12 里注释掉的 `content_hooks` 展示了几种选项：

- `MiniStarter.gen_hook.aligning("center", "center")`：居中对齐
- `MiniStarter.gen_hook.adding_bullet()`：每项前面加圆点
- `MiniStarter.gen_hook.indexing("all", { "Builtin", "File" })`：加序号
- `MiniStarter.gen_hook.padding(0, 1)`：调整内边距

这些钩子目前被注释了，starter 用的是默认布局。想要更精致的启动页面，取消注释就行。

### mini.cursorword——高亮同名词

```lua
require("mini.cursorword").setup()
```

把光标放 `foo` 上，当前缓冲区所有 `foo` 都会被高亮。代码阅读中很有用的辅助——不需要手动搜索就能看到某个变量在当前文件里的所有出现位置。

实现逻辑很简单：监听 `CursorMoved` 事件，获取光标下的单词，通过语法匹配高亮所有相同文本。智能之处在只在光标静止时更新，快速移动时不做无用功。

### mini.indentscope——缩进参考线

```lua
require("mini.indentscope").setup({
  symbol = "┃",
})
```

缩进参考线是代码阅读的视觉辅助。光标在某个代码块内时，mini.indentscope 在缩进位置显示一条垂直线，帮你快速判断当前代码属于哪层缩进。

nvim12 用 `┃`（Unicode 粗竖线）作为参考线符号。默认配置下：

- 参考线只在光标所在块显示，不铺满全屏
- 进入某层缩进时线条出现，离开后消失
- 线条颜色灰化，不抢眼，但够用

这个视觉辅助在 Python（强制缩进）和 Lua/JavaScript（多层嵌套函数）中特别有用。有经验的用户会配合 `:set listchars` 用。

### mini.hipatterns——关键词高亮与颜色预览

```lua
require("mini.hipatterns").setup({
  highlighters = {
    fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
    hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
    todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
    note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNOTE" },
    hex_color = require("mini.hipatterns").gen_highlighter.hex_color(),
  },
})
```

mini.hipatterns 可以理解成一个文本高亮引擎。扫描缓冲区文本，匹配特定模式，给匹配到的文本施加高亮。

nvim12 配了四条关键词规则：

| 关键词  | 高亮色 | 语义                     |
| ------- | ------ | ------------------------ |
| `FIXME` | 红色   | 这里有 bug，必须修       |
| `HACK`  | 橙色   | 这里写得很丑，需要重构   |
| `TODO`  | 黄色   | 这里还没做完             |
| `NOTE`  | 蓝色   | 这里是需要注意的设计决策 |

另外有个特殊高亮器：`hex_color`。在 CSS、配置或任何文件里写了 `#ff0000` 这样的十六进制颜色代码，mini.hipatterns 会用那种颜色真正高亮那个文本。`#ff0000` 显示为红色，`#00ff00` 显示为绿色——所见即所得。对前端开发和主题定制特别有用。

### mini.clue——按键提示（which-key 替代）

mini.clue 的作用是在你按下某个前缀键后，弹出一个悬浮窗口，告诉你接下来可以按哪些键。which-key 的替代品，设计更简洁。

详细配置后面深度解读展开。

### mini.cmdline——命令行增强

```lua
require("mini.cmdline").setup()
```

底部的 `:` 命令行也被 mini.nvim 接管了。做的事：

- 命令行历史补全（上下方向键切换历史命令）
- 命令行中的 Tab 补全（命令名、文件名、选项名）
- 悬浮窗口显示命令候选列表（不在屏幕底部挤成一行）

这比 Neovim 原生的 `wildmenu` 体验好得多。原生补全在命令行行内循环显示，选项多了看不全。mini.cmdline 把选项放悬浮窗口里，一次性展示所有可能，视觉上清晰很多。

## 工具组

### mini.sessions——会话管理

```lua
require("mini.sessions").setup()
```

mini.sessions 保存和恢复工作会话。关闭项目时记住你打开了哪些文件、光标在什么位置、窗口布局怎样。下次打开一切恢复原样。

操作方式：

- 离开 Neovim 时自动保存当前会话
- 启动 Neovim 时自动恢复上一次会话
- 当前目录有 `.vim` 后缀的会话文件时优先加载

使用体验是"无感的"——不需要手动敲 `:mksession` 或 `:source Session.vim`，它默默帮你做了。

### mini.diff——差异增强

```lua
require("mini.diff").setup()
```

给 Neovim 左侧的符号栏（sign column）添加 Git 差异信息。打开被 Git 管理的文件时：

- 新增的行显示绿色条
- 修改的行显示黄色条
- 删除的行显示红色条（显示在上一行的位置）

替代的是 gitsigns.nvim 的功能。和 gitsigns 比，mini.diff 更轻量，功能更聚焦——不做暂存块（stage hunk）、不做撤销块（undo hunk），只做一件事：显示差异标记。编辑器中看到哪里改过哪里没改过，就够了。

### mini.pick——内置选择器

```lua
require("mini.pick").setup()
```

mini.pick 是 mini.nvim 自己的模糊查找器。可以：

- 搜索文件（类似 fzf-lua 的 `files`）
- 搜索缓冲区列表（类似 `buffers`）
- 搜索 Grep 结果（类似 `live_grep`）
- 搜索 LSP 引用、符号等

操作方式：

- 输入文本过滤列表
- `<C-n>`/`<C-p>` 上下选择
- `<CR>` 确认并打开
- `<Esc>` 取消并关闭

nvim12 同时保留了 fzf-lua 和 mini.pick。为什么两个都要？因为场景不同。fzf-lua 有 fzf 原生引擎加持，超大代码库搜文件更迅速；mini.pick 不需要外部二进制依赖，快速场景（比如在当前已打开的文件中定位）更轻巧。

### mini.keymap——按键映射管理器

```lua
require("mini.keymap").setup()
```

mini.keymap 的核心功能不是替代 `vim.keymap.set`，而是提供了一个叫 `map_multistep` 的机制——给单个按键绑定多个候选动作。

详细配置在后面深度解读展开。

## nvim12 中的 mini.keymap 深度解读

这是 mini.keymap 最难理解也最有威力的部分。看代码：

```lua
local map_multistep = require("mini.keymap").map_multistep

-- Tab 在补全菜单中：下一个选项
map_multistep("i", "<Tab>", { "pmenu_next" })

-- Shift-Tab 在补全菜单中：上一个选项
map_multistep("i", "<S-Tab>", { "pmenu_prev" })

-- Enter：接受补全；如果不在补全状态，触发 mini.pairs 的回车处理
map_multistep("i", "<CR>", { "pmenu_accept", "minipairs_cr" })

-- Backspace：优先处理 mini.pairs 的配对删除
map_multistep("i", "<BS>", { "minipairs_bs" })

-- Tab 的完整链路：先试 snippet 下一占位符 → 试 snippet 展开 → 最后才试补全菜单下一项
local tab_steps = { "minisnippets_next", "minisnippets_expand", "pmenu_next" }
map_multistep("i", "<Tab>", tab_steps)

local shifttab_steps = { "minisnippets_prev", "pmenu_prev" }
map_multistep("i", "<S-Tab>", shifttab_steps)
```

**`map_multistep` 的工作原理**：

三个参数：模式（`"i"` 插入模式）、按键（`"<Tab>"`）、动作列表（Lua table）。插入模式下按 Tab 时，mini.keymap 从动作列表的第一个开始尝试——如果动作在当前状态不可用（比如没有补全菜单，`pmenu_next` 无效），自动跳到下一个。

所以 Tab 的完整行为链是：

1. **先试** `minisnippets_next`——如果在 snippet 占位符上，跳到下一个占位符
2. **不成功**则试 `minisnippets_expand`——如果当前输入是 snippet 触发器，展开 snippet
3. **还不成功**则试 `pmenu_next`——如果有补全菜单，选择下一项

这个"一个按键、多层尝试"的模式是 mini.keymap 最核心的设计思想。它解决了插件协作中最大的痛点：多个插件都想抢同一个快捷键。

如果不用 map_multistep，要么只能用手动调度方案（SnippetExpand 和 Completion 用不同快捷键），要么忍受冲突。map_multistep 让它们和谐共处——优先级写在数组的顺序里。

## nvim12 中的 mini.clue 深度解读

```lua
local miniclue = require("mini.clue")
miniclue.setup({
  triggers = {
    { mode = { "n", "x" }, keys = "<Leader>" },
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },
    { mode = "i", keys = "<C-x>" },
    { mode = { "n", "x" }, keys = "g" },
    { mode = { "n", "x" }, keys = "'" },
    { mode = { "n", "x" }, keys = "`" },
    { mode = { "n", "x" }, keys = '"' },
    { mode = { "i", "c" }, keys = "<C-r>" },
    { mode = "n", keys = "<C-w>" },
    { mode = { "n", "x" }, keys = "z" },
  },
  clues = {
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },
  window = {
    config = { width = "45" },
    delay = 200,
    scroll_down = "<C-d>",
    scroll_up = "<C-u>",
  },
})
```

**triggers（触发器）** 定义哪些按键会触发提示窗口。按 `<Leader>` 后等 200ms，mini.clue 弹出一个窗口，列出 `<Leader>` 开头的所有可用映射和说明。`[` 和 `]` 触发括号类快捷键提示。`g` 触发 goto 系列（`gg` 到文件头、`gd` 到定义、`gf` 打开文件等）。

**clues（提示内容）** 定义提示窗口里显示什么。`miniclue.gen_clues.xxx()` 是预设的提示组生成器，自动扫描当前 buffer 中可用的前缀映射，生成提示内容。

**window 配置** 控制提示窗口的外观和行为：

- `width = "45"`：窗口宽 45 个字符
- `delay = 200`：按下触发器后等 200ms 才弹窗。这个延迟很关键——它让 quick key 序列（比如 `[d` 和 `]d` 快速跳诊断）不受弹窗干扰，只有你停下来思考"接下来按什么"的时候才显示
- `scroll_down/scroll_up`：提示项太多时滚动

mini.clue 在 nvim12 中取代了 which-key（这也是为什么 `lua/plugins/which-key.lua` 被注释了）。两者区别：which-key 配置更灵活、社区更广、有颜色分类；mini.clue 更轻量、配置更少、和 mini 全家桶风格统一。nvim12 选 mini.clue 的原因很简单——既然全家都是 mini，加一个 clue 比加一个 which-key 更一致。

## nvim12 中的 mini.hipatterns 深度解读

mini.hipatterns 配了 5 个高亮器。前四个是纯文本关键词匹配，最后一个是最有技术含量的 hex color 预览。

关键词匹配的 Lua 模式（pattern）用了 `%f[%w]()` 和 `()%f[%W]` 这对边界限定：

- `%f[%w]` 是"如果下一个字符是单词字符则匹配"的前瞻断言
- `%f[%W]` 是"如果下一个字符是非单词字符则匹配"的前瞻断言
- `()` 捕获位置但不消耗字符

所以 `%f[%w]()FIXME()%f[%W]` 的意思是：匹配完整的单词 FIXME，要求前后都是非单词边界。这样 `FIXME` 被高亮，但 `FIXME123` 和 `PREFIX_FIXME` 都不会。这个精确性很重要——你不想让注释里的 `DOES_NOT_FIXME_ANYTHING` 也被错误高亮。

第二个高亮器 `hex_color` 调用了 `mini.hipatterns.gen_highlighter.hex_color()`。内置生成器，扫描形如 `#rrggbb`、`#rgb`、`#rrggbbaa` 的颜色代码，动态创建语法高亮组，把前景色设为代码指定的颜色。你在 `.css` 文件中写 `color: #ff6600;`，那个 `#ff6600` 就会以橘色显示。

## nvim12 中的 mini.starter 深度解读

starter 配置的两个核心：LOGO 和布局。

**ASCII art LOGO** 是用 `table.concat` 把 6 行字符串拼起来的。每行 42 个字符（含空格），拼出来是一个由方块字符组成的"LUV"字样——nvim12 作者的自定义标识。把 ASCII art 放配置中的好处：完全自定义，不需要外部文件，也不依赖任何图片加载器。

注释掉的 `content_hooks` 是 mini.starter 的布局引擎。每个钩子是一个"变换函数"：

- `aligning("center", "center")`：水平和垂直居中
- `adding_bullet()`：在每项前面加 `•` 符号
- `indexing("all", { "Builtin", "File" })`：给启动项编号
- `padding(0, 1)`：上下边距 0，左右边距 1

这些钩子的执行顺序很重要。先对齐再编号和先编号再对齐，效果不同。每个钩子接收上一钩子的输出，返回新的内容 table。典型的函数式流水线设计。

## 互相关联

mini.nvim 的模块不是孤立的，nvim12 里有几处协同：

**mini.completion ↔ LSP（第 06 章）**：mini.completion 消费 lspconfig 获取的补全数据，mini.snippets 处理补全中的 snippet 占位符跳转。三条链路串起来：LSP 服务器 → lspconfig → mini.completion → mini.snippets → mini.keymap（Tab 跳转）。

**mini.pick vs fzf-lua（第 08 章预览）**：nvim12 同时保留了两者。fzf-lua 用于重型搜索（跨项目 grep、大仓库文件搜索），mini.pick 用于轻型场景（当前目录文件、已打开 buffer 切换）。

**mini.clue 取代 which-key**：nvim12 的一个设计取舍。如果你之前用过 which-key，迁移到 mini.clue 的体验是：核心功能一致（按前缀显示提示），但 mini.clue 更轻量、不需要额外配置映射组信息。

**mini.keymap 关联多个 mini 模块**：map_multistep 的动作列表直接引用了其他 mini 模块的动作名：`minisnippets_next`（mini.snippets）、`minipairs_cr`（mini.pairs）、`pmenu_next`（mini.completion）。这也是 mini 生态的优势——模块之间天然懂得如何配合。

## 完整的 18 模块速查

| #   | 模块             | 类别     | nvim12 配置                          |
| --- | ---------------- | -------- | ------------------------------------ |
| 1   | mini.pairs       | 编辑增强 | `require("mini.pairs").setup()`      |
| 2   | mini.surround    | 编辑增强 | `require("mini.surround").setup()`   |
| 3   | mini.ai          | 编辑增强 | `require("mini.ai").setup()`         |
| 4   | mini.jump2d      | 编辑增强 | `require("mini.jump2d").setup()`     |
| 5   | mini.snippets    | 编辑增强 | `require("mini.snippets").setup()`   |
| 6   | mini.completion  | 补全     | `require("mini.completion").setup()` |
| 7   | mini.icons       | 界面     | `require("mini.icons").setup()`      |
| 8   | mini.statusline  | 界面     | `require("mini.statusline").setup()` |
| 9   | mini.starter     | 界面     | 自定义 ASCII art LOGO                |
| 10  | mini.cursorword  | 界面     | `require("mini.cursorword").setup()` |
| 11  | mini.indentscope | 界面     | `symbol = "┃"`                       |
| 12  | mini.hipatterns  | 界面     | 5 个高亮器（含 hex_color）           |
| 13  | mini.clue        | 界面     | 替代 which-key，200ms 延迟弹窗       |
| 14  | mini.cmdline     | 界面     | `require("mini.cmdline").setup()`    |
| 15  | mini.sessions    | 工具     | `require("mini.sessions").setup()`   |
| 16  | mini.diff        | 工具     | `require("mini.diff").setup()`       |
| 17  | mini.pick        | 工具     | `require("mini.pick").setup()`       |
| 18  | mini.keymap      | 工具     | map_multistep 多步映射               |

这就是 mini.nvim 的 18 个模块在 nvim12 里的全貌。从编辑到补全，从界面到工具，mini.nvim 几乎覆盖了一个编辑器需要的所有基本能力，而且每一个都不需要额外依赖。这也是它的特别之处——用一个整齐的 API 把所有碎片拼成了完整的编辑体验。

## 联系

- **第 06 章（LSP）** 和本章密切相关：mini.completion 的补全数据来自 lspconfig，两者配合的工作方式在上一章有详细说明。
- **第 08 章（非 mini 实用插件）** 会讲 fzf-lua、oil.nvim 等插件，和 mini.pick 形成对照。
- **第 04 章（插件系统）** 中提到的 `vim.pack.add` 机制就是加载 mini.nvim 全家的方式。

## 参考

- [mini.nvim GitHub](https://github.com/echasnovski/mini.nvim)
- 各模块帮助文档：`:help mini.pairs`、`:help mini.surround`……把 `xxx` 换成模块名就行
- nvim12 插件配置：`lua/plugins/mini.lua`（你的完整参考）

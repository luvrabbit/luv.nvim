# 非 mini 实用插件

前面几章讲的都是 nvim12 的内建能力或者 mini 生态。但我也用了一组非 mini 的外部插件，它们解决 mini 系列覆盖不到或者做得不够好的地方。

为什么不用 mini？mini 是一个精心设计的统一框架。每个模块独立，代码极小，可组合性强。但在某些场景下，外部插件确实做得更好：

- **模糊搜索**——mini.pick 是纯 Lua 实现，性能在小文件仓库上够用。fzf-lua 调用 Go 写的 fzf CLI，海量文件搜索优势明显。
- **文件管理**——mini.files 提供两栏式文件浏览。oil.nvim 把目录变成普通缓冲区，用 vim 原生按键操作文件，学习成本更低。
- **代码格式化**——mini 没有格式化模块。conform.nvim 接管了这份工作，支持按文件类型配置多个格式化器。
- **Markdown 渲染**——mini 没有相关能力。render-markdown.nvim 在编辑器内直显渲染后的 Markdown。
- **光标动画**——纯视觉愉悦，mini 不会做这类功能。smear-cursor.nvim 让光标移动带拖尾效果。

这五个插件构成了 nvim12 的非 mini 实用工具集。下面逐个拆解。

## fzf-lua:模糊搜索王者

文件：

```lua
-- lua/plugins/fzf-lua.lua
vim.pack.add({
  { src = "https://github.com/ibhagwan/fzf-lua", name = "fzf-lua" },
})

require("fzf-lua").setup({ "fzf-native" })

vim.keymap.set("n", "<leader>fg", "<Cmd>FzfLua live_grep<CR>", { desc = "open live grep" })
vim.keymap.set("n", "<leader>ff", "<Cmd>FzfLua files<CR>", { desc = "open files picker" })
vim.keymap.set("n", "<leader>fb", "<Cmd>FzfLua buffers<CR>", { desc = "open buffers picker" })
```

**解决的问题**：你处在一个几百个文件的项目里，要找一个包含特定关键字的文件，或者快速跳转到某个已知文件名的文件，或者在已打开的缓冲区列表里切。没有模糊搜索的话，你只能靠文件树手动翻，或者用 `:find` 但必须记住精确路径。

**fzf 的原理**：fzf-lua 是 golang 写的 [fzf 命令行工具](https://github.com/junegunn/fzf) 的 Neovim 前端。fzf 的核心算法是模糊匹配——你输入 `conform` 时，它能匹配 `lua/plugins/conform.lua`，因为你输入的字符以**正确的顺序**出现在目标字符串中，即使中间有间隔。fzf-native 是一个 C 语言扩展，把模糊匹配的计算从 Lua 推到原生层，速度提升数倍。

**nvim12 的三个绑定**：

- `<Leader>ff`——文件搜索。扫描当前工作目录下的所有文件，输入文件名片段即时过滤。最常用的快捷键。
- `<Leader>fg`——内容搜索（live grep）。底层调用 `rg`（ripgrep）或 `grep`，在文件内容中搜索匹配的行。适合"不记得文件名，只记得里面写了什么"的场景。
- `<Leader>fb`——缓冲区搜索。显示所有已打开的缓冲区，按名称过滤。比 `:bnext` 和 `:bprev` 高效得多。

**fzf-lua 和 mini.pick 的选择**：我两个都装了。fzf-lua 处理大规模搜索——跨文件 grep、浏览整个项目。mini.pick 处理小型快速选择——从弹出菜单里选一项、接住其他插件的列表数据。上一章（第 07 章）已经介绍了 mini.pick，这一章重点看 fzf-lua。

> GitHub: https://github.com/ibhagwan/fzf-lua

## oil.nvim:像编辑文本一样管理文件

文件：

```lua
-- lua/plugins/oil.lua
vim.pack.add({
  { src = "https://github.com/stevearc/oil.nvim", name = "oil" },
})

require("oil").setup()

vim.keymap.set({ "n" }, "<Leader>e", "<Cmd>Oil<CR>", { silent = true }, { desc = "open Oil explorer" })
```

**解决的问题**：传统的文件树插件（比如 NERDTree、nvim-tree）在侧边栏里展示文件树，你需要学一套独立的快捷键来操作：创建文件按 `a`，删除按 `d`，重命名按 `r`。oil 换了一个思路——它把目录展示为一个**普通文本缓冲区**：

```
..
lua/
  config/
    lazy.lua
    options.lua
    keymaps.lua
  plugins/
    colorscheme.lua
    conform.lua
    fzf-lua.lua
README.md
init.lua
```

你可以用 Vim 原生按键在这个缓冲区里移动——`j`/`k` 上下，`/` 搜索，`gg` 回到顶部。然后：

| 按键    | 动作                       |
| ------- | -------------------------- |
| `r`     | 重命名文件或目录           |
| `dd`    | 删除文件                   |
| `yy`    | 复制文件路径               |
| `p`     | 粘贴（移动文件到当前目录） |
| `Enter` | 打开文件或进入子目录       |
| `-`     | 返回上级目录               |

最妙的是 `yy` 和 `p`：你在一个目录的 oil 缓冲区里 `yy` 复制了一个文件，然后打开另一个目录的 oil 缓冲区，按 `p`——文件就移过来了。整个过程用的是 Vim 原生的寄存器操作逻辑，不需要学新的心智模型。

**nvim12 的绑定**：

- `<Leader>e`——映射到了 `<Cmd>Oil<CR>`，无论当前在哪个缓冲区，按这个键就打开当前文件所在目录的 oil 视图。

> GitHub: https://github.com/stevearc/oil.nvim

## conform.nvim:代码格式化引擎

文件：

```lua
-- lua/plugins/conform.lua
vim.pack.add({
  { src = "https://github.com/stevearc/conform.nvim", name = "conform" },
})

conform = require("conform")

conform.setup({
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "isort", "black" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_format = "fallback",
  },
})

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  conform.format({ lsp_format = "fallback" })
end, { desc = "Format buffer with conform" })
```

**解决的问题**：不同语言有不同的代码格式化工具——Python 有 Black、Lua 有 StyLua、Rust 有 rustfmt。你不想每次手动调用 `:!black %`，也不想记每个语言的格式化命令。conform 是一个统一接口：告诉它每种文件类型用什么工具，它负责调用并输出格式化后的内容。

**conform 和 LSP 格式化的关系**：LSP 服务器也能格式化代码。比如在 Python 文件里调用 `vim.lsp.buf.format()`，pyright 会返回格式化后的文本。那为什么还需要 conform？

因为 LSP 的格式化能力**有限**：

- LSP 一次只能用一个格式化器（一般是语言自带的那个）。
- Python 的典型工作流是：先 `isort` 整理 import 顺序，再 `black` 格式化代码。conform 可以**顺序执行多个格式化器**。
- 有些语言没有 LSP 或者 LSP 不支持格式化（比如 Lua 的 lua_ls 就没有 `textDocument/formatting` 能力，必须靠 StyLua）。

**配置拆解**：

```lua
formatters_by_ft = {
  lua = { "stylua" },
  python = { "isort", "black" },
},
```

`formatters_by_ft` 表告诉 conform：遇到 Lua 文件调用 `stylua`；遇到 Python 文件**先**运行 `isort`，**再**运行 `black`。执行顺序就是数组的顺序。

```lua
format_on_save = {
  timeout_ms = 500,
  lsp_format = "fallback",
},
```

`format_on_save` 让 conform 在每次保存文件时自动格式化。`timeout_ms = 500` 表示如果格式化器在 500 毫秒内没有返回，跳过这次格式化（避免阻塞保存操作）。`lsp_format = "fallback"` 是关键：对于 `formatters_by_ft` 里没有注册的文件类型（比如 Markdown、JSON），conform 会尝试调用 LSP 格式化。如果 LSP 也不支持，就什么也不做。

```lua
vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  conform.format({ lsp_format = "fallback" })
end, { desc = "Format buffer with conform" })
```

`<Leader>cf` 提供手动格式化。同时支持 Normal 和 Visual 模式——在 Visual 模式下，只格式化选中的代码块。

**格式化器的安装**：conform 只是一个调度器，不包含格式化器本身。你需要自己装：

- `pip install black isort`——Python
- `cargo install stylua`——Lua
- `rustup component add rustfmt`——Rust
- `npm install -g prettier`——JavaScript/TypeScript

也可以借助 Mason（第 06 章）来安装部分格式化器。conform 会自动在 `$PATH` 中查找对应的可执行文件。

> GitHub: https://github.com/stevearc/conform.nvim

## render-markdown.nvim:所见即所得的 Markdown 预览

文件：

```lua
-- lua/plugins/render-markdown.lua
vim.pack.add({
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
})
require("render-markdown").setup({})
```

**解决的问题**：在普通文本编辑器里编辑 Markdown，你看到的是一堆标记符号——`# 标题`、`**加粗**`、`` `代码` ``。这些标记占据了视觉空间，让你不容易看到"最终效果"。render-markdown.nvim 利用 Treesitter 解析 Markdown 语法树，在编辑器内直接渲染渲染后的样式：

```
# 标题→显示为巨大标题，`#` 符号被隐藏
**加粗**→显示为粗体文字，`**` 符号被隐藏
`代码`→显示为内嵌代码样式，反引号被隐藏
代码块→显示为带背景色的独立区块
表格→显示为对齐的表格
列表→显示为真实的列表符号
```

**自动启用**：我没加额外的 autocmd。render-markdown 默认只在 Markdown 文件（`.md` 扩展名）中激活。打开 `.md` 文件时自动渲染，回到其他文件类型时自动关掉。

**视觉辅助，不是导出**：render-markdown 只是编辑时的视觉增强，不会修改文件内容。它只控制文本在 Neovim 窗口中的**显示方式**，相当于做了一层"语法高亮增强"。真正的 Markdown 导出（HTML、PDF）还是靠 Pandoc 或其他工具。

> GitHub: https://github.com/MeanderingProgrammer/render-markdown.nvim

## smear-cursor.nvim:丝滑光标动画

文件：

```lua
-- lua/plugins/smear-cursor.lua
vim.pack.add({
  "https://github.com/sphamba/smear-cursor.nvim",
})

require("smear_cursor").setup({
  -- stiffness = 0.8,
  -- trailing_stiffness = 0.6,
  -- stiffness_insert_mode = 0.7,
  -- trailing_stiffness_insert_mode = 0.7,
  -- damping = 0.95,
  -- damping_insert_mode = 0.95,
  -- distance_stop_animating = 0.5,
})
```

**解决的问题**：严格来说它不解决任何"问题"——它只解决"审美"。光标在屏幕上移动时，smear-cursor 会在起始位置和终点位置之间绘制一串"拖尾"方块，看起来像光标"滑动"过去而不是"跳"过去。

**视觉工程细节**：smear-cursor 监听 `CursorMoved` 事件，计算移动距离和方向，在 Neovim 的屏幕网格上叠加额外的虚拟行。这些虚拟行的颜色从光标颜色渐变到透明，形成拖尾效果。它不影响实际的编辑操作——你按下的每个键依然立即生效，动画是纯视觉层。

**可调参数**（在 nvim12 中全部注释掉了）：

- `stiffness`——光标跟随的"刚性"。值越大，光标越紧贴实际位置；值越小，拖尾越长越松散。默认 0.8，范围 0~1。
- `damping`——动画的"阻尼"。值越大，拖尾滑行越慢。默认 0.95。
- `distance_stop_animating`——如果光标移动距离小于这个值（单位：单元格），跳过动画。避免在极小移动（比如按 `h` 移动一列）时也播放动画。

> GitHub: https://github.com/sphamba/smear-cursor.nvim

## 联系

这五个插件不是孤立的，它们之间以及和前面章节介绍的模块有一些值得注意的关联：

- **conform + Mason**：conform 只是一个调度器，需要实际的格式化器可执行文件。Mason（第 06 章）可以帮你安装部分格式化器，比如 `:MasonInstall stylua`。但 conform 本身不依赖 Mason——你只要确保格式化器在 `$PATH` 中就行，用 pip 或 cargo 手动安装效果相同。

- **fzf-lua vs mini.pick**：我同时装了两套模糊搜索方案，各有侧重：
  - fzf-lua 适合**大规模搜索**：在几千个文件中 grep、在项目根目录搜文件。调用 fzf-native 扩展后性能极好。
  - mini.pick 适合**小型快速选择**：接住 LSP 的引用列表（`<Leader>gr`）、跳转到符号定义、在几个缓冲区之间切。它不需要安装外部工具（Golang 的 fzf、Rust 的 rg），纯 Lua 启动更快。
  - 使用场景不重叠时，两个都可以存在。你不需要在它们之间二选一。

- **oil + mini.files**：mini 系列也有文件管理模块 `mini.files`，提供一个两栏式文件浏览器。oil 提供了一个完全不同的交互模型——目录即缓冲区。我只装了 oil，因为它的操作方式和 Vim 原生按键结合得更紧密。

## 参考

- fzf-lua: https://github.com/ibhagwan/fzf-lua
- oil.nvim: https://github.com/stevearc/oil.nvim
- conform.nvim: https://github.com/stevearc/conform.nvim
- render-markdown.nvim: https://github.com/MeanderingProgrammer/render-markdown.nvim
- smear-cursor.nvim: https://github.com/sphamba/smear-cursor.nvim

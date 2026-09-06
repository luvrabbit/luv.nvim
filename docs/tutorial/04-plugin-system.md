# 插件系统

前几章聊的都是 Neovim 的内建能力——选项、按键映射、自动命令、Lua 标准库。但你肯定不只是用内建功能写代码。语法高亮、代码补全、LSP、文件搜索——这些都是插件的活儿。

这一章回答三个问题：nvim12 的插件怎么组织、怎么加载、怎么配置。

## plugins/init.lua——插件的调度中心

nvim12 的插件全部在 `lua/plugins/` 目录下，一个文件对应一个插件（或一组相关插件）。12 个文件，12 个责任边界。

到这一章为止，你看到的 `require` 都是手动写的——`require("config.options")`、`require("config.keymaps")`。为什么插件不也这么干？因为我懒。手动写 `require("plugins.colorscheme")`、`require("plugins.conform")`……每加一个新插件就要改 init.lua，加一行 require。我一个懒人当然不会这么干：

```lua
for _, file in ipairs(vim.fn.readdir(vim.fn.stdpath("config") .. "/lua/plugins")) do
  if file:match("%.lua$") and file ~= "init.lua" then
    local modname = file:gsub("%.lua$", "")
    local ok, err = pcall(require, "plugins." .. modname)
    if not ok then
      vim.notify("plugins." .. modname .. " failed: " .. err, vim.log.levels.ERROR)
    end
  end
end
```

逐行解释：

- `vim.fn.stdpath("config")`——返回 Neovim 配置文件目录。对 nvim12 来说，因为设了 `NVIM_APPNAME=nvim12`，它返回 `~/.config/nvim12`。
- `vim.fn.readdir(...)`——列出目录里的所有文件。返回一个 Lua table，元素是文件名（不含路径）。
- `for _, file in ipairs(...)`——遍历每个文件。`ipairs` 保证顺序稳定，返回的是字典序：`colorscheme.lua`、`conform.lua`、`fzf-lua.lua`……`which-key.lua`。这个顺序决定了插件加载顺序。
- `if file:match("%.lua$")`——只处理 `.lua` 文件。如果目录里有 `.json` 或 `.txt`，跳过。
- `and file ~= "init.lua"`——跳过自己。不然 `plugins/init.lua` 被再次 require 会死循环。
- `file:gsub("%.lua$", "")`——把 `colorscheme.lua` 变成 `colorscheme`。这就是 require 用的模块名。
- `pcall(require, "plugins." .. modname)`——`pcall` 是 "protected call" 的缩写。它安全地执行 `require("plugins.colorscheme")`，如果执行出错（比如语法错误、依赖缺失、插件 API 变更），`pcall` 捕获错误而不崩溃。第一个返回值 `ok` 是布尔值，true 表示成功；第二个 `err` 是错误消息（如果失败）。
- 失败时 `vim.notify(..., vim.log.levels.ERROR)`——在 Neovim 消息区显示红色错误，不影响其他插件继续加载。

这套机制有一个关键好处：**加新插件只需要新建一个文件，不用改 init.lua。** 你把一个 `foo.lua` 丢进 `lua/plugins/`，重启 Neovim，它自动被 require。不用编辑 init.lua，不用加一行 require。这个"约定优于配置"的设计，比手动维护 require 列表省心得多。

（这也是为什么 `which-key.lua` 被注释而非删除：注释掉文件内容比删除文件更安全，万一哪天又想用回来，把注释去掉就好。已注释的插件不会被 require 报错，因为文件还在，require 不会失败——只是内部无操作而已。）

## 单个插件的三种配置模式

每个 `plugins/*.lua` 文件通常做三件事：用 `vim.pack.add` 声明插件源、调用 `setup()` 配置插件、可选地注册按键映射或自动命令。按配置方式，nvim12 的插件分三类。

### 自配置型（Self-configuring）

最常规的模式。插件需要你显式调用它的 `setup()` 函数来初始化，`setup()` 的参数就是配置项。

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

流程很清楚：`vim.pack.add` 声明 → `require` 获取模块 → `setup()` 传递配置 → 可选按键映射。这个模式占了 nvim12 插件的大多数，包括 `mason.nvim`、`fzf-lua`、`oil.nvim`、`render-markdown.nvim`、`smear-cursor.nvim` 和 `mini.nvim` 的 18 个子模块。

```lua
-- lua/plugins/colorscheme.lua
vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
  { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" },
  { src = "https://github.com/ellisonleao/gruvbox.nvim", name = "gruvbox.nvim" },
})
vim.cmd.colorscheme("tokyonight-moon")
```

colorscheme 稍有不同：`vim.pack.add` 安装了四个主题，但最后只激活了 `tokyonight-moon`。换主题就是改这一行，其他三个留着方便下次想换时直接用。

### 事件驱动型（Event-driven）

有些插件不需要在 Neovim 启动时就完全初始化。事件驱动模式把初始化动作推迟到某个自动命令触发时。

```lua
-- lua/plugins/nvim-treesitter.lua
vim.pack.add({
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter" },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(ev.buf, lang)
    end
  end,
})
```

这里 Treesitter 没有调用任何 `setup()`——它通过 `FileType` 自动命令，在打开文件时检测文件类型、启动对应语言的 Tree-sitter 解析器。你不用显式调用任何东西，打开一个 `.py` 文件，Python 语法高亮自动生效。

LSP 配置也是事件驱动的：

```lua
-- lua/plugins/nvim-lspconfig.lua
vim.lsp.enable("pyright")
vim.lsp.enable("lua_ls")
vim.lsp.enable("clangd")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    -- 在 LSP 连接成功后设置快捷键
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Goto definition" })
    vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = ev.buf, desc = "Hover documentation" })
    -- ... 更多按键映射
  end,
})
```

`vim.lsp.enable` 在 Neovim 0.10+ 里是声明式激活 LSP 服务器的方式。`LspAttach` 自动命令在每次 LSP 连接到一个 buffer 时触发，在这个时机注册键位，保证映射只在有 LSP 的 buffer 里存在。

### 开箱即用型（Plug-and-play）

最简单的模式。声明依赖、调用 `setup()`、结束。甚至 `setup()` 参数都是可选的。

```lua
-- lua/plugins/smear-cursor.lua
vim.pack.add({
  "https://github.com/sphamba/smear-cursor.nvim",
})
require("smear_cursor").setup({})
```

```lua
-- lua/plugins/render-markdown.lua
vim.pack.add({
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
})
require("render-markdown").setup({})
```

这类插件通常有合理的默认值，甚至可以不传参数——`setup({})` 和 `setup()` 完全一样。写出来只是为了明确表达"这个插件已经配置好了"，而不是忘了配置。

注意 `smear-cursor.lua` 的 `vim.pack.add` 调用方式略有不同：它传的是字符串而非带 `name` 的 table。`vim.pack.add` 接受两种格式：`{src = url, name = name}` 显式指定名字，或者直接用 URL 字符串，名字从 URL 自动推断。

这三种模式不是互斥的。同一个插件可以自配置核心功能，同时用自动命令做延迟初始化。模式只是描述"配置的主要表达方式"——理解了这三种，任何插件配置都能归类。

## 懒加载策略（简要）

nvim12 没有做懒加载。所有插件在启动时一次性加载。原因很简单：nvim12 只有 12 个插件，启动已经很快（加载全部也在 50ms 以内）。懒加载（通过 `:help pack-add` 的 `opt` 目录配合自动命令按需加载）是插件数超过 50 个时的优化手段——在 nvim12 的体量下，简单胜过高效。

## nvim12 插件全景表

| 文件                  | 插件                                          | 类型 | 功能                                                                                                             |
| --------------------- | --------------------------------------------- | ---- | ---------------------------------------------------------------------------------------------------------------- |
| `colorscheme.lua`     | tokyonight / catppuccin / rose-pine / gruvbox | UI   | 四个主题，当前激活 tokyonight-moon                                                                               |
| `conform.lua`         | conform.nvim                                  | 工具 | 代码格式化（lua: stylua, python: isort + black），保存时自动格式化                                               |
| `fzf-lua.lua`         | fzf-lua                                       | 工具 | 模糊搜索（文件/内容/buffer），使用 fzf-native 后端                                                               |
| `mason.lua`           | mason.nvim                                    | LSP  | LSP 服务器安装器，`:Mason` 打开图形界面                                                                          |
| `mini.lua`            | mini.nvim（18 个模块）                        | 综合 | 编辑增强（surround/pairs/ai） + 界面（icons/statusline/starter） + 工具（diff/sessions/pick） + 按键提示（clue） |
| `nvim-lspconfig.lua`  | nvim-lspconfig                                | LSP  | LSP 服务器配置：pyright / lua_ls / clangd                                                                        |
| `nvim-treesitter.lua` | nvim-treesitter                               | 解析 | 语法高亮，`FileType` 自动命令触发                                                                                |
| `oil.lua`             | oil.nvim                                      | 工具 | 以 buffer 方式编辑目录                                                                                           |
| `render-markdown.lua` | render-markdown.nvim                          | UI   | Markdown 实时渲染预览                                                                                            |
| `smear-cursor.lua`    | smear-cursor.nvim                             | UI   | 光标平滑移动动画                                                                                                 |
| `which-key.lua`       | which-key.nvim                                | UI   | 已注释，改用 `mini.clue`（在 `mini.lua` 中配置）                                                                 |

## 联系

- 本章每个插件都会在后续章节详细展开：第五章（UI 插件）、第六章（LSP 系统）、第七章（工具插件）、第八章（mini.nvim 模块）。
- `colorscheme.lua` 中激活主题的 `vim.cmd.colorscheme` 依赖于第二章讲过的 `vim.opt.termguicolors = true`——没有这个选项，主题颜色会显示异常。
- LSP 系统由 `mason.lua` + `nvim-lspconfig.lua` 两个文件协同工作。第六章会完整解释它们的协作关系。

## 参考

- `:help lua-require`——Lua require 机制详解
- `:help pcall`——保护调用，错误处理
- `:help vim.fn.readdir()`——目录列表函数
- `:help vim.fn.stdpath()`——标准路径查询
- `:help autocmd`——自动命令
- `:help pack-add`——Neovim 内建包管理

这些 help 文档可能比较长，可以用 `/` 搜索关键词快速定位。

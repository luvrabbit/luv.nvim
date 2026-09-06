# LSP：让编辑器理解代码

前几章我们搭了编辑器的骨架：选项、快捷键、包管理器、插件架构。但一个编辑器真的"懂"你的代码吗？按下 `gd` 能跳转到函数定义，打字自动补全，鼠标悬停能看到文档。这些能力不靠正则匹配，不靠关键词搜索，靠的是一个叫 LSP 的东西。

## LSP 协议是什么

Language Server Protocol（LSP）是 Microsoft 在 2016 年发布的协议，定义了编辑器（客户端）和语言服务器（服务端）之间的通信标准。核心思路其实很简单：编辑器负责 UI 和文本编辑，语言服务器负责分析和理解代码，两边通过 JSON-RPC 协议对话。

通信模式是典型的请求-响应：

```
编辑器（客户端）                 语言服务器（服务端）
     │                                │
     │──── textDocument/definition ───→│
     │                                │  ┌ 查找符号定义
     │                                │  └ 返回位置信息
     │←── {uri, range} ──────────────│
     │                                │
     │──── textDocument/complete ────→│
     │                                │  ┌ 分析上下文
     │                                │  └ 生成补全列表
     │←── CompletionList ────────────│
     │                                │
```

三种消息类型：

| 类型             | 方向          | 是否需要回复     | 举例                                   |
| ---------------- | ------------- | ---------------- | -------------------------------------- |
| **Request**      | 编辑器→服务器 | 必须回复         | `textDocument/definition` 请求定义位置 |
| **Response**     | 服务器→编辑器 | 匹配一条 Request | 返回位置信息或错误                     |
| **Notification** | 双向          | 不需要回复       | `textDocument/didOpen` 通知文件已打开  |

LSP 最大的价值是标准化。一个语言服务器写好之后，所有支持 LSP 的编辑器都能用。写一个 pyright，所有编辑器都能获得 Python 的跳转、补全、诊断、重命名。不用对每个编辑器分别写一版集成。编辑器也不用为每种语言单独写分析器。这就是把 N×M 问题变成了 N+M 问题。

## Neovim LSP 的三层架构

Neovim 的 LSP 体系分三层，职责清晰，一层叠一层：

```
┌────────────────────────────────────────┐
│  mason.nvim         安装/管理 LSP 服务器  │  ← 安装层
├────────────────────────────────────────┤
│  nvim-lspconfig     服务器启动配置         │  ← 配置层
├────────────────────────────────────────┤
│  vim.lsp            Neovim 内置客户端      │  ← 核心层
└────────────────────────────────────────┘
```

**vim.lsp** 是 Neovim 核心内置的 LSP 客户端。它实现了 JSON-RPC 通信、请求管理、诊断汇聚、补全数据接口这些核心功能。不需要装任何插件就能用。运行 `:help lsp` 可以看到全量文档。

**nvim-lspconfig** 是一个社区插件，为每种语言服务器提供启动配置：怎么启动进程、传什么参数、设置什么初始化选项。装好服务器之后，一行代码就能激活它。nvim12 里的配置是这样的：

```lua
-- lua/plugins/nvim-lspconfig.lua
vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
})

vim.lsp.enable("pyright")
vim.lsp.enable("lua_ls")
vim.lsp.enable("clangd")
```

`vim.lsp.enable()` 是 Neovim 0.11 引入的新 API。它在后台自动加载 nvim-lspconfig 的对应配置，不需要手动调用 `lspconfig.pyright.setup({})`。代码量从几行变成了一行。

**mason.nvim** 是一个统一安装界面。帮你下载和管理 LSP 服务器、DAP 调试器、linter、formatter 这些工具。nvim12 的配置很简单：

```lua
-- lua/plugins/mason.lua
vim.pack.add({
  { src = "https://github.com/mason-org/mason.nvim", name = "mason" },
})

require('mason').setup()
```

三层的分工：mason 负责"装"，lspconfig 负责"配"，vim.lsp 负责"跑"。别让某一层做它不该做的事。

## Mason：服务器安装器

Mason 是这三层里最直观的一个。运行 `:Mason` 会打开一个管理窗口，左侧列出所有可安装的工具，右侧显示当前选中工具的详细信息。

安装流程：

1. 打开 `:Mason` 窗口
2. 用 `/` 搜索你要的语言服务器，比如 `pyright`
3. 光标移到目标行，按 `i` 键安装
4. 状态栏会显示安装进度

Mason 把安装好的工具放到 nvim12 专属的目录：

```
~/.local/share/nvim12/mason/
```

目录结构大致是这样：

```
mason/
├── bin/
│   ├── pyright            # Python 服务器
│   ├── lua-language-server # Lua 服务器
│   └── clangd             # C/C++ 服务器
└── packages/
    ├── pyright/
    ├── lua-language-server/
    └── clangd/
```

因为设置了 `NVIM_APPNAME=nvim12`，Mason 会自动用 `nvim12` 的 data 目录，和你日常的 Neovim 配置互不干扰。这也是多套配置共存的基础。每套配置有独立的 Mason 目录，互不冲突。

**Mason 的职责止于安装**。它把服务器二进制文件放到路径里，然后就退出了。启动配置是 lspconfig 的事，通信协议是 vim.lsp 的事。装好之后如果服务器不工作，别找 Mason，去查 lspconfig 和 LspInfo。

## nvim-lspconfig：服务器配置

nvim-lspconfig 维护了大量语言服务器的启动配置。每种服务器的配置包括：

- 命令行启动参数（`cmd`）
- 初始化选项（`capabilities`、`settings`）
- 项目根目录检测逻辑（`root_dir`）

nvim12 当前配了三台服务器：

| 语言   | 服务器  | 文件类型           |
| ------ | ------- | ------------------ |
| Python | pyright | .py                |
| Lua    | lua_ls  | .lua               |
| C/C++  | clangd  | .c, .cpp, .h, .hpp |

`vim.lsp.enable()` 的底层逻辑是：

1. 在 nvim-lspconfig 的服务器注册表里找对应名称
2. 用默认配置启动该服务器
3. 当 Neovim 打开匹配的文件类型时自动触发

如果需要自定义某个服务器的设置，可以用 `vim.lsp.config()` 来覆盖：

```lua
vim.lsp.enable("pyright")

-- 可选：覆盖 pyright 的设置
vim.lsp.config("pyright", {
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "strict",
      },
    },
  },
})
```

nvim12 没有做额外的自定义设置，所有服务器都用 nvim-lspconfig 提供的默认值。对大多数人来说，这已经够了。如果你需要特定项目的配置，可以在项目根目录放 `pyproject.toml` 或 `.vim/config.lua` 来做项目级覆盖。

## LSP 快捷键：LspAttach autocmd

LSP 的功能需要快捷键才能用。nvim12 通过在 `LspAttach` 事件上挂载 autocmd 来注册快捷键。`LspAttach` 是 Neovim 在 LSP 客户端连接到某个 buffer 时触发的事件。

完整的配置原文：

```lua
-- lua/plugins/nvim-lspconfig.lua
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local map = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = ev.buf, desc = desc })
    end

    map("gd", vim.lsp.buf.definition, "Goto definition")
    map("gD", vim.lsp.buf.declaration, "Goto declaration")
    map("gi", vim.lsp.buf.implementation, "Goto implementation")
    map("gr", vim.lsp.buf.references, "Goto references")
    map("gy", vim.lsp.buf.type_definition, "Goto type definition")
    map("gl", vim.diagnostic.open_float, "show line diagnostics")
    map("K", vim.lsp.buf.hover, "Hover documentation")
    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>cd", vim.diagnostic.open_float, "Diagnostic float")
    map("[d", vim.diagnostic.goto_prev, "Prev diagnostic")
    map("]d", vim.diagnostic.goto_next, "Next diagnostic")
    map("<C-k>", vim.lsp.buf.signature_help, "Signature help")
  end,
})
```

逐行解释：

- `vim.api.nvim_create_autocmd("LspAttach", {...})`：注册一个 LspAttach 事件监听器。
- `local map = function(keys, func, desc) ... end`：一个本地辅助函数，用 `vim.keymap.set` 在 Normal 模式下注册按键映射。`buffer = ev.buf` 表示快捷键只对当前 buffer 生效，不影响全局。
- 每个 `map(...)` 调用注册一个快捷键。

完整的快捷键速查表：

| 快捷键       | LSP 方法                          | 作用                       |
| ------------ | --------------------------------- | -------------------------- |
| `gd`         | `textDocument/definition`         | 跳转到符号定义             |
| `gD`         | `textDocument/declaration`        | 跳转到符号声明             |
| `gi`         | `textDocument/implementation`     | 跳转到符号实现             |
| `gr`         | `textDocument/references`         | 查找所有引用               |
| `gy`         | `textDocument/typeDefinition`     | 跳转到类型定义             |
| `K`          | `textDocument/hover`              | 悬停显示文档               |
| `<Leader>rn` | `textDocument/rename`             | 重命名符号                 |
| `<Leader>ca` | `textDocument/codeAction`         | 代码操作（快速修复等）     |
| `gl`         | `textDocument/publishDiagnostics` | 当前行诊断浮窗             |
| `<Leader>cd` | `textDocument/publishDiagnostics` | 诊断浮窗（同上，备选键位） |
| `[d`         | (无)                              | 上一个诊断                 |
| `]d`         | (无)                              | 下一个诊断                 |
| `<C-k>`      | `textDocument/signatureHelp`      | 函数签名提示               |

注意 `gl` 和 `<Leader>cd` 绑了同一个函数 `vim.diagnostic.open_float`。`[d` 和 `]d` 不是 LSP 协议的方法，而是 Neovim 的诊断导航工具，内部用 LSP 提供的诊断数据。

`LspAttach` 的好处是：快捷键只在 LSP 连接的 buffer 里生效。打开一个纯文本文件时，这些快捷键不会注册。不会污染全局命名空间。

## Completion 衔接：LSP 到 mini.completion

LSP 的补全能力通过 `textDocument/completion` 请求提供。数据流是这样走的：

```
打字触发补全
     │
     ▼
vim.lsp 收到文本变化 → 发送 textDocument/completion 请求
     │
     ▼
语言服务器返回 CompletionList（含候选词、类型、文档）
     │
     ▼
Neovim 内置的 omnifunc 把 LSP 数据暴露给补全 UI
     │
     ▼
mini.completion 读取 omnifunc，渲染弹出菜单
```

不用 nvim-cmp 也能有很好的补全体验。mini.completion 比 nvim-cmp 轻得多，几乎没什么配置负担：

```lua
-- lua/plugins/mini.lua（相关代码段）
require("mini.completion").setup()
```

配合 mini.keymap 定义补全菜单的交互逻辑：

```lua
-- lua/plugins/mini.lua（相关代码段）
local map_multistep = require("mini.keymap").map_multistep
map_multistep("i", "<Tab>", { "pmenu_next" })
map_multistep("i", "<S-Tab>", { "pmenu_prev" })
map_multistep("i", "<CR>", { "pmenu_accept", "minipairs_cr" })
map_multistep("i", "<BS>", { "minipairs_bs" })

local tab_steps = { "minisnippets_next", "minisnippets_expand", "pmenu_next" }
map_multistep("i", "<Tab>", tab_steps)

local shifttab_steps = { "minisnippets_prev", "pmenu_prev" }
map_multistep("i", "<S-Tab>", shifttab_steps)
```

`map_multistep` 是多步键映射：每次按 Tab，mini.keymap 会依次试列表里的动作，取第一个能执行的。所以 Tab 的行为是：先看能不能跳向下一个代码段占位符（minisnippets_next），不行就尝试展开代码段（minisnippets_expand），都不行就当作补全菜单的下一个选项（pmenu_next）。

整个过程不需要手动配置 LSP 补全触发。mini.completion 会自动监听 Insert 模式下的文本变化，调用 omnifunc，拿到 LSP 的补全数据，然后渲染浮窗。打字太快不会频繁触发，因为它内置了 debounce。mini.completion 的详细信息在第 07 章展开。

## 诊断三板斧

配置好 LSP 之后，三个命令是你最需要记住的：

**`:LspInfo`**
显示当前 buffer 的 LSP 连接状态：哪个服务器连了、是否正常运行、根目录检测到哪里了。这是 LSP 故障排查的第一站。如果输出是空的，说明没有 LSP 服务器连到当前 buffer。如果显示某个服务器状态是 "stopped"，说明启动过程出错了。

```
LSP client(s) information for buffer 1
  Client: pyright (id 1, root_dir: /home/user/project)
    file types:      python
    capabilities:    textDocument/completion, textDocument/definition, ...
```

**`:Mason`**
打开 Mason 管理窗口，检查服务器是否已安装。已安装的服务器前面显示图标 `✓`，可安装的显示 `◇`，正在下载的显示 `↓`。如果服务器没列出来，需要先安装。

**`:checkhealth lsp`**
运行内置的健康检查，只聚焦 LSP 相关项：

```
## nvim-lspconfig
  - OK: pyright found
  - WARNING: Lua language server not found. Install via :Mason.
```

不加 `lsp` 参数的 `:checkhealth` 会检查所有东西，花的时间更长。指定 `lsp` 可以快速聚焦。

## 日志与调试

LSP 通信是后台透明的过程。服务器不按预期工作时，看不到错误信息确实挺让人沮丧的。这时候需要打开日志。

**开启调试日志**：

```vim
:lua vim.lsp.set_log_level("debug")
```

日志级别从低到高：`OFF`（默认）、`ERROR`、`WARN`、`INFO`、`DEBUG`。`DEBUG` 级别最详细，会记录每一次 JSON-RPC 消息的收发。

**日志文件位置**：

```
~/.local/state/nvim12/lsp.log
```

用 Neovim 打开它：

```vim
:e ~/.local/state/nvim12/lsp.log
```

日志文件里关键的标记：

| 前缀      | 含义                    |
| --------- | ----------------------- |
| `[START]` | Neovim 向服务器发送请求 |
| `[RECV]`  | Neovim 收到服务器的响应 |
| `[ERROR]` | 通信过程中的错误        |
| `--->`    | 向服务器写入的数据      |
| `<---`    | 从服务器读取的数据      |

典型日志片段：

```
[DEBUG] 2025-07-01 10:30:00 [lsp] client 1: ---> textDocument/definition(15)
[DEBUG] 2025-07-01 10:30:00 [lsp] client 1: <--- response(15)
```

重要的初始化流程阶段：

1. **`initialize`**：客户端和服务器握手，交换能力信息。这一步失败的话，`LspInfo` 会显示服务器已停止。
2. **`textDocument/didOpen`**：文件打开时通知服务器开始分析。如果这一步没执行，服务器不知道你在编辑什么文件。
3. **`textDocument/didChange`**：每次文本变化时增量通知。

**调试技巧**：把 `lsp.log` 的内容复制粘贴给 AI，同时附上你的 nvim-lspconfig 配置，通常几秒之内就能找到问题。比自己逐行读日志高效得多。

排查完了记得把日志级别关掉，不然日志文件会不断膨胀：

```vim
:lua vim.lsp.set_log_level("off")
```

## 常见坑与解决方案

### LSP 服务器已安装但不启动

最常见的症状：运行 `:LspInfo` 显示 "No client attached"。原因通常是 root_dir 检测失败。

LSP 服务器需要一个项目根目录才能启动。nvim-lspconfig 的 root_dir 检测逻辑是自下而上搜索特征文件：`.git`、`package.json`、`pyproject.toml`、`Cargo.toml`、`Makefile` 等。如果这些文件都没找到，服务器就不启动。

**解决方案**：在项目根目录创建标记文件。

```bash
touch ~/my-scripts/.git  # 空目录也能识别为项目
```

或者用 vim.lsp.config 显式设置 root_dir：

```lua
vim.lsp.config("pyright", {
  root_dir = vim.fn.getcwd(),
})
```

### 多个 LSP 服务器冲突

不同服务器可能提供重复的功能。比如 lua_ls 提供格式化能力，而 stylua（通过 conform.nvim）也提供格式化能力。同时启用两个会导致编辑时格式化互相覆盖或触发两次。

nvim12 的 conform.nvim 配置可以协调这个问题。通过 `lsp_format = "fallback"` 选项，先让 LSP 服务器处理格式化，如果 LSP 不支持格式化，再由 conform 接手。这样避免了冲突：

```lua
-- conform.nvim 配置片段
lsp_format = "fallback",
```

### Completion 不显示

补全不出弹窗时，按顺序排查：

1. `:LspInfo` 检查 LSP 服务器是否已连接到当前 buffer。没连上就不可能补全。
2. `:checkhealth mini.completion` 检查 mini.completion 状态。如果显示配置有问题，照着提示修。
3. `:checkhealth lsp` 检查 LSP 服务器是否可用。如果 pyright 没找到，去 Mason 安装。

### Mason 安装失败

Mason 从 GitHub Releases 下载二进制文件。网络不通时安装会失败。可以手动安装：

```bash
# 例如手动安装 pyright
npm install -g pyright
```

手动安装的服务器会被系统 PATH 找到，Mason 也能识别为已安装。

## 联系

- **LSP 的快捷键（gd, gr, K 等）定义在第 02 章**。第 02 章讲了 `vim.keymap.set` 的用法，本章的 `LspAttach` autocmd 就是用这个 API 注册的 buffer 局部映射。
- **Completion 详情在第 07 章**。mini.completion 的完整配置、行为定制、snippet 集成都在那里展开。
- **Conform + LSP 的格式化协调在第 08 章**。conform.nvim 的 `lsp_format = "fallback"` 选项保证了 LSP 和外部格式化工具不打架。
- **第 03 章的 vim.pack 是 Mason 和 nvim-lspconfig 的加载基础**。没有包管理器，这些插件装不进来。
- **第 04 章的插件系统解释了 `vim.pack.add` 的执行时机**。理解它能帮你判断 LSP 插件是在哪一步加载的。

## 参考

- [LSP 规范](https://microsoft.github.io/language-server-protocol/)：Microsoft 官方的协议定义，详细说明了每种请求的参数和返回值
- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)：社区 LSP 服务器配置库，支持 100+ 种服务器
- [mason.nvim](https://github.com/williamboman/mason.nvim)：统一安装管理器，可安装 LSP、DAP、linter、formatter
- `:help lsp`：Neovim 内置 LSP 客户端文档
- `:help vim.lsp.set_log_level`：LSP 日志配置
- `:help vim.lsp.enable`：`vim.lsp.enable()` API 文档
- `:help LspAttach`：LspAttach 事件参考

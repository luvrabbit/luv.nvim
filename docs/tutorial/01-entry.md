# 配置入口

Neovim 的启动过程不算复杂，但可能你也会好奇，为什么 `init.lua` 能自动生效、为什么 `require("config.options")` 会找到 `lua/config/options.lua`？以及相关的环境变量有哪些？这一章或许会解答这些疑问


## Neovim 可执行文件是什么

在开始之前，先介绍一个技巧：我电脑上有**两个** Neovim 版本，同时有两套对应的配置，这时候可以通过两个脚本进行隔离：0.11版本是我之前使用lazyvim时候的版本，在0.12正式版出来之后我又想试试0.12，于是就研究了一下这个办法

| 命令 | 实际二进制 | 版本 | 配置 |
|------|-----------|------|------|
| `nvim` | `/usr/bin/nvim` | 0.11.3 | lazyvim |
| `nvim12` | `/home/luv/.local/nvim-linux-x86_64/bin/nvim` | 0.12.2 | nvim12 |

两个启动脚本我都放在 `~/.local/bin/` 下,这个路径在PATH环境变量中，启动脚本如下：
```bash
#!/bin/sh
export NVIM_APPNAME=nvim12
exec /home/luv/.local/nvim-linux-x86_64/bin/nvim "$@"
```

这个脚本做了两件事：
1. 设置 `NVIM_APPNAME=nvim12`，让 Neovim 读取 `~/.config/nvim12/` 下的配置
2. 用 `exec` 跳转到 0.12 版的可执行文件，把命令行参数 `"$@"` 原样传递

不同机器上路径可能不同，取决于安装方式：

- **包管理器**：类似于Ubuntu/Debian 用 `apt install neovim`，macOS 用 `brew install neovim`这样，方便快捷
- **手动下载二进制** 不需要安装，下载后给可执行权限直接运行。可控性高

检查当前安装细节用 `nvim --version`，我这里使用了脚本启动所以是：`nvim12 --version`
```
NVIM v0.12.2
Build type: Release
LuaJIT 2.1.1741730670
Run "nvim12 -V1 -v" for more info
```

### 启动时发生了什么

从执行 `nvim12` 到出现编辑界面，中间发生的事可以用三句话概括：

1. **加载配置文件**。Neovim 根据环境变量定位配置文件所在的目录，然后执行该目录下的 `init.lua`。
2. **加载插件**。`init.lua` 运行过程中通过 `require()` 或包管理器调用，把插件脚本逐个加载到内存。
3. **渲染用户界面**。初始化完成后，Neovim 进入等待状态，绘制编辑界面，等待你的键盘操作。

## 关键环境变量

我想和很多终端新手一样，很多时候都不知道配置文件从哪里加载的，在neovim中也就是：**Neovim 怎么知道读哪个目录下的 init.lua？**

答案是一组环境变量。

### $NVIM_APPNAME：配置共存的关键

它的行为非常直接：

- **默认值**是 `nvim`。如果不设置 `NVIM_APPNAME`，Neovim 读取 `$XDG_CONFIG_HOME/nvim/init.lua`。一般来说XDG_CONFIG_HOME指定的是~/.config
- **设成别的值**就读取对应的子目录。比如 `NVIM_APPNAME=nvim12` 时，读取 `$XDG_CONFIG_HOME/nvim12/init.lua`。

这就是 nvim12 能和你的默认配置共存的原因。我电脑上有两套配置：

| 命令 | NVIM_APPNAME | 配置目录 | 二进制 |
|------|-------------|---------|--------|
| `nvim` | `lazyvim` | `~/.config/lazyvim/` | /usr/bin/nvim (0.11.3) |
| `nvim12` | `nvim12` | `~/.config/nvim12/` | 手动下载的 0.12.2 |

前面的脚本 `~/.local/bin/nvim12` 同时做了"选版本"和"选配置"两件事，一个命令就能启动正确的 Neovim 和正确的配置。

如果你想自己从零搭建，先用原始方式跑一遍：

```bash
NVIM_APPNAME=nvim nvim
```

等确认配置没问题，再写启动脚本。放在 `$PATH`目录中就行了，类似这样：

```bash
#!/bin/sh
export NVIM_APPNAME=nvim12
exec /path/to/your/nvim "$@"
```

### XDG 基础路径规范

Neovim 遵循 [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/)，用三个环境变量划分数据、配置、状态三个维度：

| 环境变量 | 默认值 | nvim12 下的实际路径 | 存放内容 |
|---------|--------|-------------------|---------|
| `$XDG_CONFIG_HOME` | `~/.config` | `~/.config/nvim12/` | `init.lua`、`lua/` 配置目录 |
| `$XDG_DATA_HOME` | `~/.local/share` | `~/.local/share/nvim12/` | 已安装的插件 |
| `$XDG_STATE_HOME` | `~/.local/state` | `~/.local/state/nvim12/` | LSP 日志、undo 历史、session 数据 |

**实际验证一下**。打开 nvim12 后执行：

```
:echo stdpath("config")
:echo stdpath("data")
:echo stdpath("state")
```

你会看到三个路径，和上表一一对应。

## init.lua 的职责

`init.lua` 是 Neovim 配置的**唯一入口文件**。Neovim 启动时，自动定位到配置目录，然后以固定顺序查找加载策略：

1. 如果有 `init.lua`，直接执行它（这是最常见的策略，也是 nvim12 的做法）。
2. 如果没有 `init.lua` 但有 `init.vim`，执行 Vimscript 版的配置入口。
3. 两者都没有，Neovim 以默认配置启动，你看到的是一个白板的 Vim 体验。

### nvim12 的 init.lua

我的 `~/.config/nvim12/init.lua`如下：

```lua
require("vim._core.ui2").enable({})

-- bootstrap nvim and your plugins
require("config.keymaps")
require("config.options")
require("plugins")

-- clipboard connect with system
vim.opt.clipboard = "unnamedplus"

-- for tmux color
vim.opt.termguicolors = true
```

逐行解释：

```lua
require("vim._core.ui2").enable({})
```

这行调用 Neovim 0.12+ 新增的内部 UI 子系统。`vim._core.ui2` 是 Neovim 团队重构渲染层的产物，让界面响应更快、更稳定。`{}` 是配置表，留空意味着全部使用默认值。这里可以暂时不用管
```lua
require("config.keymaps")
require("config.options")
require("plugins")
```

这三条 `require` 是将配置做了一个分块。它们分别加载三个模块：

- `config.keymaps` → 快捷键定义（`lua/config/keymaps.lua`）
- `config.options` → 编辑器选项（`lua/config/options.lua`）
- `plugins` → 所有第三方插件（`lua/plugins/init.lua`）

```lua
vim.opt.clipboard = "unnamedplus"
vim.opt.termguicolors = true
```

这两行用于绑定系统剪贴板和启用真彩色。之所以留在 `init.lua` 顶层而不是放到 `config/options.lua`，是因为它们可能会和模块配置有依赖关系。剪贴板需要在插件加载前设置，真彩色在早期设定能避免闪烁。

**设计原则**：`init.lua` 只做"引入"，不做"实现"。在 `init.lua` 里尽量不要添加多余的选项配置或插件定义等。

## require() 机制与 Lua 模块

`require()` 是 Lua 内置的函数，Neovim 利用了 Lua 的模块搜索机制，创造出一种优雅的配置组织方式。

### 模块名到文件路径的映射

规则很简单：**把 `.` 替换成路径分隔符 `/`，然后去 `lua/` 目录下找对应的 `.lua` 文件**。

```
require("config.options")  →  lua/config/options.lua
require("config.keymaps")  →  lua/config/keymaps.lua
require("plugins")         →  lua/plugins/init.lua  （目录的默认入口）
```

注意 `require("plugins")` 这种调用：当路径指向一个目录时，Lua 自动查找该目录下的 `init.lua`。所以 `lua/plugins/init.lua` 就是 `require("plugins")` 实际加载的文件。

### 为什么 require 是单次加载

`require()` 的另一个重要特性是：**同一个模块只会被加载一次**。第一次调用时，Lua 执行整个文件并缓存返回值。后续调用直接返回缓存，不会重复执行。

这意味着多个文件 `require("config.options")` 不会导致配置被重复设置。这样的设计让模块间的依赖关系变得清晰可预测。

### 模块的返回值

Lua 模块可以返回一个表，供调用方按需使用，很多插件在require后就会返回一个表可供使用：
比如如果有这样一个文件：
```lua
-- lua/config/constants.lua
return {
  leader = " ",
  indent_width = 2,
}
```

```lua
-- 其他文件中使用
local constants = require("config.constants")
vim.g.mapleader = constants.leader
```

这是一种"显式导出"的模式。不过 nvim 的配置模块（options.lua、keymaps.lua）走的是"纯副作用"路线，它们不需要返回值，只是在加载时执行 `vim.opt` 或 `vim.keymap.set` 完成配置。两者都是模块的合理用法。

## 启动链路图

把上面的知识串起来，整个启动流程一目了然：

```
$ nvim12
  │
  ├─ 读取 $XDG_CONFIG_HOME/nvim12/init.lua
  │    │
  │    ├─ require("vim._core.ui2").enable({})   → 启用新 UI 子系统
  │    │
  │    ├─ require("config.options")    → lua/config/options.lua
  │    │    ├─ vim.opt.tabstop = 2
  │    │    ├─ vim.opt.number = true
  │    │    ├─ vim.opt.ignorecase = true
  │    │    └─ ...
  │    │
  │    ├─ require("config.keymaps")    → lua/config/keymaps.lua
  │    │    ├─ vim.keymap.set("i", "jk", "<Esc>")
  │    │    ├─ vim.keymap.set("n", "<C-s>", "<Cmd>w<CR>")
  │    │    └─ ...
  │    │
  │    └─ require("plugins")           → lua/plugins/init.lua
  │         │
  │         └─ 自动加载 lua/plugins/ 下的所有插件配置
  │              ├─ require("plugins.colorscheme")      → colorscheme.lua
  │              ├─ require("plugins.nvim-treesitter")  → nvim-treesitter.lua
  │              ├─ require("plugins.nvim-lspconfig")   → nvim-lspconfig.lua
  │              ├─ require("plugins.mason")            → mason.lua
  │              ├─ require("plugins.conform")          → conform.lua
  │              ├─ require("plugins.fzf-lua")          → fzf-lua.lua
  │              ├─ require("plugins.oil")              → oil.lua
  │              ├─ require("plugins.mini")             → mini.lua
  │              ├─ require("plugins.render-markdown")  → render-markdown.lua
  │              └─ require("plugins.smear-cursor")     → smear-cursor.lua
  │
  ├─ vim.opt.clipboard = "unnamedplus"   → 绑定系统剪贴板
  ├─ vim.opt.termguicolors = true        → 启用真彩色
  │
  └─ 渲染用户界面，等待键盘输入
```

## 联系

- `vim.opt` 的完整选项清单和配置方法将在**第二章（编辑器选项）**中详解。
- `require("plugins")` 的内部实现（自动扫描 `lua/plugins/` 目录并加载所有 `.lua` 文件）在**第四章（插件入口）**中展开。
- 环境变量控制的数据目录 (`XDG_DATA_HOME`) 和状态目录 (`XDG_STATE_HOME`) 会分别在**第三章（包管理器）**、**第五章（LSP）**和**第六章（格式化与 Lint）**中反复涉及，因为插件的安装、LSP 服务的日志、undo 和 session 数据都存放在这些目录下。

## 参考

- `:help starting`：Neovim 启动过程说明
- `:help $NVIM_APPNAME`：NVIM_APPNAME 环境变量文档
- `:help xdg`：XDG 基础路径规范在 Neovim 中的实现
- `:help require()`：Lua require 函数的文档（实际上是 `:help lua-require`）
- [Neovim Lua Guide](https://neovim.io/doc/user/lua.html)：官方 Lua 编程指南
这些help文档可能比较长，可以善用搜索，或者直接让agent帮助你进行定位

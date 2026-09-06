# Neovim 新手配置教程 — 实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 创作一套以 nvim12 配置为范例的 Neovim 配置中文教程（10 章 + README 修改）

**Architecture:** 概念分层法 —— 每章聚焦一个知识域（入口/基础/包管理/插件体系/Treesitter/LSP/mini.nvim/实用插件），章末设「联系」小节串起衔接。所有代码范例取自 `/home/luv/.config/nvim12/` 的实际配置。

**Tech Stack:** Markdown（中文），目标目录 `docs/tutorial/`

## Global Constraints

- 语言：简体中文
- 术语首次出现括号标注英文（如"语言服务器协议（LSP）"）
- 所有命令/API 附 `:help` 引用或 GitHub 仓库链接；不确定的命令先查阅官方文档或 GitHub 仓库文档再写入
- 每章末尾设「联系」小节：表格列出关联章节号、关联内容、跳转建议
- 每章末尾设「参考」小节：列出 `:help` 条目和外部链接
- 代码示例：Lua 代码块标注语言、关键行加注释
- 不写完整的零基础 Neovim 操作教程（指向 `:Tutor`）

---

### Task 1: 创建目录结构并准备环境

**Files:**
- Create: `docs/tutorial/`（目录）

**Interfaces:**
- Produces: `docs/tutorial/` 目录，用于后续所有章节

- [ ] **Step 1: 创建 docs/tutorial/ 目录**

Run: `mkdir -p docs/tutorial`

- [ ] **Step 2: 验证目录存在**

Run: `ls -d docs/tutorial/`
Expected: 输出 `docs/tutorial/`

---

### Task 2: 第 00 章 - 前言 (`00-preface.md`)

**Files:**
- Create: `docs/tutorial/00-preface.md`
- Reference: `README.md`（了解 nvim12 功能列表）
- Reference: `init.lua`（了解入口结构）

**Interfaces:**
- Produces: 教程入口文件，为后续章节提供导航

- [ ] **Step 1: 撰写 `docs/tutorial/00-preface.md`**

内容要点：

1. **谁适合读**
   - 主要读者：会用基本 Neovim 操作但不会配置，不理解配置原理
   - 次要读者：零基础 → 先学 `:Tutor`（内置教程）或 `vimtutor` 命令 → 掌握 Normal/Insert/Visual 模式、hjkl 移动、`:w` `:q` 等基本操作 → 再回来看本文
   - 明确排除：不教 vim 基础操作

2. **前置学习**
   - 列出需要的基本概念：模式（Normal/Insert/Visual）、hjkl、`:w` 保存、`:q` 退出、`i` 进入编辑
   - 指向 `:Tutor`（在 Neovim 中运行 `:Tutor`）作为入门资源

3. **遇到问题怎么办**
   - 把报错信息丢给 AI agent（如 ChatGPT、Claude 等）分析
   - `:checkhealth` —— Neovim 内置健康检查，诊断插件、LSP、Treesitter 状态
   - `:messages` —— 查看历史消息和报错
   - 本文定位：不是字典，是地图 —— 不理解某个概念时跳读对应章节，不必从头啃到尾

4. **nvim12 配置速览**
   - 包管理器：`vim.pack`（Neovim 内置，零外部依赖）
   - UI：Neovim 0.12+ 新 UI (`vim._core.ui2`)
   - 主题：tokyonight-moon（活跃），另有 catppuccin、rose-pine、gruvbox 备选
   - Treesitter：自动语法高亮
   - LSP：pyright、lua_ls、clangd（通过 mason 安装）
   - 格式化：conform.nvim（stylua、isort、black）
   - 文件搜索：fzf-lua
   - 文件管理：oil.nvim
   - mini.nvim 生态：18 个 mini 插件
   - 其他：render-markdown、smear-cursor

5. **文件结构一览**
   ```
   ~/.config/nvim12/          ← NVIM_APPNAME=nvim12 时的配置根目录
   ├── init.lua               ← 唯一入口，Neovim 启动时自动加载
   ├── nvim-pack-lock.json    ← 插件版本锁定文件
   ├── lua/
   │   ├── config/
   │   │   ├── options.lua    ← 编辑器基本设置
   │   │   └── keymaps.lua    ← 快捷键定义
   │   └── plugins/
   │       ├── init.lua       ← 插件调度中心（自动加载所有插件文件）
   │       ├── colorscheme.lua
   │       ├── conform.lua
   │       ├── fzf-lua.lua
   │       ├── mason.lua
   │       ├── mini.lua
   │       ├── nvim-lspconfig.lua
   │       ├── nvim-treesitter.lua
   │       ├── oil.lua
   │       ├── render-markdown.lua
   │       ├── smear-cursor.lua
   │       └── which-key.lua  ← 已注释，改用 mini.clue
   └── README.md
   ```

6. **如何使用本文**
   - 建议新手按章节顺序阅读（00 → 01 → 02 → ...）
   - 有基础可按需跳读
   - 每章末尾「联系」小节告诉你这章的知识和哪些章节有关

7. **联系** → 本章是入口；想直接开始，跳到 01 章看配置怎么启动的

8. **参考** → `:help tutor`、`:help checkhealth`、`:help messages`

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/00-preface.md`，确认包含以上所有小节，无错别字，链接正确。

---

### Task 3: 第 01 章 - 配置入口 (`01-entry.md`)

**Files:**
- Create: `docs/tutorial/01-entry.md`
- Reference: `init.lua`（逐行解读的源代码）
- Reference: 设计文档 spec 中 01 章的详细规划

**Interfaces:**
- Consumes: 00 章中「文件结构一览」的目录树（读者已了解文件在哪）
- Produces: 读者理解 Neovim 启动流程和 `init.lua` 的作用

- [ ] **Step 1: 撰写 `docs/tutorial/01-entry.md`**

内容要点：

1. **Neovim 可执行文件是什么**
   - `nvim` 二进制文件：通过 `which nvim` 查看位置
   - 安装方式：包管理器（apt/brew/pacman）vs AppImage vs 源码编译
   - `nvim --version`：查看版本号、编译特性（+lua、+python3、+clipboard 等）
   - 启动时 Neovim 做的事：读取配置 → 加载插件 → 渲染 UI

2. **关键环境变量**
   - `$NVIM_APPNAME` —— 多套配置并存的核心
     - 默认 `$XDG_CONFIG_HOME/nvim/init.lua`
     - 设置 `NVIM_APPNAME=nvim12` 后 → `$XDG_CONFIG_HOME/nvim12/init.lua`
     - nvim12 就是这样和默认 nvim 配置共存的
   - `$XDG_CONFIG_HOME` —— 配置目录（默认 `~/.config`）
   - `$XDG_DATA_HOME` —— 数据目录（默认 `~/.local/share`），插件安装在这
   - `$XDG_STATE_HOME` —— 状态目录（默认 `~/.local/state`），日志、undo 等
   - 配一张路径关系表：
     | 环境变量 | 默认值 | nvim12 下的实际路径 | 存放内容 |
     |---------|--------|-------------------|---------|
     | `XDG_CONFIG_HOME` | `~/.config` | `~/.config/nvim12/` | init.lua、lua/ 配置 |
     | `XDG_DATA_HOME` | `~/.local/share` | `~/.local/share/nvim12/` | 已安装插件 |
     | `XDG_STATE_HOME` | `~/.local/state` | `~/.local/state/nvim12/` | LSP 日志、undo、session |

3. **init.lua 的职责**
   - 作为唯一入口文件，Neovim 启动时自动执行
   - nvim12 的 init.lua 做了什么（逐行解读）：
     ```lua
     require("vim._core.ui2").enable({})      -- 启用 Neovim 0.12+ 新版 UI
     require("config.keymaps")                 -- 加载快捷键
     require("config.options")                 -- 加载编辑器设置
     require("plugins")                        -- 加载所有插件
     vim.opt.clipboard = "unnamedplus"        -- 系统剪贴板
     vim.opt.termguicolors = true              -- 24-bit 真彩色
     ```
   - 设计思路：入口文件保持简短，只做「引入」，具体逻辑分散到各模块

4. **require() 机制与 Lua 模块**
   - `require("config.options")` 如何找到文件：替换 `.` 为 `/`，在 `lua/` 目录下搜索
   - `require("config.options")` → 查找 `lua/config/options.lua`
   - `require("plugins")` → 查找 `lua/plugins/init.lua`（init.lua 是目录的默认入口）
   - `require("plugins.mini")` → 查找 `lua/plugins/mini.lua`
   - 这是 Neovim + Lua 的约定，不是魔法

5. **启动链路图**（ASCII）
   ```
   $ nvim
     │
     ├─ 读取 $XDG_CONFIG_HOME/nvim12/init.lua
     │    ├─ require("config.options")  → lua/config/options.lua
     │    ├─ require("config.keymaps")  → lua/config/keymaps.lua
     │    └─ require("plugins")         → lua/plugins/init.lua
     │         ├─ require("plugins.colorscheme")    → lua/plugins/colorscheme.lua
     │         ├─ require("plugins.nvim-treesitter")→ lua/plugins/nvim-treesitter.lua
     │         ├─ require("plugins.mason")          → lua/plugins/mason.lua
     │         ├─ ... （依次加载其余插件文件）
     │         └─ require("plugins.mini")           → lua/plugins/mini.lua
     │
     └─ 渲染 UI，等待用户输入
   ```

6. **联系** → `vim.opt` 的每个配置项详解见 02 章；`require("plugins")` 内部如何调度见 04 章；环境变量中数据/状态目录里的插件和日志见 03、05、06 章

7. **参考** → `:help starting`、`:help $NVIM_APPNAME`、`:help xdg`、`:help require()`、[Neovim Lua 指南](https://neovim.io/doc/user/lua.html)

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/01-entry.md`，确认环境变量表格正确、init.lua 逐行解读准确、ASCII 图正确反映加载顺序。

---

### Task 4: 第 02 章 - 基础设置 (`02-foundation.md`)

**Files:**
- Create: `docs/tutorial/02-foundation.md`
- Reference: `lua/config/options.lua`（逐项解读的源代码）
- Reference: `lua/config/keymaps.lua`（键位映射的源代码）

**Interfaces:**
- Consumes: 01 章中 `require("config.options")` 和 `require("config.keymaps")` 的概念（读者知道这两个文件会被加载）
- Produces: 读者理解 options.keymaps 的每项配置及其原理

- [ ] **Step 1: 撰写 `docs/tutorial/02-foundation.md`**

内容要点：

1. **vim.opt 体系**
   - `vim.opt`：类似 `:set`，支持 Lua 表语法（`vim.opt.number = true`）
   - `vim.o`：字符串类型（`vim.o.background = "dark"`）
   - `vim.go`：全局选项（`vim.go.mapleader`）
   - 区别与何时用哪个

2. **options.lua 逐项解读**
   按代码中的分组逐项解释：
   - **Tab 设置**：`tabstop=2`（每个 Tab 显示 2 格）、`softtabstop=2`（编辑时 Tab 算 2 格）、`shiftwidth=0`（跟随 tabstop）、`expandtab=true`（Tab 转为空格，Python 开发需要）
   - **UI**：`number=true`（行号）、`relativenumber=true`（相对行号，方便跳转）、`cursorline=true`（高亮当前行）、`colorcolumn="80"`（80 列标线）、`splitbelow/splitright`（分屏方向）、`cmdheight=2`（命令行高度）、`showmode=false`（不显示 --INSERT-- 因为状态栏已有）、`scrolloff=8`（光标距边缘至少 8 行）
   - **搜索**：`incsearch`（增量搜索）、`hlsearch=false`（不高亮匹配）、`ignorecase+smartcase`（默认忽略大小写，有大写时精确匹配）
   - **其他**：`autoread`（外部修改自动重载）、`background="dark"`（暗色背景）

3. **键位映射原理**
   - `vim.keymap.set(mode, lhs, rhs, opts)`：
     - `mode`：`"n"`（Normal）、`"i"`（Insert）、`"v"`（Visual）、`"c"`（Command-line）、`"t"`（Terminal）、`"x"`（Visual 选块）、`"o"`（Operator-pending）
     - `lhs`：要按的键，`"<C-s>"` 表示 Ctrl+s，`"<Leader>ff"` 表示 Leader + f + f
     - `rhs`：要执行的命令或函数，字符串如 `"<Cmd>w<CR>"` 或 Lua 函数
     - `opts`：`{ noremap = true, silent = true, desc = "描述" }`
       - `noremap`：不递归映射
       - `silent`：不显示执行的命令
       - `desc`：描述文字（which-key/mini.clue 显示用）
       - `buffer`：只在特定 buffer 生效（LSP keymaps 用）

4. **Leader 键设计**
   - `vim.g.mapleader = " "`：把 Space 设为 Leader
   - 为什么选 Space：位置最好按、不冲突、可组合出大量快捷键
   - 分组命名约定：`<Leader>f` = file 系列、`<Leader>c` = code 系列、`<Leader>t` = terminal 系列
   - 避免冲突：自定义映射全走 `<Leader>` 前缀，不动 Neovim 默认快捷键

5. **keymaps.lua 分段解读**
   按代码分组逐段解释：
   - **通用快捷键**：`jk` 退出（Insert/Command 模式）、`<C-z>`/`<C-r>` 撤销/重做、`<C-s>` 保存、`<Leader>bb` 跳回上一个 buffer、`<Leader>rr` 重启 Neovim
   - **终端快捷键**：`<C-_>` 底部终端（带 buffer 查找逻辑的完整函数解读）、`<Leader>tt` 全屏终端、`<Leader>tn` 新标签终端
   - **终端模式双 Esc 退出**：用 `vim.uv.new_timer()` 实现 300ms 内双击 Esc 退出终端模式
   - 注：LSP 快捷键在 nvim-lspconfig.lua 中通过 `LspAttach` autocmd 动态注册（细节见 06 章）

6. **联系** → options/keymaps 是所有其他章节的基石；LSP keymaps 细节见 06 章；`<Leader>` 触发的 mini.clue 提示见 07 章

7. **参考** → `:help vim.keymap.set`、`:help mapleader`、`:help vim.opt`、`:help options`

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/02-foundation.md`，确认 options.lua 每项解读正确、keymaps.lua 分段解释完整、Leader 键约定准确。

---

### Task 5: 第 03 章 - 包管理器 (`03-package-manager.md`)

**Files:**
- Create: `docs/tutorial/03-package-manager.md`
- Reference: `lua/plugins/colorscheme.lua` 第 1-6 行（vim.pack.add 用法示例）
- Reference: `nvim-pack-lock.json`（了解格式）

**Interfaces:**
- Produces: 读者理解 Neovim 包管理的历史演化和 vim.pack 的工作原理，能手动管理插件

- [ ] **Step 1: 撰写 `docs/tutorial/03-package-manager.md`**

内容要点：

1. **为什么需要包管理器**
   - 无包管理器时的痛苦：手动 git clone → 手动更新 → 版本混乱
   - 简史：vim-plug（vimscript 配置）→ packer.nvim（Lua 先驱）→ lazy.nvim（当前最流行）→ vim.pack（Neovim 0.11+ 内置）
   - 本文选择 vim.pack 的原因：零外部依赖、Neovim 内置（不需要装包管理器来管包管理器）、够简单

2. **vim.pack 原理**
   - `packpath` 的目录约定：`pack/<任意名>/start/`（启动时自动加载）、`pack/<任意名>/opt/`（手动 `:packadd` 加载）
   - `vim.pack.add()` 做了什么：
     1. `git clone <url>` 到 packpath 下
     2. 如果是 `start/` 目录，自动 `:packadd`
     3. 更新 `nvim-pack-lock.json`，锁定 commit hash
   - `:help packages` 是完整的官方文档

3. **nvim12 中的 vim.pack 实践**
   - 每个 plugin 文件开头都是 `vim.pack.add({...})`
   - 示例（来自 colorscheme.lua）：
     ```lua
     vim.pack.add({
       { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" },
       { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
     })
     ```
   - 首次启动 Neovim 时，`vim.pack.add` 自动 clone 所有仓库
   - `nvim-pack-lock.json`：锁定版本，可重现安装（`git diff nvim-pack-lock.json` 可以看到插件的更新）

4. **动手实践：手动管理插件**
   让读者亲手体验底层机制：
   ```bash
   # 1. 找到 packpath（默认 ~/.local/share/nvim12/site/pack）
   # 2. 手动创建 opt 目录
   mkdir -p ~/.local/share/nvim12/site/pack/manual/opt

   # 3. 手动 clone 一个插件
   git clone https://github.com/nvim-lua/plenary.nvim \
     ~/.local/share/nvim12/site/pack/manual/opt/plenary.nvim

   # 4. 在 Neovim 中手动加载
   # :packadd plenary.nvim

   # 5. 验证
   # :lua print(vim.inspect(require("plenary")))
   ```
   - 解释：opt/ 里的插件不会自动加载，需要手动 `:packadd`
   - 如果放在 start/ 里，启动时自动加载
   - 理解了这个，就理解了所有包管理器的底层原理

5. **与 lazy.nvim 的对比**
   - lazy.nvim 做的事：自动管理 packpath + 懒加载 + 漂亮的 UI
   - vim.pack 做的事：只管理 packpath + 版本锁定
   - nvim12 选 vim.pack 的理由：总共 12 个插件，启动速度不是问题，不需要懒加载；内置工具理解成本更低
   - 如果你的配置超过 50 个插件，lazy.nvim 更合适

6. **联系** → vim.pack 装好的插件在 04 章被 plugins/init.lua 调度加载

7. **参考** → `:help packages`、`:help packadd`、`:help vim.pack.add()`、[vim.pack 官方文档](https://neovim.io/doc/user/starting.html#packages)

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/03-package-manager.md`，确认手动实践步骤可执行、vim.pack.add 示例正确、与 lazy.nvim 对比客观。

---

### Task 6: 第 04 章 - 插件体系 (`04-plugin-system.md`)

**Files:**
- Create: `docs/tutorial/04-plugin-system.md`
- Reference: `lua/plugins/init.lua`（插件调度中心源代码）
- Reference: `lua/plugins/colorscheme.lua`（自配置型示例）
- Reference: `lua/plugins/nvim-treesitter.lua`（事件驱动型示例）
- Reference: `lua/plugins/smear-cursor.lua`（开箱即用型示例）

**Interfaces:**
- Consumes: 03 章 vim.pack 安装的插件（读者知道插件已下载）
- Produces: 读者理解插件文件如何组织、如何加载、各插件文件之间的关系

- [ ] **Step 1: 撰写 `docs/tutorial/04-plugin-system.md`**

内容要点：

1. **plugins/init.lua — 插件的调度中心**
   - 这段代码做什么（逐行解读）：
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
   - `vim.fn.stdpath("config")` → 返回 `~/.config/nvim12`
   - `vim.fn.readdir(...)` → 列出目录下的所有文件
   - 遍历所有 `.lua` 文件（跳过自己 init.lua）
   - `pcall(require, ...)` → 安全加载，单个插件崩溃不影响其他
   - 加载顺序：按文件名字典序（colorscheme → conform → fzf-lua → ... → which-key）
   - 为什么不手动 `require` 每个插件？—— 加新插件只需创建文件，不用改 init.lua

2. **单个插件的三种配置模式**
   - **自配置型**：插件提供 `setup()` 函数，需要主动调用
     - 示例（colorscheme.lua）：`vim.pack.add({...})` → `vim.cmd.colorscheme("tokyonight-moon")`
     - 示例（conform.lua）：`conform.setup({ formatters_by_ft = {...} })`
   - **事件驱动型**：通过 autocmd 在特定时机触发
     - 示例（nvim-treesitter.lua）：`vim.api.nvim_create_autocmd("FileType", ...)` 在打开文件时启动 Treesitter
   - **开箱即用型**：`vim.pack.add` 后不需要任何配置就能用
     - 示例（smear-cursor.lua）：只需 `require("smear_cursor").setup({})`
   - 混合型：大部分插件三种模式兼有——用 `vim.pack.add` 安装，用 `setup()` 配置，用 autocmd 精确控制时机

3. **懒加载策略（简要）**
   - 懒加载 = 不在启动时加载插件，等用到再加载
   - `opt/` 目录天然支持懒加载：插件放 opt/ 里，通过 event/keys/cmd 触发 `:packadd`
   - nvim12 把所有插件放 `start/` 目录：总共 12 个插件，启动速度不是瓶颈，简化配置更重要
   - 如果你的配置插件数量 > 50，再考虑懒加载

4. **nvim12 插件全景表**
   | 文件 | 插件 | 类型 | 功能 |
   |------|------|------|------|
   | colorscheme.lua | tokyonight/catppuccin/rose-pine/gruvbox | UI | 主题 |
   | conform.lua | conform.nvim | 工具 | 代码格式化 |
   | fzf-lua.lua | fzf-lua | 工具 | 模糊搜索 |
   | mason.lua | mason.nvim | LSP | LSP 服务器安装 |
   | mini.lua | mini.nvim（18个模块） | 综合 | 编辑增强/界面/工具 |
   | nvim-lspconfig.lua | nvim-lspconfig | LSP | LSP 服务器配置 |
   | nvim-treesitter.lua | nvim-treesitter | 解析 | 语法高亮 |
   | oil.lua | oil.nvim | 工具 | 文件管理 |
   | render-markdown.lua | render-markdown.nvim | UI | Markdown 预览 |
   | smear-cursor.lua | smear-cursor.nvim | UI | 光标动画 |
   | which-key.lua | which-key.nvim | UI | 已注释，改用 mini.clue |

5. **联系** → 本章所有插件在 05-08 章逐一详解；colorscheme 配置的 `vim.opt.termguicolors` 在 02 章已讲；LSP 体系（mason + lspconfig）见 06 章

6. **参考** → `:help lua-require`、`:help pcall`、`:help autocmd`、`:help stdpath`

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/04-plugin-system.md`，确认 init.lua 解读准确、三种配置模式分类正确、插件全景表无遗漏。

---

### Task 7: 第 05 章 - Treesitter 深度解析 (`05-treesitter.md`)

**Files:**
- Create: `docs/tutorial/05-treesitter.md`
- Reference: `lua/plugins/nvim-treesitter.lua`
- Reference: [nvim-treesitter GitHub](https://github.com/nvim-treesitter/nvim-treesitter)（验证命令可用性）
- Reference: [tree-sitter 官网](https://tree-sitter.github.io/)

**Interfaces:**
- Consumes: 04 章插件体系（读者知道 nvim-treesitter 是一个事件驱动型插件）
- Produces: 读者深入理解 Treesitter 原理、配置、调试

- [ ] **Step 1: 查阅 nvim-treesitter 官方文档，验证以下命令在最新版中是否可用**

打开 https://github.com/nvim-treesitter/nvim-treesitter 的 README，搜索以下命令：
- `:TSHighlightCapturesUnderCursor`（用户说当前版本可能没有此命令）
- `:InspectTree`
- `:TSInstall`
- `:checkhealth nvim-treesitter`
- 记录实际可用的命令列表，不要写任何不存在的命令

- [ ] **Step 2: 撰写 `docs/tutorial/05-treesitter.md`**

内容要点：

1. **Tree-sitter 是什么**
   - 增量解析库（incremental parsing library），不是 Neovim 专属
   - 核心概念：把源代码解析成**抽象语法树（AST）**
   - AST 示例：`x = 1 + 2` 的树形结构
   - Neovim 通过 nvim-treesitter 插件集成 Tree-sitter

2. **为何优于传统 regex 高亮**
   - regex 高亮：基于文本模式匹配，`function` 关键字变色 → 不关心上下文
   - Treesitter 高亮：基于语法结构，知道这是「函数定义」还是「函数调用」
   - 实例对比：嵌套函数、多行字符串、模板字符串 —— regex 容易出错，Treesitter 始终准确
   - 额外能力：语法缩进、代码折叠、增量选择、文本对象

3. **组件拆解**
   | 组件 | 是什么 | 谁提供 |
   |------|--------|--------|
   | tree-sitter CLI | 解析器编译器，把 grammar.js 编译成 .so | [tree-sitter](https://github.com/tree-sitter/tree-sitter) |
   | 语言 parser | 每种语言的解析器（如 tree-sitter-python.so） | 社区维护 |
   | nvim-treesitter | Neovim 集成层，管理 parser 安装和模块配置 | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) |

4. **nvim12 的 Treesitter 配置**
   逐行解读：
   ```lua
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
   - `FileType` autocmd：每次打开文件或切换文件类型时触发
   - `vim.treesitter.language.get_lang()`：根据 filetype 获取对应语言名
   - `vim.treesitter.language.add(lang)`：如果该语言的 parser 已安装，返回 true
   - `vim.treesitter.start()`：为该 buffer 启动 Treesitter 解析
   - 设计意图：自动为每个文件类型启动 Treesitter，不需要手动列出语言

5. **如何安装语言 parser**
   - 自动：首次打开某种语言的文件时，nvim-treesitter 可能自动下载 parser
   - 手动：`:TSInstall python lua c`
   - 查看已安装：`:TSInstallInfo`
   - nvim12 使用 `vim.treesitter.language.add()` 而非 `ensure_installed` 列表，更轻量

6. **调试与排查**
   - 第一诊断命令：`:checkhealth nvim-treesitter`
     - 检查 parser 是否安装
     - 检查 Neovim 版本是否支持
     - 检查高亮模块是否正常
   - 查看当前光标位置的语法节点：`:InspectTree`（打开 AST 窗口）
   - 查看光标位置的高亮捕获组（如果命令可用）：`:TSHighlightCapturesUnderCursor`
   - 高亮不生效的常见原因：
     - 文件类型没识别（`:set filetype?` 检查）
     - parser 版本不匹配（`:TSUpdate` 更新）
     - 颜色主题不完整（尝试切换 colorscheme 测试）
   - 日志位置：`~/.local/state/nvim12/` 下的 treesitter 相关日志
   - Lua 调试技巧：`:lua print(vim.inspect(vim.treesitter.get_parser()))` 检查 parser 状态

7. **联系** → Treesitter 解析结果是 LSP（06）的基础输入；mini.hipatterns（07）依赖 Treesitter 的 highlight 组

8. **参考** → [tree-sitter 官网](https://tree-sitter.github.io/)、[nvim-treesitter README](https://github.com/nvim-treesitter/nvim-treesitter)、`:help treesitter`、`:help lua-treesitter`

- [ ] **Step 3: 验证文件内容**

Read: `docs/tutorial/05-treesitter.md`，确认所有命令在官方文档中有记录、AST 概念解释清晰、调试步骤可操作。

---

### Task 8: 第 06 章 - LSP 体系全解 (`06-lsp.md`)

**Files:**
- Create: `docs/tutorial/06-lsp.md`
- Reference: `lua/plugins/mason.lua`
- Reference: `lua/plugins/nvim-lspconfig.lua`
- Reference: `lua/plugins/mini.lua`（completion 相关部分，行 11, 58-62）
- Reference: [LSP 规范](https://microsoft.github.io/language-server-protocol/)
- Reference: [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
- Reference: [mason.nvim](https://github.com/williamboman/mason.nvim)

**Interfaces:**
- Consumes: 04 章插件体系（mason、nvim-lspconfig、mini.completion 的关系）
- Consumes: 02 章 LSP keymaps 在 nvim-lspconfig.lua 中通过 LspAttach 动态注册
- Produces: 读者完整理解 LSP 架构、配置、调试

- [ ] **Step 1: 撰写 `docs/tutorial/06-lsp.md`**

内容要点：

1. **LSP 协议是什么**
   - 全称 Language Server Protocol（语言服务器协议）
   - 客户端-服务器模型：编辑器 = 客户端，语言服务器 = 独立进程
   - 通信方式：JSON-RPC（编辑器发请求，服务器返回响应）
   - 为什么需要协议：不用每种语言、每种编辑器都写一套分析代码 —— 一次编写，到处使用
   - 三种消息：请求（editor → server）、响应（server → editor）、通知（双向，不需要回复）

2. **Neovim LSP 架构的三层结构**
   ```
   ┌─────────────────────────────────┐
   │  mason.nvim     安装和管理 LSP 服务器 │  ← 第3方
   ├─────────────────────────────────┤
   │  nvim-lspconfig  服务器启动配置      │  ← 第3方
   ├─────────────────────────────────┤
   │  vim.lsp         Neovim 内置客户端   │  ← Neovim 内置
   └─────────────────────────────────┘
   ```
   - `vim.lsp`：Neovim 内置的 LSP 客户端，提供 `vim.lsp.buf.definition` 等 API
   - nvim-lspconfig：社区维护的各语言服务器启动配置，省去自己写 `vim.lsp.start()` 的麻烦
   - mason.nvim：统一安装界面，自动下载各语言服务器可执行文件（pyright、lua_ls、clangd 等）

3. **Mason：服务器安装器**
   - 逐行解读 mason.lua：
     ```lua
     vim.pack.add({
       { src = "https://github.com/mason-org/mason.nvim", name = "mason" },
     })
     require('mason').setup()
     ```
   - `:Mason` 打开管理界面，列出所有可安装的服务器
   - 安装语言服务器：在 Mason 界面中按 `i` 安装
   - LSP 服务器安装到哪里：`~/.local/share/nvim12/mason/`
   - mason 不负责配置服务器（那是 nvim-lspconfig 的活），只负责「下载安装」

4. **nvim-lspconfig：服务器配置**
   - 逐行解读 nvim-lspconfig.lua：
     ```lua
     vim.pack.add({
       { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
     })

     vim.lsp.enable("pyright")        -- Python
     vim.lsp.enable("lua_ls")         -- Lua
     vim.lsp.enable("clangd")         -- C/C++
     ```
   - `vim.lsp.enable()` 是 Neovim 0.11+ 的新 API，替代了旧版 `lspconfig.xxx.setup({})`
   - 等价于：启动对应语言的 LSP 服务器 + 注册默认配置
   - nvim12 配置了三门语言：Python（pyright）、Lua（lua_ls）、C/C++（clangd）

5. **LSP 快捷键：LspAttach autocmd**
   - LSP 快捷键不在 keymaps.lua 中，而是在 nvim-lspconfig.lua 中通过 autocmd 动态注册
   - 为什么：LSP 快捷键只在 LSP 成功附加到 buffer 后才有效，避免无 LSP 时按键无用
   - 逐行解读 LspAttach 回调：
     ```lua
     vim.api.nvim_create_autocmd("LspAttach", {
       callback = function(ev)
         local map = function(keys, func, desc)
           vim.keymap.set("n", keys, func, { buffer = ev.buf, desc = desc })
         end
         map("gd", vim.lsp.buf.definition, "Goto definition")
         map("K",  vim.lsp.buf.hover, "Hover documentation")
         map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
         -- ... 等
       end,
     })
     ```
   - 每个快捷键对应的 LSP 方法：
     | 快捷键 | LSP 方法 | 作用 |
     |--------|----------|------|
     | `gd` | `textDocument/definition` | 跳转到定义 |
     | `gD` | `textDocument/declaration` | 跳转到声明 |
     | `gi` | `textDocument/implementation` | 跳转到实现 |
     | `gr` | `textDocument/references` | 查找引用 |
     | `K` | `textDocument/hover` | 悬浮文档 |
     | `<Leader>rn` | `textDocument/rename` | 重命名 |
     | `<Leader>ca` | `textDocument/codeAction` | 代码动作 |
     | `[d`/`]d` | `textDocument/publishDiagnostics` | 上/下一个诊断 |
     | `<C-k>` | `textDocument/signatureHelp` | 函数签名提示 |

6. **Completion 衔接：LSP → mini.completion**
   - LSP 提供补全数据（通过 `textDocument/completion`）
   - Neovim 内置的 `omnifunc` 机制接收 LSP 数据
   - mini.completion 读取 omnifunc 数据并显示补全菜单
   - 链路：打字 → LSP 返回补全项 → omnifunc → mini.completion 渲染浮动菜单
   - 不需要额外安装 nvim-cmp 等重型补全插件

7. **诊断三板斧**
   - `:LspInfo` — 显示当前 buffer 的 LSP 连接状态（哪个服务器、是否 attached、root_dir 在哪）
   - `:Mason` — 查看已安装的 LSP 服务器列表
   - `:checkhealth lsp` — Neovim 内置 LSP 健康检查

8. **日志与调试**
   - 开启详细日志：
     ```lua
     vim.lsp.set_log_level("debug")
     ```
   - 日志文件位置：`~/.local/state/nvim12/lsp.log`
   - 如何读懂 LSP 通信日志：
     - `[START]` → 发送请求
     - `[RECV]` → 收到响应
     - 关键词：`initialize`（握手）、`textDocument/didOpen`（打开文件）、请求/响应配对
   - 把日志内容丢给 AI 分析

9. **常见坑与解决方案**
   - **LSP 服务器装了但不启动**
     - 检查 `:LspInfo` 看看是不是 `root_dir` 找不到
     - root_dir 是 LSP 判定「项目根目录」的依据（寻找 `.git`、`package.json`、`pyproject.toml` 等标记文件）
     - 解决方法：在项目根目录创建对应的标记文件
   - **多个 LSP 服务器冲突**
     - 例：lua_ls（LSP）+ stylua（formatter）都提供 formatting → conform 的 `lsp_format = "fallback"` 解决
   - **补全不出现**
     - 检查 `:LspInfo` 是否 attached
     - 检查 mini.completion 是否安装（`:checkhealth mini.completion`）

10. **联系** → LSP 快捷键依赖 02 章 keymaps 的基础知识；mini.completion 细节见 07 章；conform 格式化与 LSP 的协作见 08 章

11. **参考** → [LSP 规范](https://microsoft.github.io/language-server-protocol/)、[nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)、[mason.nvim](https://github.com/williamboman/mason.nvim)、`:help lsp`、`:help vim.lsp.set_log_level`

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/06-lsp.md`，确认三层架构图正确、LspAttach 代码解读准确、快捷键表完整、诊断命令有效。

---

### Task 9: 第 07 章 - mini.nvim 生态巡礼 (`07-mini.md`)

**Files:**
- Create: `docs/tutorial/07-mini.md`
- Reference: `lua/plugins/mini.lua`（126 行的完整 mini 配置）
- Reference: [mini.nvim GitHub](https://github.com/echasnovski/mini.nvim)

**Interfaces:**
- Consumes: 04 章（mini 插件如何被加载）；06 章（mini.completion 与 LSP 的衔接）
- Produces: 读者了解 nvim12 使用的所有 mini 插件功能及配置

- [ ] **Step 1: 查阅 mini.nvim 官方文档，验证每个模块的核心 API**

打开 https://github.com/echasnovski/mini.nvim，浏览每个模块的 README，记录每个模块的核心功能和常用配置选项。

- [ ] **Step 2: 撰写 `docs/tutorial/07-mini.md`**

内容要点：

1. **mini.nvim 是什么**
   - 作者 Evgeni Chasnovski 开发的 Neovim 插件合集
   - 设计哲学：「独立模块、单文件、零外部依赖、统一 API」
   - 所有模块在同一个仓库，但每个模块独立运作，可单独安装或全部安装
   - 每个模块用 `require("mini.xxx").setup({})` 激活
   - 官网：https://github.com/echasnovski/mini.nvim

2. **设计哲学详解**
   - 单文件 —— 每个模块一个 .lua 文件，源码清晰，方便阅读和学习
   - 零外部依赖 —— 不依赖任何其他插件
   - API 统一 —— 所有模块都用 `require("mini.xxx").setup()` 形式配置
   - 这个哲学为什么好：学习成本低、不容易冲突、出了问题容易排查
   - nvim12 选择 mini.nvim 覆盖多种需求：省去安装十几个独立插件的麻烦

3. **编辑增强组**
   | 模块 | 功能 | nvim12 配置 |
   |------|------|------------|
   | mini.pairs | 自动配对括号、引号、反引号 | `require("mini.pairs").setup()` |
   | mini.surround | 添加/修改/删除环绕字符（`sa`、`sd`、`sr` 操作） | `require("mini.surround").setup()` |
   | mini.ai | 增强文本对象（`va`、`vi` 等，支持函数、参数、注释等） | `require("mini.ai").setup()` |
   | mini.jump2d | 两键跳转到屏幕任意可见位置 | `require("mini.jump2d").setup()` |
   | mini.snippets | 代码片段引擎（类似 LSP snippets） | `require("mini.snippets").setup()` |

4. **补全组**
   | 模块 | 功能 | nvim12 配置 |
   |------|------|------------|
   | mini.completion | LSP 驱动的异步自动补全 | `require("mini.completion").setup()` |

5. **界面组**
   | 模块 | 功能 | nvim12 配置亮点 |
   |------|------|----------------|
   | mini.icons | 统一图标提供者（文件图标等） | `require("mini.icons").setup()` |
   | mini.statusline | 自定义状态栏 | `require("mini.statusline").setup()` |
   | mini.starter | 启动页（带 ASCII art logo） | 自定义 logo + 居中布局 |
   | mini.cursorword | 高亮当前光标下的词的所有出现 | `require("mini.cursorword").setup()` |
   | mini.indentscope | 缩进指示线 | `symbol = "┃"` 自定义竖线符号 |
   | mini.hipatterns | 用颜色标注特定模式（FIXME/TODO/十六进制颜色） | 4 个高亮规则 + hex_color |
   | mini.clue | 按键提示（类似 which-key） | 按模式分组触发 `<Leader>` `[` `]` `g` 等 |
   | mini.cmdline | 命令行增强（实时搜索历史等） | `require("mini.cmdline").setup()` |

6. **工具组**
   | 模块 | 功能 | nvim12 配置 |
   |------|------|------------|
   | mini.sessions | 会话保存与恢复 | `require("mini.sessions").setup()` |
   | mini.diff | 差异对比增强（叠加颜色标记变更行） | `require("mini.diff").setup()` |
   | mini.pick | 内置文件/缓冲区选择器 | `require("mini.pick").setup()` |
   | mini.keymap | 键位映射管理器和多步映射 | Tab/S-Tab 映射到补全/片段导航 |

7. **nvim12 中的 mini.keymap 解读**
   这段配置展示了 mini.keymap 的核心用法——把一次按键映射到多个动作：
   ```lua
   local map_multistep = require("mini.keymap").map_multistep
   map_multistep("i", "<Tab>", { "pmenu_next" })          -- Tab = 补全下一项
   map_multistep("i", "<S-Tab>", { "pmenu_prev" })        -- Shift+Tab = 补全上一项
   map_multistep("i", "<CR>", { "pmenu_accept", "minipairs_cr" })  -- Enter = 接受补全 + 换行
   map_multistep("i", "<BS>", { "minipairs_bs" })         -- Backspace = 智能删除配对
   ```
   `map_multistep` 让一个按键依次尝试多个动作：先看补全菜单是否打开 → 是则用第一个动作 → 否则看下一个

8. **nvim12 中的 mini.clue 解读**
   - mini.clue 替代 which-key 提供按键提示
   - 按 `<Leader>` 并等待 200ms 后弹出浮窗，显示可用快捷键
   - 分组触发：`<Leader>`（自定义快捷键）、`[`/`]`（方括号系列）、`g`（goto 系列）、`z`（折叠系列）等
   - 与 which-key 对比：更轻量，API 更简洁，同样是 mini 生态一员

9. **nvim12 中的 mini.hipatterns 解读**
   - 四个关键词高亮：FIXME（红）、HACK（橙）、TODO（黄）、NOTE（蓝）
   - 十六进制颜色可视化：`#ff0000` 的文本会被染成红色
   - 配置中使用 Lua 正则模式匹配：`%f[%w]()FIXME()%f[%W]`

10. **nvim12 中的 mini.starter 解读**
    - 自定义 ASCII art logo（LUV 字样）
    - `content_hooks` 可以控制布局（居中、加项目符号等），代码中已注释

11. **联系** → mini.completion 与 LSP（06）的衔接；mini.pick 与 fzf-lua（08）的取舍：nvim12 同时保留两者，fzf-lua 用于大范围搜索，mini.pick 用于快速场景；mini.clue 替代 which-key（08 不介绍 which-key）

12. **参考** → [mini.nvim GitHub](https://github.com/echasnovski/mini.nvim)、每个模块的独立 `:help mini-xxx` 文档

- [ ] **Step 3: 验证文件内容**

Read: `docs/tutorial/07-mini.md`，确认所有 18 个模块都有介绍、表格信息准确、map_multistep 和 clue 解读正确。

---

### Task 10: 第 08 章 - 实用插件精选 (`08-plugins.md`)

**Files:**
- Create: `docs/tutorial/08-plugins.md`
- Reference: `lua/plugins/fzf-lua.lua`
- Reference: `lua/plugins/oil.lua`
- Reference: `lua/plugins/conform.lua`
- Reference: `lua/plugins/render-markdown.lua`
- Reference: `lua/plugins/smear-cursor.lua`

**Interfaces:**
- Consumes: 04 章（这些插件如何被加载）；06 章（conform 与 LSP 的协作）
- Produces: 读者了解 nvim12 中非 mini 系列的重要插件

- [ ] **Step 1: 撰写 `docs/tutorial/08-plugins.md`**

**不包含 which-key（已注释，被 mini.clue 替代）**

1. **fzf-lua：模糊搜索王者**
   - 解决什么问题：在项目中快速找文件、搜索内容、切换 buffer
   - 底层原理：调用 fzf 命令行工具（Go 写的模糊搜索器），速度极快
   - nvim12 配置解读：
     ```lua
     vim.pack.add({
       {src = "https://github.com/ibhagwan/fzf-lua", name = "fzf-lua"},
     })
     require("fzf-lua").setup({ "fzf-native" })
     vim.keymap.set("n", "<leader>fg", "<Cmd>FzfLua live_grep<CR>")
     vim.keymap.set("n", "<leader>ff", "<Cmd>FzfLua files<CR>")
     vim.keymap.set("n", "<leader>fb", "<Cmd>FzfLua buffers<CR>")
     ```
   - `<Leader>ff` 找文件、`<Leader>fg` 搜索内容（live grep）、`<Leader>fb` 切换 buffer
   - `"fzf-native"`：使用 C 编写的原生 fzf 扩展，比纯 Lua 版快数倍
   - 官方链接：https://github.com/ibhagwan/fzf-lua

2. **oil.nvim：像编辑文本一样管理文件**
   - 解决什么问题：传统文件树（nerdtree/neo-tree）需要学习新的快捷键，oil 用 buffer 编辑文件列表
   - 核心概念：目录在 oil 中就是一个普通 buffer，`:w` 保存即执行操作
   - nvim12 配置：
     ```lua
     vim.pack.add({
       { src = "https://github.com/stevearc/oil.nvim", name = "oil" },
     })
     require("oil").setup()
     vim.keymap.set("n", "<Leader>e", "<Cmd>Oil<CR>")
     ```
   - `<Leader>e` 打开当前目录的 oil buffer
   - 使用技巧：在文件名上按 `r` 重命名、`dd` 删除、用 vim 原生的 `yy`/`p` 复制粘贴文件
   - 官方链接：https://github.com/stevearc/oil.nvim

3. **conform.nvim：代码格式化引擎**
   - 解决什么问题：保存文件时自动格式化代码
   - 和 LSP formatting 的关系：LSP 也能格式化，但 conform 更灵活——支持多个格式化器、按文件类型设置
   - nvim12 配置解读：
     ```lua
     conform.setup({
       formatters_by_ft = {
         lua = { "stylua" },
         python = { "isort", "black" },  -- 先排序 import，再格式化
       },
       format_on_save = {
         timeout_ms = 500,
         lsp_format = "fallback",  -- conform 失败时回退到 LSP formatting
       },
     })
     vim.keymap.set({ "n", "x" }, "<leader>cf", function()
       conform.format({ lsp_format = "fallback" })
     end)
     ```
   - `format_on_save`：保存时自动格式化
   - `lsp_format = "fallback"`：如果 conform 没有配置该文件类型的格式化器，自动用 LSP 的
   - `<Leader>cf`：手动格式化（Normal 和 Visual 模式）
   - 格式化器需要单独安装：`pip install isort black`、`cargo install stylua`
   - 官方链接：https://github.com/stevearc/conform.nvim

4. **render-markdown.nvim：所见即所得的 Markdown 预览**
   - 解决什么问题：在 Neovim 中编辑 Markdown 时实时预览渲染效果
   - 特性：粗体/斜体/代码块/表格/列表在编辑器中直接渲染为富文本样式
   - nvim12 配置（极简）：
     ```lua
     vim.pack.add({
       "https://github.com/MeanderingProgrammer/render-markdown.nvim",
     })
     require("render-markdown").setup({})
     ```
   - 打开任何 `.md` 文件自动启用
   - 官方链接：https://github.com/MeanderingProgrammer/render-markdown.nvim

5. **smear-cursor.nvim：丝滑光标动画**
   - 解决什么问题：纯视觉增强，光标移动时拖出渐隐尾迹
   - 每个颜色的光标位置都会在屏幕上短暂残留然后淡出
   - nvim12 配置：
     ```lua
     vim.pack.add({
       "https://github.com/sphamba/smear-cursor.nvim",
     })
     require("smear_cursor").setup({})
     ```
   - 可调参数（代码中已注释）：stiffness（刚度）、damping（阻尼）、trailing（拖尾强度）
   - 官方链接：https://github.com/sphamba/smear-cursor.nvim

6. **联系** → conform 依赖 Mason（06）安装的格式化工具；fzf-lua 与 mini.pick（07）互补——fzf-lua 用于大范围搜索，mini.pick 用于快速选择

7. **参考** → [fzf-lua](https://github.com/ibhagwan/fzf-lua)、[oil.nvim](https://github.com/stevearc/oil.nvim)、[conform.nvim](https://github.com/stevearc/conform.nvim)、[render-markdown](https://github.com/MeanderingProgrammer/render-markdown.nvim)、[smear-cursor](https://github.com/sphamba/smear-cursor.nvim)

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/08-plugins.md`，确认不包含 which-key、每个插件的解读与源代码一致。

---

### Task 11: 第 09 章 - 融会贯通 (`09-integration.md`)

**Files:**
- Create: `docs/tutorial/09-integration.md`
- Reference: 前 8 章所有内容

**Interfaces:**
- Consumes: 00-08 章所有内容
- Produces: 读者获得全局视角，学会自己扩展配置

- [ ] **Step 1: 撰写 `docs/tutorial/09-integration.md`**

内容要点：

1. **完整依赖关系图**（ASCII 流程图）

```
┌─────────────────────────────────────────────────────────────────┐
│                         $ nvim                                   │
│                           │                                      │
│                    init.lua (入口)                               │
│                    ╱         ╲                                   │
│           config/           plugins/                             │
│           ╱    ╲                 ╲                               │
│    keymaps.lua  options.lua    init.lua (调度中心)               │
│    (快捷键定义)  (编辑器设置)     │                                │
│                                 ├─ colorscheme.lua  → 主题       │
│                                 ├─ nvim-treesitter  → 语法高亮   │
│                                 ├─ mason.lua        → LSP 安装   │
│                                 ├─ nvim-lspconfig   → LSP 配置   │
│                                 ├─ mini.lua (18个模块)           │
│                                 │    ├─ completion  ←→ LSP 补全  │
│                                 │    ├─ clue        → 按键提示   │
│                                 │    ├─ hipatterns  ← treesitter │
│                                 │    └─ ...                      │
│                                 ├─ fzf-lua.lua     → 文件搜索    │
│                                 ├─ conform.lua     → 代码格式化   │
│                                 ├─ oil.lua          → 文件管理   │
│                                 ├─ render-markdown  → MD 预览   │
│                                 └─ smear-cursor    → 光标动画    │
└─────────────────────────────────────────────────────────────────┘
```

2. **运行时数据流：以编辑 Python 文件为例**

   ```
   打开 main.py
     │
     ├─ [FileType 事件] → nvim-treesitter
     │    └─ 检测到 python → 启动 Python parser → 语法高亮
     │
     ├─ [LspAttach 事件] → nvim-lspconfig
     │    └─ 启动 pyright → 连接成功 → 注册 LSP keymaps
     │
     ├─ 输入代码 def hello():
     │    ├─ Treesitter 实时解析 → 正确高亮 def 关键字
     │    └─ mini.pairs 自动配对 () 括号
     │
     ├─ 输入 hello.
     │    ├─ LSP 返回补全列表 → omnifunc → mini.completion 显示菜单
     │    └─ <Tab> → mini.keymap.map_multistep → 选择补全项
     │
     ├─ :w 保存
     │    ├─ conform.format_on_save → isort（排序 import） → black（格式化）
     │    └─ 文件写入磁盘
     │
     ├─ 光标移动到 hello → gd
     │    └─ LSP textDocument/definition → 跳转到定义处
     │
     └─ 出现错误 → [d / ]d
          └─ LSP diagnostic → 跳转到有问题的行 → gl 查看诊断详情
   ```

3. **配置间协作实例**
   - LSP 全链路：Mason 安装 → lspconfig 配置 → LspAttach 注册快捷键 → completion 提供补全
   - 格式化全链路：conform 注册格式化器 → format_on_save 监听 BufWritePre → 调用 isort + black → lsp_format fallback 兜底
   - 搜索全链路：fzf-lua 主搜索 + mini.pick 辅助 + mini.clue 提示按键

4. **如何扩展这套配置**
   - 加新插件的完整流程（以添加 `nvim-autopairs` 为例）：
     1. 创建 `lua/plugins/autopairs.lua`：
        ```lua
        vim.pack.add({
          { src = "https://github.com/windwp/nvim-autopairs", name = "nvim-autopairs" },
        })
        require("nvim-autopairs").setup({})
        ```
     2. 重启 Neovim → `vim.pack.add` 自动 clone 插件
     3. 在 keymaps.lua 添加对应的快捷键映射
     4. `:checkhealth` 验证插件是否正常加载
   - 改现有配置的入手方式：
     - 想改快捷键 → 看 keymaps.lua 和 nvim-lspconfig.lua
     - 想改主题 → 修改 colorscheme.lua 中的 `vim.cmd.colorscheme()`
     - 想装新的 LSP 服务器 → mason 中安装 + nvim-lspconfig.lua 中加一行 `vim.lsp.enable("xxx")`
     - 改完 → 重启 nvim → `:messages` 看是否有报错

5. **常见配置陷阱**
   - 改完配置不生效：检查是否拼错文件名、是否忘了重启 Neovim
   - 插件没装成功：`:checkhealth` 排查、检查网络、检查 git 是否可用
   - 多个插件快捷键冲突：`vim.keymap.set` 后面的覆盖前面的 → 调整文件加载顺序
   - LSP 不工作：先 `:LspInfo` → 再 `:checkhealth lsp` → 最后看 `lsp.log`

6. **继续学习资源**
   - Neovim 官方文档：`:help` 是最权威的参考
   - `:help lua-guide`：Lua 配置指南
   - `:help news`：每个版本的新特性
   - [Neovim 官方 Wiki](https://github.com/neovim/neovim/wiki)
   - [This Week in Neovim](https://this-week-in-neovim.org/)：每周 Neovim 生态新闻
   - 本教程源码：https://github.com/luv/nvim12（如果在 GitHub 上）

7. **联系** → 这是最后一章，汇总了 00-08 的所有知识点

8. **参考** → `:help lua-guide`、`:help news`、[Neovim Wiki](https://github.com/neovim/neovim/wiki)

- [ ] **Step 2: 验证文件内容**

Read: `docs/tutorial/09-integration.md`，确认 ASCII 图正确、数据流示例准确、扩展指南可操作。

---

### Task 12: 修改 README.md，添加教程链接

**Files:**
- Modify: `README.md`

**Interfaces:**
- Consumes: Task 2 创建了 `docs/tutorial/00-preface.md`
- Produces: README 中有教程入口

- [ ] **Step 1: 在 README.md 中添加教程入口**

在 README.md 中添加一个新节。在 `## Features` 之前插入：

```markdown
## 教程

想理解这套配置的原理？[Neovim 配置新手教程](docs/tutorial/00-preface.md) 以本配置为范例，从零讲解 Neovim 配置体系。
```

具体操作：在 README.md 第 22 行（`## Features` 之前）插入教程节。

- [ ] **Step 2: 验证**

Read: `README.md`，确认教程链接指向正确路径 `docs/tutorial/00-preface.md`。

- [ ] **Step 3: 验证所有教程文件**

Run: `ls -la docs/tutorial/`
Expected: 输出 10 个 .md 文件（00 到 09）。

Run: `wc -l docs/tutorial/*.md`
检查每个文件的行数，确认不是空文件。

---

### Plan Verification Checklist

- [ ] 10 个章节文件全部创建（`docs/tutorial/00-preface.md` ~ `09-integration.md`）
- [ ] README.md 添加教程链接
- [ ] 所有命令附 `:help` 引用或 GitHub 链接
- [ ] 所有章节有「联系」和「参考」小节
- [ ] 第 05 章 Treesitter 命令经过官方文档验证
- [ ] 第 07 章 mini.nvim 覆盖 nvim12 使用的所有 18 个模块
- [ ] 第 08 章不包含 which-key
- [ ] 无错别字，术语首次出现标注英文

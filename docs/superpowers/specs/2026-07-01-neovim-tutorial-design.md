# Neovim 新手配置教程 — 设计文档

> 状态：已批准 | 日期：2026-07-01

## 目标

以 nvim12 配置为教学范例，帮助「会用 Neovim 基本操作但不理解配置原理」的读者系统掌握 Neovim 配置体系，最终能够理解、修改、自行搭建 Neovim 配置。

## 读者

- **主要**：会基本 Neovim 操作，不会自己配置，不理解配置的原理、结构、依赖
- **次要**：零基础读者通过前言指向 `:Tutor` 等外部资源入门后衔接
- **非目标**：不需要完整的零基础 Neovim 操作教程

## 核心约束

- **语言**：中文
- **形式**：多文件分章节，每章一个 Markdown 文件，放在 `docs/tutorial/` 下
- **引用**：所有命令/API 附 Neovim 官方 `:help` 文档链接或 GitHub 仓库链接；不确定的命令先验证（查阅官方文档或github仓库中的文档）再写入
- **关联**：每章末尾设「联系」小节，指明与其他章节的衔接点
- **教具**：以 nvim12 的 `init.lua` + `lua/config/` + `lua/plugins/` 为代码范例
- **README**：现有 README.md 中添加教程目录的链接

---

## 文件结构

```
docs/tutorial/
├── 00-preface.md           # 前言
├── 01-entry.md             # 配置入口
├── 02-foundation.md        # 基础设置
├── 03-package-manager.md   # 包管理器
├── 04-plugin-system.md     # 插件体系
├── 05-treesitter.md        # Treesitter 深度解析
├── 06-lsp.md               # LSP 体系全解
├── 07-mini.md              # mini.nvim 生态巡礼
├── 08-plugins.md           # 实用插件精选
└── 09-integration.md       # 融会贯通
```

---

## 章节详细设计

### 00 - 前言 (`00-preface.md`)

**定位**：告诉读者「这篇文章对你有什么用」以及「你需要什么前置知识」。

| 小节 | 内容 |
|------|------|
| 谁适合读 | 两类读者的具体画像与阅读路径 |
| 前置学习 | 指向 `:Tutor` / `vimtutor`；列出需要知道的基本概念（Normal/Insert/Visual 模式、hjkl、:w :q 等） |
| 遇到问题怎么办 | 把报错信息丢给 AI agent 分析；`:checkhealth` 和 `:messages` 的价值；本文不是字典是地图——带着问题跳读 |
| nvim12 配置速览 | 一张表列出本配置的全貌（包管理、UI、插件列表、LSP 服务器），让读者先有全局印象 |
| 文件结构一览 | `init.lua` → `lua/config/` → `lua/plugins/` 目录树 |
| 如何使用本文 | 建议阅读顺序：按章或按需跳读；每章末尾「联系」小节的用途 |

**联系** → 读完本章，对有基础者可直接跳至感兴趣的章节

---

### 01 - 配置入口 (`01-entry.md`)

**定位**：解释 Neovim 如何启动、在哪找配置、`init.lua` 做什么。

| 小节 | 内容 |
|------|------|
| Neovim 可执行文件 | `nvim` 二进制在哪（`which nvim`）、AppImage vs 包管理器安装差异；`nvim --version` 看版本和编译特性 |
| 关键环境变量 | `NVIM_APPNAME`（多配置并存核心）、`XDG_CONFIG_HOME`、`XDG_DATA_HOME`、`XDG_STATE_HOME`；配路径关系表；解释 nvim12 为什么用 `NVIM_APPNAME=nvim12` |
| init.lua 的职责 | 作为唯一入口：设置基础项 → require config → require plugins；逐行解读 nvim12 的 15 行 init.lua |
| require() 机制 | Lua 模块查找路径、`lua/` 目录约定；`require("config.options")` 如何映射到 `lua/config/options.lua` |
| 启动链路图 | ASCII 流程图：`nvim` → `init.lua` → `config/` + `plugins/` |

**文档引用**：`:help starting`、`:help $NVIM_APPNAME`、`:help xdg`、`:help require()`

**联系** → `vim.opt` 细节见 02；`require("plugins")` 内部见 04

---

### 02 - 基础设置 (`02-foundation.md`)

**定位**：讲透编辑器的基础配置项和键位映射机制。

| 小节 | 内容 |
|------|------|
| vim.opt 体系 | `vim.opt` / `vim.o` / `vim.go` 的区别；`:help option-list` 为参考入口 |
| options.lua 逐项解读 | nvim12 的每个配置项：`number`、`tabstop`、`shiftwidth`、`expandtab`、`clipboard`、`termguicolors` 等——每项解释含义、推荐值、为什么这样设 |
| 键位映射原理 | `vim.keymap.set(mode, lhs, rhs, opts)` 全参数讲解；六种 mode（n/v/i/c/t/o/x）；`noremap` 与 `silent` 为什么标配 |
| Leader 键设计 | `<Space>` 作为 leader 的优势；分组命名约定（`<Leader>f` = file 系列）；避免冲突的技巧 |
| keymaps.lua 分段解读 | 按分组（通用/终端/LSP/插件）逐段解释 nvim12 的键位配置；每个映射的意义和选择理由 |

**文档引用**：`:help vim.keymap.set`、`:help mapleader`、`:help vim.opt`

**联系** → 本章是其余所有章节的基石；LSP keymaps 延伸见 06

---

### 03 - 包管理器 (`03-package-manager.md`)

**定位**：解释插件管理的历史演进和 vim.pack 的工作方式。

| 小节 | 内容 |
|------|------|
| 为什么需要包管理器 | 手动管理 vs 工具化；vim-plug → packer → lazy.nvim 简史 |
| vim.pack 原理 | `packpath` 目录结构：`pack/*/start/`（自动加载）vs `pack/*/opt/`（按需加载）；`vim.pack.add()` 的工作流程（clone → 放入 packpath → `:packadd`） |
| nvim-pack-lock.json | 锁定版本的意义、如何生成、可重现配置的价值 |
| 动手实践 | **手动 clone 一个插件到 `pack/*/opt/` → 用 `:packadd` 手动加载 → 观察效果**；让读者感受底层机制 |
| 与其他管理器对比 | 和 lazy.nvim 的取舍：为什么 nvim12 选 vim.pack（零外部依赖、内置、简单够用） |
| nvim12 的安装流程 | `nvim-pack-lock.json` 如何让插件安装一键完成 |

**文档引用**：`:help packages`、`:help packadd`、`:help vim.pack.add()`、[nvim-pack-lock 文档](https://neovim.io/doc/user/starting.html#packages)

**联系** → 装好的插件在 04 章被组织与配置

---

### 04 - 插件体系 (`04-plugin-system.md`)

**定位**：解释插件配置文件的组织方式和加载机制。

| 小节 | 内容 |
|------|------|
| plugins/init.lua 调度中心 | 为什么需要独立的 `require("plugins")`；加载顺序的设计考量 |
| 单个插件的配置模式 | 三类模式：自配置型 `require("xxx").setup({})`、事件驱动型、开箱即用型；nvim12 中每类的实例 |
| 懒加载（简要） | 一两句话说明概念——小型配置通常不需要 |
| nvim12 插件全景 | 按功能分类列出所有插件及其对应文件，建立「每个 plugin 文件做什么」的索引 |

**联系** → 本章所有插件在 05-08 章逐一详解

---

### 05 - Treesitter 深度解析 (`05-treesitter.md`)

**定位**：Treesitter 是 Neovim 配置中最容易被误解的部分，这一章把它讲透。

| 小节 | 内容 |
|------|------|
| Tree-sitter 是什么 | 增量解析库；与 regex 高亮的本质区别；AST 概念简述 |
| 为何优于传统高亮 | 语义级 vs 文本级；嵌套结构的准确处理；跨文件引用 |
| 组件拆解 | tree-sitter CLI（解析器编译器）、nvim-treesitter 插件（Neovim 集成）、各语言 parser |
| 解析器安装 | `:TSInstall`、`ensure_installed` 配置项；手动安装和自动安装的区别 |
| 配置详解 | `highlight`、`indent`、`fold`、`incremental_selection` 各模块的作用和配置方法 |
| nvim12 的 treesitter 配置 | 逐段解读 `lua/plugins/nvim-treesitter.lua` |
| 调试与排查 | `:checkhealth nvim-treesitter`；解析器安装失败的排查路径；高亮不生效的常见原因；日志位置 |
| 实用命令 | `:InspectTree` 查看 AST；`:TSHighlightCapturesUnderCursor` 查看语法节点（附 nvim-treesitter 官方仓库确认命令可用性）；`TreesitterContext` 相关命令 |

**文档引用**：[tree-sitter 官网](https://tree-sitter.github.io/)、[nvim-treesitter README](https://github.com/nvim-treesitter/nvim-treesitter)、`:help treesitter`

**联系** → Treesitter 解析结果是 LSP（06）的基础输入；mini.hipatterns（07）依赖 highlight 组

---

### 06 - LSP 体系全解 (`06-lsp.md`)

**定位**：LSP 是代码智能的核心，连接点最多，需要讲清楚全链路。

| 小节 | 内容 |
|------|------|
| LSP 协议是什么 | 客户端-服务器模型；语言服务器独立进程；请求/响应/通知三类消息 |
| Neovim LSP 架构 | `vim.lsp` 内置客户端 + nvim-lspconfig（服务器配置）+ mason（安装管理）——三者分工 |
| Mason：服务器安装器 | `:Mason` 界面；可安装的语言服务器列表；`ensure_installed` 自动安装 |
| nvim-lspconfig：服务器配置 | 最简启动：`lspconfig.xxx.setup({})`；常用配置项（on_attach、capabilities）；autocmd 触发时机 |
| LSP Keymaps 设计 | `K`（hover）、`gd`（定义）、`gr`（引用）、`<Leader>rn`（重命名）、`<Leader>ca`（代码动作）；每个映射背后的 LSP 方法 |
| Completion 衔接 | LSP → omnifunc → mini.completion 的链路；不安装额外补全插件的理由 |
| 诊断三板斧 | `:LspInfo`、`:Mason`、`:checkhealth lsp` 各自查看什么 |
| 日志与调试 | `vim.lsp.set_log_level("debug")` 开启日志；日志位置（`~/.local/state/nvim/lsp.log`）；读懂 LSP 通信日志 |
| 常见坑 | root_dir 找不到（缺少项目标记文件）；多 LSP 冲突处理（lua_ls + stylua formatting）；服务器装了但不启动的排查 |
| nvim12 LSP 配置解读 | 逐文件解读 `mason.lua`、`nvim-lspconfig.lua` 及相关 keymaps |

**文档引用**：[LSP 规范](https://microsoft.github.io/language-server-protocol/)、[nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)、[mason.nvim](https://github.com/williamboman/mason.nvim)、`:help lsp`

**联系** → LSP 补全输出到 mini.completion（07）；LSP 快捷键在 keymaps（02）中定义

---

### 07 - mini.nvim 生态巡礼 (`07-mini.md`)

**定位**：nvim12 使用了 18 个 mini 插件，逐一介绍其功能、配置和组合方式。

| 分组 | 插件 | 功能简介 |
|------|------|----------|
| 编辑增强 | pairs | 自动配对括号、引号 |
| | surround | 添加/修改/删除环绕字符 |
| | ai | 文本对象（函数、参数等） |
| | jump2d | 两键跳转到任意可见位置 |
| | snippets | 代码片段引擎 |
| 补全 | completion | LSP 驱动的自动补全 |
| 界面 | icons | 统一的图标提供者 |
| | statusline | 自定义状态栏 |
| | starter | 启动页 |
| | cursorword | 高亮当前光标下的词 |
| | indentscope | 缩进指示线 |
| | hipatterns | 用颜色标注特定模式 |
| | clue | 按键提示（替代 which-key） |
| | cmdline | 命令行增强 |
| 工具 | sessions | 会话保存与恢复 |
| | diff | 差异对比增强 |
| | pick | 内置文件/缓冲区选择器 |
| | keymap | 键位映射管理器 |

**每款插件讲述模板**：
1. 做什么（一句话）
2. 怎么配置（核心 setup 选项）
3. nvim12 中的实际配置片段
4. 官方 GitHub 仓库链接

**设计哲学**：全部单文件、零外部依赖、API 统一、可独立使用也可组合——专门一节讲这个理念的价值。

**联系** → completion 与 LSP（06）的衔接；pick 与 fzf-lua（08）的取舍理由；clue 替代 which-key 的考量

---

### 08 - 实用插件精选 (`08-plugins.md`)

**定位**：nvim12 中非 mini 系列的重要插件单独成章。

| 插件 | 内容 |
|------|------|
| fzf-lua | 文件模糊搜索、live grep、buffer 切换；nvim12 中的 `<Leader>ff/fg/fb` 键位对应 |
| oil.nvim | 把目录当 buffer 编辑；批量文件操作（创建、删除、重命名） |
| conform.nvim | 代码格式化引擎；`format_on_save` 原理；stylua/isort/black 配置 |
| render-markdown.nvim | markdown 实时渲染预览；配置要点 |
| smear-cursor.nvim | 光标平滑动画；纯视觉增强，配置极简 |

每款插件遵循同样模板：问题 → 方案 → 配置代码 → 官方链接。

**联系** → conform 依赖 LSP/Mason 安装的格式化工具（06）；fzf-lua 与 mini.pick（07）的互补关系

---

### 09 - 融会贯通 (`09-integration.md`)

**定位**：把所有章节串起来，让读者看到全局图，并学会自己扩展。

| 小节 | 内容 |
|------|------|
| 完整依赖关系图 | ASCII 流程图：启动链路 + 运行时数据流（文件打开 → Treesitter 解析 → LSP 分析 → completion 补全 → conform 格式化） |
| 配置间协作实例 | 以"编辑 Python 文件"为场景，追踪从按键到功能的完整链路：打开文件(treesitter)→ 写代码(LSP补全)→ 保存(conform)→ 跳转定义(LSP keymap)→ 报错(diagnostic) |
| 如何扩展这套配置 | 加新插件的完整流程：看文档 → 写 plugin 文件 → 在 keymaps 加映射 → 重启 nvim → `:checkhealth` 验证 |
| 常见配置陷阱 | 新手的典型错误和排查思路汇总 |
| 继续学习资源 | Neovim 官方文档、`:help` 使用技巧、社区资源、相关博客和视频 |

---

## 写作约定

- **术语**：首次出现时括号标注英文（如"语言服务器协议（LSP）"）
- **代码示例**：Lua 代码块标语言、关键行添加注释说明
- **命令引用**：Neovim 命令用反引号（如 `:checkhealth`）；帮助文档用 `:help topic`
- **外部链接**：GitHub 仓库用完整 URL；官方文档用 `:help` 引用
- **每章格式**：标题 → 概述段落 → 各小节 → 「联系」小节 → 「参考」小节
- **联系小节格式**：表格列出关联章节号、关联内容、跳转建议

---

## 额外任务：修改 README.md

在现有 README.md 中添加教程入口：

```markdown
## 教程

想理解这套配置的原理？[Neovim 配置新手教程](docs/tutorial/00-preface.md) 以本配置为范例，从零讲解 Neovim 配置体系。
```

---

## 非目标（明确排除）

- 不写完整的零基础 Neovim 操作教程（指向 `:Tutor` 即可）
- 不涉及 Vimscript 配置方式（只看 Lua）
- 不包含 lazy.nvim 和其他包管理器的深入对比
- 不写视频教程配套脚本

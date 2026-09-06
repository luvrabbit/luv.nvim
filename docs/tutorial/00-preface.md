# 前言

## 谁适合读

这套教程主要面向两类人。

**主要读者**：正在（想）用 Neovim 写代码，可能试过一套现成配置（lazyvim 或者其他），但想弄明白配置的原理和结构，想要一个自己完全掌控的配置。可能知道 Neovim 的基本操作，但看到别人的 `init.lua` 和各种配置文件会头大，不知道怎么解读。想把编辑器调教成自己能完全理解的样子。

**次要读者**：纯新手。如果基础的 Normal 和 Insert 模式都分不清，建议先学习基础操作，比如说打开 Neovim 执行 `:Tutor`（或者终端里跑 `vimtutor`），跟完内置教程，然后再来看本教程。

这本教程将会教你的是怎么理解、修改和搭建一套**自己的** Neovim 配置。

## 遇到问题怎么进行分析

如果你是个新手，进行过Neovim的配置，那我相信你肯定会遇到过问题。下面三个是我碰到问题较为实用的办法。

1. **把报错信息丢给 AI 分析。**
告诉 AI agent 你在做什么、改了什么文件、背景是什么，然后贴出错误信息，多数时候就能定位原因。包括很多时候你想读官方文档找需要的信息，也都可以交给 agent 来做。

2. **`:checkhealth`**
这是 Neovim 自带的体检命令。觉得某个插件、LSP 或 Treesitter 不工作时，跑 `:checkhealth`，它会扫描你的环境并标出缺失的依赖或配置问题。

3. **看log文件**
有些插件会生成一些log文件，里面会有很多信息，你不需要详细了解，只需要问一下agent：帮我看一下我的插件配置的log文件，分析一下里面的错误，这样的一句话就可以了。

另外，这本教程是一张地图，不是百科全书。没必要从头到尾逐章读。对哪个话题感兴趣，直接跳到对应章节就可以。

## 我的 nvim12 配置简述

本教程以我的 `nvim12` 这套配置为教学材料。它是一套面向 Neovim 0.12+、纯 Lua 的中等规模配置.
配置了treesitter，lsp等基本功能
同时高度利用mini.nvim系列插件

## 文件结构一览

```
~/.config/nvim12/
├── init.lua                    -- 入口文件
├── nvim-pack-lock.json         -- vim.pack 依赖锁
├── lua/
│   ├── config/
│   │   ├── options.lua         -- 编辑器选项
│   │   └── keymaps.lua         -- 快捷键映射
│   └── plugins/
│       ├── init.lua            -- 插件入口（vim.pack 加载）
│       ├── colorscheme.lua     -- 主题配置
│       ├── conform.lua         -- 格式化配置
│       ├── fzf-lua.lua         -- 文件搜索配置
│       ├── mason.lua           -- LSP等相关 安装器
│       ├── mini.lua            -- mini.nvim 模块
│       ├── nvim-lspconfig.lua  -- LSP 客户端配置
│       ├── nvim-treesitter.lua -- Treesitter 配置
│       ├── oil.lua             -- 文件管理器配置
│       ├── render-markdown.lua -- Markdown 渲染
│       ├── smear-cursor.lua    -- 光标动画
│       └── which-key.lua       -- （已注释，由 mini.clue 替代）
└── README.md
```

## 怎么读

如果你是 Neovim 配置新手，建议按顺序读：00（本章）→ 01 → 02 → ... → 09。每章都建立在前面章节的基础上，循序渐进。

如果你已经有配置经验，直接跳到感兴趣的章节就行。比如想了解 LSP，直接翻到 nvim-lspconfig 那章；想配置新的格式化工具，看 conform 章节。每章末尾的"联系"会标出该章与哪些章节有关联。

每章大致遵循相同的结构：先讲文件的职责和位置，再逐段解释代码，最后给出可操作的修改建议。

## 联系

本章是整个教程的入口。读完后，你应该对 nvim12 的整体结构有了基本印象。接下来跳到第 01 章，看看从 `init.lua` 开始，Neovim 到底是怎么启动起来的。

## 参考

- `:help tutor` -- Neovim 内置教程
- `:help checkhealth` -- 体检命令文档
  这些 help 文档可能比较长，可以善用搜索，或者直接让 agent 帮你定位。

# Tree-sitter

语法高亮这件事，大多数人不一定会多想。你打开一个 `.py` 文件，`def` 是橙色的，`return` 是蓝色的，字符串是绿色的——好像本该如此。

但如果你遇到过函数名和关键字撞色、多行字符串一半亮一半暗、模板字符串里的变量没被识别，问题很可能出在高亮引擎本身。

这一章讲 Tree-sitter：它是什么、为什么比传统方式好、nvim12 怎么用、出问题怎么排查。

## Tree-sitter 是什么

Tree-sitter 是一个增量解析库（incremental parsing library）。它和 Neovim 没有直接关系。它是一个独立的开源项目，可以被任何编辑器或 IDE 集成。

核心思想很直接：把源代码解析成一棵**抽象语法树（AST）**。

拿最简单的赋值语句来说：

```python
x = 1 + 2
```

Tree-sitter 会把它解析成这样的树形结构：

```
assignment
├── left: identifier "x"
├── operator: "="
└── right: binary_operator
    ├── left: integer "1"
    ├── operator: "+"
    └── right: integer "2"
```

每个节点都有明确的类型。`x` 是 `identifier`，`1` 和 `2` 是 `integer`，`+` 是 `operator`。这些节点构成了一个完整的语法结构。

Neovim 通过 **nvim-treesitter** 插件来集成 Tree-sitter。这个插件在 Neovim 和 Tree-sitter 之间搭了一座桥：管理解析器的安装、启动解析、然后把解析结果（AST）暴露给 Neovim 的高亮、缩进和折叠系统。

## 为何优于传统 regex 高亮

传统方案基于正则表达式。它扫描文本、匹配关键词和模式、然后涂颜色。问题在于 regex 没有上下文意识。

举个例子。这段 JavaScript：

```javascript
function foo() {
  // ...
}
```

Regex 看到 `function` 这个词，涂成关键字颜色。它不知道这是个函数定义。Tree-sitter 看到的是 `function_declaration` 节点，明确知道 `function` 是声明关键字。

换一个更刁钻的例子：

```javascript
const obj = {
  method: function () {
    return "hello";
  },
};
```

Regex 看到 `function` 仍然只涂关键字色。Tree-sitter 看到的是 `property` 下的 `function`，一个作为属性值的函数表达式。语义完全不同。Tree-sitter 甚至可以给函数名 `method` 涂上不同颜色，因为它知道这是个方法定义。

再说多行字符串：

```python
text = """
  hello
  world
"""
```

Regex 遇到 `"""` 后开始匹配字符串，但经常因为转义字符或嵌套引号导致高亮中断。Tree-sitter 的解析器理解 Python 的完整语法，知道 `"""` 必须成对出现，中间的内容全部是字符串节点，不会在换行处断裂。

模板字符串也一样：

```javascript
const msg = `Hello, ${name}!`;
```

Regex 通常把整个模板字符串涂成一种颜色，或者中断在 `${}` 处。Tree-sitter 知道这个 AST 有三层：模板字符串本身是 `template_string`，其中的 `${}` 是 `template_substitution`，`name` 是内部的 `identifier`。三种节点可以分别着色。

精确高亮之外，Tree-sitter 还带来了文本处理工具做不到的能力：

- **语法感知的缩进**：不靠 `=` 对齐或 `indentexpr` 猜测，而是根据 AST 节点决定缩进
- **代码折叠**：按 `function`、`if`、`class` 等语法结构折叠，而不是按空白行
- **增量选区**：从 `identifier` 到 `expression` 到 `statement` 到 `block`，每次扩大一层语法范围
- **文本对象**：`af`（around function）、`if`（inner function）等语法单元选择

这些能力都有一个共同前提：编辑器能理解源代码的结构。Regex 给不了这个，Tree-sitter 可以。

## 组件拆解

Tree-sitter 在 Neovim 中涉及三个层次，很多人把它们混为一谈，分清楚会很有帮助。

| 组件            | 是什么                                               | 谁提供                          |
| --------------- | ---------------------------------------------------- | ------------------------------- |
| tree-sitter CLI | Parser 编译器，把 grammar.js 编译成 .so 动态库       | tree-sitter/tree-sitter         |
| Language parser | 针对某语言的解析器动态库（如 tree-sitter-python.so） | 社区维护，每个语言一个仓库      |
| nvim-treesitter | Neovim 集成层，管理 parser 安装和模块配置            | nvim-treesitter/nvim-treesitter |

**tree-sitter CLI** 是底层工具。语法定义写在 `grammar.js` 里，CLI 把它编译成 C 语言的动态库（`.so` 文件）。这个 CLI 在日常使用中几乎不会直接碰到——nvim-treesitter 会自动调用它。

**Language parser** 是编译好的 `.so` 文件。Neovim 打开一个文件时，需要对应语言的 parser 来解析代码。有 20 种语言的代码，就需要 20 个 parser。每个 parser 由社区维护在单独的仓库里（比如 `tree-sitter/tree-sitter-python`、`tree-sitter/tree-sitter-lua`）。

**nvim-treesitter** 是你真正打交道的插件。它管理 parser 的下载、编译和更新，同时提供 Neovim 端的配置入口——设置高亮、缩进、折叠等模块的参数。

## nvim12 的 Treesitter 配置

nvim12 的 Treesitter 配置非常精炼，整个文件只有 13 行：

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

逐行来看。

第一行 `vim.pack.add({...})` 声明插件来源。和之前见到的 colorscheme、conform 配置一样——nvim-treesitter 本身是一个 GitHub 仓库，`vim.pack.add` 把它克隆下来。没有这行，后面所有 Treesitter 功能都不存在。

然后是一个 `FileType` 自动命令。`pattern = "*"` 表示匹配所有文件类型。每次打开文件时，这个回调都会执行。

回调里做了三件事：

1. `vim.treesitter.language.get_lang(...)`——把 Neovim 的文件类型（如 `python`、`lua`、`c`）转换成 Tree-sitter 的语言名。绝大多数情况下一样，但偶有例外（比如 `filetype=sh`，对应的 treesitter 语言名是 `bash`）。`get_lang()` 就是做这个映射的。

2. `vim.treesitter.language.add(lang)`——检查该语言的 parser 是否已安装。如果没装，尝试下载编译；如果已装，返回 `true`。这是 Neovim 0.10+ 内置的函数，不需要 nvim-treesitter 提供。

3. `vim.treesitter.start(ev.buf, lang)`——正式启动该 buffer 的 Treesitter 解析。解析器开始工作，把源代码变成 AST，高亮系统从中提取语法信息进行着色。

三个条件连起来的效果是：打开文件 -> 查语言名 -> 检查 parser -> 启动解析。任何一个环节失败（比如 parser 没装好），代码就安静地跳过，不报错也不弹窗。Neovim 会退回到 regex 高亮。

这个配置没有调用任何 `require("nvim-treesitter").setup()`。nvim12 选择使用 Neovim 内建的 `vim.treesitter` API 直接管理 Treesitter，而不是通过 nvim-treesitter 的封装层。这是 Neovim 0.10+ 的新做法——底层的 parser 管理已经内置了，nvim-treesitter 插件的作用退化为提供额外模块（如增量选区、文本对象）和便捷命令（如 `:TSInstall`、`:TSInstallInfo`）。

## 如何安装语言 parser

上面说到 `vim.treesitter.language.add(lang)` 会自动安装 parser。这个自动安装依赖 nvim-treesitter 插件——需要先启动一次 Neovim，让 `vim.pack.add` 把 nvim-treesitter 克隆下来，自动安装才会生效。

自动安装的 parser 文件存放在：

```bash
ls ~/.local/share/nvim12/site/pack/core/opt/nvim-treesitter/parser/
```

也可以手动安装指定语言的 parser：

```
:TSInstall python lua c
```

`TSInstall` 是 nvim-treesitter 提供的命令，编译对应语言的 grammar 并安装 parser。一次装多个，空格分隔。

查看当前所有已安装的 parser：

```
:TSInstallInfo
```

输出会列出支持的所有语言和安装状态。`[installed]` 标记已装，`[not installed]` 标记未装。

## 调试与排查

Treesitter 高亮出问题时，先别急着怀疑配置。下面是一条排查路线，从最轻量的检查开始。

**第一站：`:checkhealth nvim-treesitter`**

这是最全面的诊断命令。运行后会显示一个详细的健康报告，包括：

- Neovim 版本是否满足最低要求
- tree-sitter CLI 是否可用
- 每个语言的 parser 安装状态
- 高亮模块是否正常加载

红色 `ERROR` 项优先处理，黄色 `WARNING` 项可以稍后看。如果报告里某个语言的 parser 状态是 `missing`，运行 `:TSInstall <语言名>` 安装即可。

**第二站：`:InspectTree`**

这个命令打开一个侧边窗口，显示当前 buffer 的完整 AST 结构。

```
(program [0, 0] - [3, 0]
  (function_definition [0, 0] - [2, 1]
    name: (identifier [0, 4] - [0, 7])
    parameters: (parameters [0, 7] - [0, 9])
    body: (block [1, 2] - [2, 1]
      (return_statement [1, 2] - [1, 8]
        (integer [1, 9] - [1, 10])))))
```

每行显示一个节点的类型、起始位置和结束位置。如果某些代码段不在预期节点内（比如一个长字符串中途断了），可以在 AST 图上直观地看到。

**第三站：`:Inspect`**

`:Inspect` 是检查高亮组归属的命令。把光标放在一个字符上然后执行 `:Inspect`，它会显示当前位置应用的所有语法高亮组。输出大概是这样：

```
> x
  treesitter: @variable
  syntax:    Identifier
```

上面一行是 Treesitter 捕获的组（`@variable`），下面一行是传统 Vim 语法的高亮组（`Identifier`）。如果 Treesitter 捕获组没有出现，说明 Treesitter 解析没生效。如果出现了但颜色不对，说明 colorscheme 对那个高亮组的定义和你的预期不一样。

（注意：用 `:Inspect`。不要用 `:TSHighlightCapturesUnderCursor`，那个命令已经过时了。）

**常见问题：高亮为什么没生效**

1. **文件类型不对**——先确认 `filetype` 正确：`:set filetype?`。比如你打开一个 `.cfg` 文件，Neovim 可能把它识别为 `conf` 或完全不识别。文件类型为空的话 Treesitter 不会启动。

2. **Parser 版本不匹配**——Neovim 和 parser 的版本有对应关系。Neovim 大版本升级后，旧 parser 可能不兼容。运行 `:TSUpdate` 更新所有 parser。

3. **Colorscheme 问题**——`:Inspect` 显示 Treesitter 捕获组正确但颜色不对，那是 colorscheme 的配色问题。临时切换到另一个 colorscheme（`:colorscheme default`）验证一下。

**日志位置**

Treesitter 的错误和调试信息会写入 Neovim 的状态目录：

```bash
~/.local/state/nvim12/
```

在这个目录下找 `log` 文件（可能是 `nvim.log`），搜索 `treesitter` 关键词。如果自动安装 parser 失败，错误信息会写在这里。

**Lua 调试**

直接在 Neovim 中检查当前 buffer 的 parser 状态：

```
:lua print(vim.inspect(vim.treesitter.get_parser(0)))
```

返回 `nil` 说明 parser 没启动。返回一个 parser 对象则说明解析器是活的。

## 联系

Treesitter 解析出的 AST 不只服务于高亮。下一章（LSP 系统）会用到的很多信息——变量引用、函数定义、跳转到定义——都建立在对源代码结构的理解上，而 Treesitter 是 Neovim 获得这个理解的第一个管道。

第 07 章的 `mini.hipatterns` 也深度依赖 Treesitter：它通过 Treesitter 的高亮捕获组来叠加额外的颜色标记。没有 Treesitter，mini.hipatterns 的彩色匹配功能就无法工作。

## 参考

- [tree-sitter 官网](https://tree-sitter.github.io/tree-sitter/) — 官方文档，解析器语法参考
- [nvim-treesitter README](https://github.com/nvim-treesitter/nvim-treesitter) — 插件文档，命令参考
- `:help treesitter` — Neovim 内建 Treesitter 帮助
- `:help lua-treesitter` — Lua API 参考，vim.treesitter 命名空间
- `:help treesitter-highlight` — 高亮模块配置
- `:help vim.treesitter.language.add` — parser 管理 API
- `:help vim.treesitter.start` — 启动解析器
- `:help :InspectTree` — AST 查看命令
- `:help :Inspect` — 检查高亮组归属
- `:help :checkhealth` — 健康检查框架

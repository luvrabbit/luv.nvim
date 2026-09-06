# 整合：完整链路一览

这是教程的最后一章。前面八章拆了 nvim12 的每个零件，这一章把它们装回去。你会看到完整的依赖关系、一次编辑背后的数据流、模块怎么协作，还有怎么在这套东西上做扩展。

## 完整依赖关系图

启动 Neovim 时，所有配置文件的加载顺序和依赖关系，一张图就能说清楚：

```
┌──────────────────────────────────────────────────────────────────────────┐
│                           $ nvim12                                        │
│                             │                                            │
│         $NVIM_APPNAME=nvim12                                              │
│                             │                                            │
│                      init.lua (入口)                                    │
│                      ╱         ╲                                         │
│             config/           plugins/                                    │
│             ╱    ╲                 ╲                                      │
│      keymaps.lua  options.lua    init.lua (调度中心)                     │
│      (快捷键定义)  (编辑器设置)     │                                      │
│                                    ├─ colorscheme.lua  →  tokyonight     │
│                                    ├─ nvim-treesitter  →  语法高亮       │
│                                    ├─ mason.lua        →  LSP 安装       │
│                                    ├─ nvim-lspconfig   →  LSP 配置       │
│                                    ├─ mini.lua (18 个模块)               │
│                                    │    ├─ completion  ←→  LSP 补全      │
│                                    │    ├─ clue        →  按键提示       │
│                                    │    ├─ hipatterns  ←→ treesitter     │
│                                    │    ├─ pairs       →  自动括号       │
│                                    │    ├─ surround    →  环绕编辑       │
│                                    │    ├─ ai          →  文本对象       │
│                                    │    ├─ pick        →  快速选择       │
│                                    │    └─ ...                           │
│                                    ├─ fzf-lua.lua     →  文件搜索       │
│                                    ├─ conform.lua     →  代码格式化     │
│                                    ├─ oil.lua         →  文件管理       │
│                                    ├─ render-markdown →  MD 预览        │
│                                    └─ smear-cursor    →  光标动画       │
└──────────────────────────────────────────────────────────────────────────┘
```

加载顺序就是 `init.lua` 里 require 的顺序：

1. `require("vim._core.ui2").enable({})` — 先启用新 UI 子系统
2. `require("config.keymaps")` — 加载快捷键。Leader 键必须在插件前设好
3. `require("config.options")` — 加载编辑器选项
4. `require("plugins")` — 触发 `plugins/init.lua`，它自动扫 `lua/plugins/` 下所有 `.lua` 文件

`lua/plugins/` 下的文件按字典序加载（`vim.fn.readdir` 返回的就是字典序），所以 `colorscheme.lua` 先于 `conform.lua`，`mini.lua` 先于 `mason.lua`。大多数时候这个顺序不重要，每个文件只管自己的事。但如果两个插件争同一个设置，后加载的会覆盖先加载的。

## 运行时数据流：以编辑 Python 文件为例

理清静态结构之后，来看看实际运行时发生了什么。假设你打开一个 `main.py`，敲了几行代码，然后保存。

### 1. 打开文件

执行 `nvim12 main.py`：

Neovim 检测到 `.py` 后缀，设置 `filetype=python`，触发 `FileType` 事件。

```lua
-- plugins/nvim-treesitter.lua 中注册的自动命令被触发
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    -- lang = "python"（filetype "python" → treesitter 语言名 "python"）
    if lang and vim.treesitter.language.add(lang) then
      -- 检查 parser 是否已安装，没有就自动下载编译
      -- 然后启动解析器，把 main.py 解析成 AST
      vim.treesitter.start(ev.buf, lang)
    end
  end,
})
```

解析器启动后，Tree-sitter 把整个文件扫一遍，生成一棵 AST。高亮系统从 AST 节点里提取类型信息，给 `import`、`def`、`class` 这些关键字涂上对应的颜色。整个过程在你看到编辑器之前就完成了。

几乎同时，`LspAttach` 事件也被触发：

```lua
-- plugins/nvim-lspconfig.lua 中注册的自动命令
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    -- 为这个 buffer 注册 LSP 专属快捷键
    local map = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = ev.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Goto definition")
    map("K", vim.lsp.buf.hover, "Hover documentation")
    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    -- ... 其余映射
  end,
})
```

这些快捷键只在这个 buffer 里生效（`buffer = ev.buf`），不会污染全局 Normal 模式。

### 2. 输入代码

你在 Insert 模式里敲 `def hello():`。每按一个字符，多个插件同时在响应：

- **Tree-sitter** 做增量解析。它不会重新解析整个文件，只在语法树上更新受影响的节点。这就是"增量"的意思——就算文件几千行，每次按键也只重算局部 AST。`def` 被识别为 `function_definition` 的关键字，`hello` 被识别为函数名。
- **mini.pairs** 监听按键。输入 `(` 时它自动插入配对的 `)`，光标定位到括号中间。输入 `:` 后按回车，自动缩进函数体。
- **mini.hipatterns** 扫描新增文本，检查有没有 `TODO`、`FIXME`、`HACK`、`NOTE` 标记或十六进制颜色字符串。如果 `def` 后面跟了 `# TODO: implement`，`TODO` 就会被高亮成醒目的颜色。

继续输入函数体：

```python
def hello():
    name = "world"
    print(f"Hello, {name}!")
```

注意 `f"Hello, {name}!"` 这行。Tree-sitter 理解 Python 的 f-string 语法，它把 `f"..."` 解析为 `interpolated_string`，把 `{name}` 解析为 `interpolation`，把 `name` 解析为内部的 `identifier`。三种节点在 colorscheme 里的高亮组不同，你会看到三部分显示为不同的颜色。这不是简单字符串高亮能做到的。

### 3. 触发补全

在 `print(f"Hello, {name}!")` 下面另起一行，输入 `hello.`。这时候发生了更复杂的事：

1. 输入 `.` 之后，mini.completion 检测到触发条件（前置字符变了），调用 `vim.lsp.buf.completion()` 向 pyright 发 `textDocument/completion` 请求。
2. pyright 分析当前作用域，发现 `hello` 是一个函数，类型是 `() -> None`，所以没有可补全的成员（函数没有返回值）。如果 `hello` 返回一个字符串，pyright 会返回字符串的方法列表，比如 `.upper()`、`.lower()`、`.split()`。
3. pyright 把补全列表通过 LSP 协议返回给 Neovim。mini.completion 收到列表，在一个弹出菜单里展示。

在补全菜单里按 `Tab` 选择一个选项。mini.keymap 预先配好的多步映射接管了这次按键：

```lua
-- mini.lua 中的多步映射配置
local tab_steps = { "minisnippets_next", "minisnippets_expand", "pmenu_next" }
map_multistep("i", "<Tab>", tab_steps)

local shifttab_steps = { "minisnippets_prev", "pmenu_prev" }
map_multistep("i", "<S-Tab>", shifttab_steps)
```

`map_multistep` 的意思是：按 Tab 时，依次检查这些操作是否可用。如果补全菜单显示着，`pmenu_next` 会选中下一项。如果菜单没显示同时有代码片段能展开，就展开片段。Tab 键的行为是上下文感知的。

### 4. 跳转到定义

看到一行代码调了某个函数，不知道从哪来的。Normal 模式下光标移到函数名上，按 `gd`：

```lua
-- nvim-lspconfig.lua 中注册的映射
map("gd", vim.lsp.buf.definition, "Goto definition")
```

Neovim 向 pyright 发 `textDocument/definition` 请求。pyright 在自己的符号表里查这个函数名，返回定义所在的文件和行号。Neovim 打开目标文件（还没打开的话），光标定位到定义行。如果你之前没见过这个文件，Tree-sitter 会在这里也启动解析器，高亮随之生效。

按 `gr`（查找引用），pyright 返回当前项目里所有引用了这个函数的位置。按 `K`，pyright 返回函数的文档字符串（如果有的话），显示在浮动窗口里。

### 5. 检查诊断

在某行代码上犯了错——比如变量名拼错了。pyright 通过 `textDocument/publishDiagnostics` 通知 Neovim。`vim.diagnostic` 模块收到通知后，在侧边栏显示错误标记，状态栏上的诊断计数也会更新。

可以用 `]d` 跳到下一个诊断位置，`[d` 跳回上一个。光标停在错误行上时，按 `gl` 打开浮窗看详细的错误信息：

```lua
-- nvim-lspconfig.lua
map("[d", vim.diagnostic.goto_prev, "Prev diagnostic")
map("]d", vim.diagnostic.goto_next, "Next diagnostic")
map("gl", vim.diagnostic.open_float, "show line diagnostics")
```

### 6. 保存文件

按 `<C-s>` 触发保存。`<C-s>` 在 keymaps.lua 里绑定了 `:w`：

```lua
vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>w<CR>", { silent = true })
```

`:w` 命令触发 `BufWritePre` 自动事件。conform.nvim 监听了这个事件，在保存前执行格式化：

```lua
-- conform.lua
conform.setup({
  formatters_by_ft = {
    python = { "isort", "black" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_format = "fallback",
  },
})
```

conform 依次调 `isort` 和 `black`。isort 重排 import 顺序，black 重新格式化代码（调整缩进、行宽、空格等）。两者都完成后，Neovim 把格式化后的内容写入磁盘。整个过程在你按 `<C-s>` 之后 500 毫秒内完成。超出这个时限，保存照常进行，但格式化可能不完全。

如果 `isort` 或 `black` 不可用，`lsp_format = "fallback"` 让 conform 尝试用 LSP 的 `textDocument/formatting` 作为后备。LSP 也格式不了的话，conform 安静跳过，不报错。

### 7. 退出

按 `:q` 退出。如果你开了 session 管理（mini.sessions），退出时当前打开的窗口布局和 buffer 列表会被保存。下次打开 nvim12，上次的工作区自动恢复。

## 配置间协作实例

几个关键模块之间协作紧密，理解这些协作比理解单个配置更重要。

### LSP 全链路

```
Mason 安装 LSP 服务器            →  mason.lua（ensure_installed）
         ↓
vim.lsp.enable() 声明启用         →  nvim-lspconfig.lua
         ↓
文件打开时 LSP 自动连接           →  Neovim 内建机制
         ↓
LspAttach 事件触发               →  nvim-lspconfig.lua 自动命令
         ↓
注册 buffer 级快捷键             →  gd / gr / K / <leader>rn 等
         ↓
mini.completion 提供 UI          →  mini.lua：completion.setup()
         ↓
Tab / S-Tab 多步映射控制选取     →  mini.lua：map_multistep
```

这条链路上，`mason.lua` 负责安装，`nvim-lspconfig.lua` 负责启用和绑定事件，`mini.lua` 负责补全的交互体验。三个文件各管一摊，合在一起才形成完整的 LSP 体验。

### 格式化全链路

```
conform.setup() 注册格式化工具    →  conform.lua
         ↓
format_on_save 监听 BufWritePre   →  conform 内建机制
         ↓
按文件类型调用格式化器            →  python: isort → black
         │                           lua: stylua
         ↓
如果格式化器不存在，回退到 LSP    →  lsp_format = "fallback"
         ↓
格式化完成后写入磁盘
```

注意 `format_on_save` 用的是 `BufWritePre` 事件，意味着格式化的时机是在文件写入磁盘之前、验证之后。如果格式化失败，写入仍然会执行——conform 不会因为格式化出错就拦住你保存。

### 搜索全链路

```
fzf-lua.lua 配置主搜索入口         →  <leader>ff（文件）/ <leader>fg（内容）
         ↓
miniclue 在按下 <leader> 后弹出   →  显示可用的一级快捷键
         ↓
如果你用 mini.pick 做快速选择     →  作为 fzf-lua 的轻量替代
```

fzf-lua 和 mini.pick 功能重叠，两者都是模糊选择器。nvim12 的策略是：fzf-lua 作为主力（搜索性能更好），mini.pick 作为辅助（内置在 mini 生态里，无需额外依赖）。`mini.clue` 不参与搜索本身，但它会在你按 `<leader>` 后列出所有快捷键，包括 `<leader>ff` 和 `<leader>fg`，帮你记住入口。

## 如何扩展这套配置

基于前面协作关系的理解，来看看实际的扩展操作。每种扩展都有固定的步骤和验证方法。

### 添加新插件

以添加 `nvim-autopairs` 为例（一个独立的自动括号插件，和 mini.pairs 功能类似，但你可以用它来测试添加流程）：

**步骤 1：创建插件文件**

在 `lua/plugins/` 下创建 `autopairs.lua`：

```lua
vim.pack.add({
  { src = "https://github.com/windwp/nvim-autopairs", name = "nvim-autopairs" },
})

require("nvim-autopairs").setup({})
```

不需要改 `init.lua`。`plugins/init.lua` 下次启动时会自动扫到这个新文件并加载。`vim.pack.add` 会检查插件是否已安装，没有就自动克隆。

**步骤 2：重启验证**

保存文件后重启 Neovim。观察消息区有没有报错。没有的话，运行：

```
:checkhealth nvim-autopairs
```

如果插件没有 checkhealth，做个简单的功能测试：Insert 模式下输入 `(`，看是否自动补全 `)`。

**步骤 3（可选）：添加快捷键**

需要快捷键的话，在插件配置文件里追加 `vim.keymap.set`，或者在 `keymaps.lua` 里加（如果你想把所有快捷键集中在一处）。

**步骤 4（可选）：禁用旧插件**

用 nvim-autopairs 替代 mini.pairs 的话，需要禁用 mini.lua 里的 `pairs` 模块。注释掉对应行：

```lua
-- require("mini.pairs").setup()
```

重启后 mini.pairs 不再加载，和 nvim-autopairs 不会冲突。

### 修改现有配置

**换主题**

`lua/plugins/colorscheme.lua` 里有一行：

```lua
vim.cmd.colorscheme("tokyonight-moon")
```

把 `"tokyonight-moon"` 换成 `"catppuccin-latte"`（或其他已安装的主题）。重启 Neovim，新主题生效。显示异常的话，检查 `vim.opt.termguicolors` 是不是 `true`。

**改快捷键**

快捷键在两个地方：

- 全局快捷键在 `lua/config/keymaps.lua`。比如把保存键从 `<C-s>` 改成 `<C-q>`，找到对应行改掉就行。
- LSP 相关的快捷键在 `lua/plugins/nvim-lspconfig.lua` 的 `LspAttach` 回调里。`gd`、`gr`、`K` 等都在那里。

某个快捷键不生效，可能是后面加载的映射覆盖了前面的。检查两个文件是不是定义了同一个键位。

**添加新的 LSP 服务器**

两步完成：

1. 在 Mason 里安装：`:Mason` 打开界面，搜索目标服务器，按 `i` 安装。或者直接 `:MasonInstall <server-name>`。
2. 在 `nvim-lspconfig.lua` 里加一行：`vim.lsp.enable("<server-name>")`。

以添加 `rust_analyzer` 为例：

```lua
-- 在 nvim-lspconfig.lua 里已有三个 enable 的后面追加
vim.lsp.enable("rust_analyzer")
```

重启后打开一个 Rust 文件，pyright 换成 rust_analyzer，其余机制完全一样——`LspAttach` 事件同样触发，快捷键同样注册，补全同样走 mini.completion。

**查看 Mason 已安装的服务器列表：**

```
:Mason
```

或者在终端里看：

```bash
ls ~/.local/share/nvim12/mason/bin/
```

某个服务器没在列表里，说明 Mason 还没装它。

### 验证修改

不管做哪种修改，验证方法都是同一个流程：

1. **重启 Neovim**（`:restart` 或退出重开）。
2. **看消息区有没有红色错误**——`:messages` 显示启动以来的所有消息。
3. **`:checkhealth`** 针对受影响的组件跑一遍健康检查。
4. **手动触发功能**——比如改了格式化配置，就改一段代码然后保存，看格式化是否生效。

### 备份配置

改之前备份一下当前配置是个好习惯：

```bash
cp -r ~/.config/nvim12 ~/.config/nvim12.bak.$(date +%Y%m%d)
```

改出问题了随时回退：

```bash
rm -rf ~/.config/nvim12 && mv ~/.config/nvim12.bak.20260315 ~/.config/nvim12
```

## 常见配置陷阱

下面这些问题在配置 Neovim 的过程中几乎一定会遇到。提前知道能省不少时间。

### 修改没生效

这是最常碰到的问题。按优先级顺序排查：

1. **文件名是不是打错了**——`lua/plugins/conform.lua` 而不是 `lua/plugins/confrom.lua`。Lua 的 require 对大小写敏感。
2. **有没有重启 Neovim**——`require()` 只加载一次，就算改了文件，正在运行的 Neovim 也不会重新加载。按 `<leader>rr` 重启再试。
3. **文件在不在正确的位置**——`require("plugins.foo")` 对应的是 `lua/plugins/foo.lua`，不是 `lua/plugins/foo/`，也不是 `plugins/foo.lua`（缺少 `lua/` 前缀）。
4. **是不是被其他配置覆盖了**——比如 keymaps.lua 里定义了 `gl`，nvim-lspconfig.lua 也用 `buffer = ev.buf` 定义了 `gl`。后者的优先级更高，因为 buffer 级映射优先于全局映射。这不是 bug，是 Neovim 映射机制的约定。

### 插件没安装

`vim.pack.add` 自动安装插件需要网络连接和 git。以下情况可能失败：

- **网络不通**——公司内网、代理没配、GitHub 被屏蔽。检查 `ping github.com` 通不通。
- **git 不可用**——`git --version` 确认 git 已装。
- **磁盘空间不足**——`df -h` 检查。

`:checkhealth` 会帮你诊断这些问题。如果某个插件缺失，可以手动安装：

```bash
git clone https://github.com/用户名/仓库名 \
  ~/.local/share/nvim12/site/pack/core/opt/插件名
```

### 键位冲突

发现按某个快捷键没有执行预期操作，而是做了别的事：

1. 检查后面加载的映射是否覆盖了前面的。`lua/plugins/` 下的文件按字典序加载，`a开头.lua` 中的映射在 `z开头.lua` 的映射之前注册。后面的 `vim.keymap.set` 会覆盖前面的，因为它们用的是相同的 mode + lhs 组合。
2. 检查有没有 buffer 级映射（`{ buffer = bufnr }`）覆盖了全局映射。Neovim 的优先级是：buffer 级 > 全局级。
3. 输入 `:map <按键>` 查看当前键位的最终绑定。比如 `:map gd` 会显示 `gd` 在所有模式下的映射状态。

### LSP 不工作

LSP 的问题有清晰的排查路线：

1. **`:LspInfo`**——这是第一站。它会显示当前 buffer 连了哪些 LSP 服务器，状态是 `starting`、`running` 还是 `stopped`。如果列表为空，说明 LSP 根本没连上。
2. **`:checkhealth lsp`**——检查 LSP 相关的系统配置。
3. **`:checkhealth mason`**——确认目标语言的服务器已装。
4. **看 `lsp.log`**——LSP 的通信日志在 `~/.local/state/nvim12/lsp.log`。每次请求和响应都记在这里。如果 pyright 返回了错误，这里能看到。

典型的问题包括：

- **服务器没装**——`:Mason` 确认。
- **服务器没启用**——`nvim-lspconfig.lua` 里没有 `vim.lsp.enable("xxx")`。
- **文件类型不匹配**——`:set filetype?` 确认当前文件类型。比如 `.cfg` 文件不会被识别为任何已知类型，LSP 不会启动。
- **根目录识别错误**——`vim.lsp.enable` 会自动向上找 `pyproject.toml` 或 `.git` 目录作为项目根。如果你的 `main.py` 不在项目中，LSP 可能无法确定根目录，功能受限。

### 启动报错

启动 Neovim 时看到红色错误：

1. **`:messages`** 看完整的错误堆栈。错误信息会指出是哪个文件哪一行出了问题。
2. 最常见的两种错误：`module 'plugins.xxx' not found`（文件不存在或路径不对）和调了一个 `nil` 值上的方法（插件 API 变了，或者 `setup()` 没调成功）。
3. 如果某个插件文件报错，在 `lua/plugins/` 目录里找到它，暂时注释掉内容（或者重命名为 `.lua.bak`），重启后再逐步排查。

## 继续学习资源

教程到这里结束了，但 Neovim 的旅程才刚刚开始。

**`:help` 体系**

这是最权威、最完整的参考。Neovim 的帮助系统本身就是信息组织方式的典范：

- `:help`——打开帮助首页，从这里可以导航到所有主题
- `:help lua-guide`——Neovim 的 Lua 配置指南，读完水平会上一个台阶
- `:help news`——每个版本的新功能列表。Neovim 迭代很快，news 文件是最可靠的更新来源
- `:help 'option_name'`——查看某个选项的完整文档，包括取值范围、默认值、副作用
- `:help vim.opt` / `:help vim.keymap.set`——Lua API 参考
- `:help lsp-extension`——LSP 协议扩展指南

**社区资源**

- [Neovim Wiki](https://github.com/neovim/neovim/wiki)——官方 Wiki，包含 FAQ、安装指南、技巧集合
- [This Week in Neovim](https://this-week-in-neovim.org/)——每周 Neovim 生态新闻。新插件发布、重要更新、社区讨论，汇总在这里
- [Neovim Discourse](https://neovim.discourse.group/)——官方论坛，开发者和重度用户聚集地

**配置灵感**

- [LazyVim](https://www.lazyvim.org/)——目前最流行的 Neovim 发行版。想看看 100+ 插件的配置长什么样，这是一个很好的参考
- [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)——一个文件搞定的入门配置，和 nvim12 的理念类似但实现方式不同
- [Neovim 配置合集](https://github.com/neovim/neovim/wiki/Related-projects)——官方 Wiki 整理的配置列表，按风格和规模分类

**提问策略**

在问"我这个配置为什么不行"之前，先做好三件事：

1. **跑 `:checkhealth`**——把输出贴在问题里，别人看到这个就能排除一半的常见问题。
2. **看 `:messages`**——确认没有忽略启动时的错误。
3. **确认你重启了**——正在运行的 Neovim 不会因为文件改动就重新加载插件。

这些准备工作能让你在提问时得到一个有意义的回答。

## 联系

这是整本教程的最后一章。它不仅连接前面八章的内容，还提供了从学习到实践的桥梁。

- **第 00 章（前言）**给了配置文件的全景图，本章在此基础上填充了运行时数据流的细节。
- **第 01 章（配置入口）**解释了 `init.lua` 怎么加载 `config/` 和 `plugins/`，本章的架构图把各个文件的依赖关系可视化出来。
- **第 02 章（选项系统与键位映射）**打了快捷键和选项的基础，本章的 Python 编辑示例展示了这些基础在运行时怎么被触发。
- **第 03 章（包管理器）**讲了 `vim.pack.add` 的工作原理，本章的扩展指南展示了怎么用这个 API 加新插件。
- **第 04 章（插件系统）**暴露了 `plugins/init.lua` 的自动扫描机制，本章架构图里 `init.lua (调度中心)` 就是这个机制的体现。
- **第 05 章（Tree-sitter）**到**第 08 章（mini.nvim）**各自深入了一个或一组插件，本章的运行时数据流把这些独立章节串成了一条完整的时间线。

从 00 到 09，你经历了从"看到 init.lua 就头大"到"能理解整套配置怎么协同工作"的过程。现在你可以做三件事：

1. **改这配置**——调键位、换主题、加插件，让它更适合你的习惯。
2. **诊断问题**——遇到错误能定位原因，而不是重头配一遍。
3. **组合新功能**——理解每个零件的作用，知道该在哪加新的零件。

## 参考

- `:help lua-guide`——Neovim Lua 配置指南
- `:help news`——版本新功能介绍
- `:help vim.pack.add()`——包管理 API
- `:help LspAttach`——LSP 连接事件
- `:help lsp-extension`——LSP 协议扩展
- `:help checkhealth`——健康检查框架
- `:help messages`——消息历史
- `:help LspInfo`——LSP 状态查看
- [Neovim Wiki](https://github.com/neovim/neovim/wiki)
- [This Week in Neovim](https://this-week-in-neovim.org/)
- [Neovim Discourse](https://neovim.discourse.group/)

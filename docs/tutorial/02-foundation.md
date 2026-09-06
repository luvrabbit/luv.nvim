# 选项系统与键位映射

这一章讲一下 Neovim 配置的两个板块：选项（options）和键位映射（keymaps）。原生Neovim 配置其实就两件事。调编辑器的行为（选项），把常用操作绑到顺手的地方（键位映射）。

## vim.opt 体系

Neovim 继承了一套庞大的选项系统。从缩进宽度到颜色主题，几百个选项控制着编辑器的方方面面。在 Lua 配置里你有三个 API 可以读写这些选项。

**`vim.opt`** 是主力。它支持用 Lua 的原生类型赋值。布尔选项直接写 `true`/`false`，数值选项直接写数字，字符串选项直接写字符串。行为和 Vim 的 `:set` 完全一致：

```lua
vim.opt.number = true     -- :set number
vim.opt.tabstop = 2       -- :set tabstop=2
vim.opt.expandtab = true  -- :set expandtab
```

有些选项是复合类型，比如 `list` 选项的 `listchars`，`vim.opt` 也支持用 Lua 的 table 来赋值。

**`vim.o`** 是另一个选择。它只接受和返回字符串，更像 Vim 的 `:set` 传参方式：

```lua
vim.o.background = "dark"
```

**`vim.go`** 操作全局选项。全局选项对编辑器整体生效，局部选项可以针对不同窗口设不同值。`mapleader` 就是一个典型的全局选项。

```lua
vim.g.mapleader = " "
```

什么时候用哪个？我的经验是**优先用 `vim.opt`**。它最灵活、最 Lua 原生，也最容易读。只有需要给特定作用域设选项时才考虑另外两个。`vim.o` 偶尔有用（比如设 `background` 这种纯字符串选项），`vim.go` 很少需要主动用。

## options.lua 逐项解读

我的 `lua/config/options.lua` 是这样的，按功能分组来说。

### 缩进设置

```lua
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 0
vim.opt.expandtab = true
```

这四个选项一起决定按 Tab 时发生什么。`tabstop` 控制文件里一个 Tab 字符显示为几列。`softtabstop` 控制在编辑模式下按 Tab/退格时插入或删除的列数，你想让编辑手感像 Tab 宽度是 2，就设成 2。`shiftwidth` 控制自动缩进和 `>>`/`<<` 的缩进量。设成 `0` 时 Neovim 让它跟随 `tabstop`（也就是 2）。`expandtab` 为 `true` 时按 Tab 插入空格而非 Tab 字符。Python 社区要求用空格缩进，这主要是为了兼容 Python 的规范。

四个选项配合起来效果就是：Tab 键插入 2 个空格，一次退格删 2 个空格，自动缩进也是 2 个空格。

### 界面设置

```lua
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.colorcolumn = "80"
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.cmdheight = 2
vim.opt.showmode = false
vim.opt.scrolloff = 8
```

`number` 和 `relativenumber` 一起打开，左侧行号显示当前行的绝对行号，其他行显示相对当前行的距离。这对 `5j` 或 `3k` 这种相对跳转很友好。

`cursorline` 在当前行画一条高亮横线，方便定位光标位置。`colorcolumn` 在第 80 列画一条参考线，提醒代码不要超长。很多团队都用这个规范。

`splitbelow` 和 `splitright` 决定新窗口的打开方向。`:split` 默认在上方开新窗口，有了 `splitbelow` 会在下方开。`:vsplit` 默认在左侧，有了 `splitright` 会在右侧开。这两行在我的配置文件里出现了两次（一次在 UI 段，一次在 split 段），写法上其实是多余的，但不影响功能。

`cmdheight = 2` 把命令行区域设为两行高度。默认是一行，两行能多看一条历史消息，不至于一输命令就把提示信息盖掉。`showmode = false` 隐藏了 `-- INSERT --` 这种模式提示，你已经在状态栏上看到了，不必在命令行里再显示一次。

`scrolloff = 8` 保证光标在上下方向距窗口边缘至少 8 行，不会让光标贴到屏幕边缘才滚动。

有个地方值得一提：`termguicolors` 被注释掉了：

```lua
-- vim.opt.termguicolors = true
```

这意味着终端真彩色没有在这里启用。它可能在别处（比如 colorscheme 配置里）打开了，或者你的终端模拟器不支持真彩色。如果你用现代终端（iTerm2、Kitty、Windows Terminal 这些），可以取消注释试试。

### 搜索设置

```lua
vim.opt.incsearch = true
vim.opt.hlsearch = false
vim.opt.ignorecase = true
vim.opt.smartcase = true
```

`incsearch` 让你在输入搜索关键词的过程中就看到光标在文件中实时跳，不用按回车确认。

`hlsearch` 设为 `false` 表示搜索后不高亮匹配结果。有人喜欢搜索后满屏高亮确认匹配位置，有人觉得高亮碍眼。我选了后者。如果你想临时看看高亮，用 `*` 或 `#` 搜当前光标下的单词还是会短暂高亮的。

`ignorecase` 让搜索不区分大小写。`smartcase` 是对它的补充：如果你在搜索关键词里输入了大写字母，就自动切到大小写敏感。搜 `hello` 会匹配 `hello`、`Hello`、`HELLO`；搜 `Hello` 则只匹配 `Hello`。这两个搭配是多数人觉得最自然的搜索行为。

### 其他

```lua
vim.opt.autoread = true
vim.o.background = "dark"
```

`autoread` 让 Neovim 自动检测文件是否在外部被修改过并重新加载。你用 Git 切换分支后文件被改了，或者在编辑器外用其他命令覆盖了文件内容，不需要手动 `:e` 重新加载。

这里 `autoread` 也出现了两次（第 25 行和第 32 行），和 `splitbelow`/`splitright` 一样是冗余，不影响功能。

`background = "dark"` 用 `vim.o` 赋值，因为 `background` 选项期望字符串参数。它告诉 colorscheme 当前是深色背景，让主题自动适配。

## 键位映射原理

Neovim 的所有快捷键都是用 `vim.keymap.set` 注册的。完整签名是：

```lua
vim.keymap.set(mode, lhs, rhs, opts)
```

四个参数，分别对应：在什么模式下生效、按什么键、执行什么操作、外加一些行为修饰。

### mode（模式）

你可以传一个字符串或字符串列表，指定这个键位在哪些模式下生效。最常见的模式值：

| 模式  | 说明                         |
| ----- | ---------------------------- |
| `"n"` | Normal 模式                  |
| `"i"` | Insert 模式                  |
| `"v"` | Visual / Select 模式         |
| `"x"` | Visual 模式（不含 Select）   |
| `"t"` | Terminal 模式（Neovim 独有） |
| `"c"` | Command-line 模式            |
| `"o"` | Operator-pending 模式        |

想让同一个快捷键在多个模式下生效，传一个 table 就行：

```lua
vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>w<CR>", { silent = true })
```

### lhs（键序列）

左侧是你要按的键。普通字母直接写 `"a"`，组合键用尖括号包起来：

- `<C-s>`：Ctrl + s
- `<A-x>`：Alt + x
- `<S-Tab>`：Shift + Tab
- `<Leader>ff`：Leader 键 + f + f（Leader 键机制下一节细说）
- `<C-6>`：Ctrl + 6（键盘上实际是按 Ctrl + ^）
- `<C-_>`：发送 ASCII 码 31 的键，多数终端里按 Ctrl + / 会产生这个键码

### rhs（操作）

右侧有两种写法。**字符串形式**最常用：

```lua
vim.keymap.set("n", "<C-s>", "<Cmd>w<CR>", { silent = true })
```

`<Cmd>w<CR>` 的意思是：进入命令行模式、执行 `:w`、按回车。用 `<Cmd>` 而不是 `:` 的好处是不会触发模式切换，光标位置和命令行的状态都更干净。

**Lua 函数形式**适用于复杂逻辑：

```lua
vim.keymap.set("n", "<Leader>tt", function()
  -- 查找已有终端、切换或创建新终端
end, { desc = "toggle fullscreen terminal" })
```

函数体可以写任意 Lua 代码，条件判断、循环、调用其他函数都行。

### opts（选项）

最后一个参数是一个 table，控制映射的附加行为。

**`noremap = true`** 防止递归映射。假如你把 `a` 映射为 `b`，又把 `b` 映射为 `c`，如果 a 映射没有 `noremap`，按 `a` 会执行到 `c`（递归展开了）。这通常不是你期望的行为，所以几乎所有映射都该加 `noremap`。实际上 Neovim 默认 `vim.keymap.set` 的 `noremap` 就是 `true`，不必显式写出来，但习惯写 `noremap = true` 的人依然很多，因为早期版本需要，也因为这样更明确。

**`silent = true`** 抑制命令回显。按 `<C-s>` 时你不会在命令行看到 `:w` 被敲出来的过程。

**`desc = "文字说明"`** 给这个映射加一段描述。mini.clue 这类插件会读这些描述，在你按下某个键时显示可用的快捷键列表。给每个映射加 `desc` 是个好习惯。

**`buffer = ev.buf`** 把映射限定在特定缓冲区。这一般用在 LspAttach 自动命令中：

```lua
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition,
      { buffer = ev.buf, desc = "Goto definition" })
  end,
})
```

这意味着 `gd` 只在启用了 LSP 的缓冲区中有效，不会污染全局 Normal 模式。没有 LSP 的文件里 `gd` 不做任何事情，全局键位空间保持干净。

### 一个常见错误

`vim.keymap.set` 只接受四个参数：mode、lhs、rhs、opts。传五个不会报错，但多余的参数会被忽略。如果你看到：

```lua
vim.keymap.set({ "n" }, "<Leader>bb", "<C-6>", { silent = true }, { desc = "jump last buffer" })
```

最后一个 table 实际上不会生效，`desc` 不会被识别。正确写法是把 `desc` 和 `silent` 放同一个 table 里。不过在我这配置里，这个映射没有 `desc` 也不影响使用，只是 mini.clue 不会显示说明文字。

## Leader 键设计

```lua
vim.g.mapleader = " "
```

这行把 Leader 键设为空格。Leader 是 Vim 的一个命名空间机制，按 Leader 键再按其他键，不会和已有的快捷键冲突。

为什么选空格？三个原因。第一，空格在 Normal 模式下本来没有绑定操作，按下去什么都不做，适合做组合键的前缀。第二，空格键在键盘正中央，左右手大拇指都够得到。第三，有了空格前缀，你就有了一大片自定义快捷键空间。

我配置里形成了这样的命名约定：

| 前缀        | 含义             | 示例                          |
| ----------- | ---------------- | ----------------------------- |
| `<Leader>f` | 文件（file）操作 | `<Leader>ff` 搜索文件         |
| `<Leader>c` | 代码（code）操作 | `<Leader>ca` 代码操作         |
| `<Leader>t` | 终端（terminal） | `<Leader>tt` 全屏终端         |
| `<Leader>b` | 缓冲区（buffer） | `<Leader>bb` 跳转上一个缓冲区 |
| `<Leader>r` | 运行/重启        | `<Leader>rr` 重启 Neovim      |
| `<Leader>e` | 资源管理器       | `<Leader>e` 打开 oil          |

注意看 `keymaps.lua` 中还有一行：

```lua
vim.keymap.set({ "n" }, " ", "", { silent = true })
```

这行把空格本身映射为空操作。原因是当你快速轻按空格时，Neovim 不会进入等待后续按键的状态。空映射会让它立刻知道空格就是空格，不用等 `timeoutlen` 超时。这样按空格不会让你觉得"卡"。

我所有自定义映射都用 `<Leader>` 前缀，绝不覆盖 Neovim 内置快捷键。这是一个值得遵循的原则：内置的 `Ctrl` 组合键经过了几十年的打磨，不要轻易替换它们。

## keymaps.lua 分段解读

下面是我的 `lua/config/keymaps.lua`，从入口到尾部按功能段逐一解释。

### 退出 Insert 模式

```lua
vim.keymap.set({ "i", "c" }, "jk", "<Esc>", { desc = "Escape insert mode" })
```

在 Insert 模式和 Command-line 模式下，连续按 `j` 然后 `k` 会触发 Escape。很多 Vim 使用者觉得伸手去够 Esc 键有点远，`jk` 或者 `jj` 是常见的替代方案。`jk` 的好处是在英文输入里几乎不会自然出现这个组合，误触的概率极低。

### 撤销与重做

```lua
vim.keymap.set({ "n", "i" }, "<C-z>", "<Cmd>undo<CR>", { silent = true })
vim.keymap.set({ "n", "i" }, "<C-r>", "<Cmd>redo<CR>", { silent = true })
```

`<C-z>` 和 `<C-r>` 分别对应撤销和重做，和大多数图形编辑器的习惯一致。注意它们在 Insert 模式下也可用。你正在输入时发现上一步输错了，直接按 Ctrl+Z 撤销，不用先退出 Insert 模式。

### 保存

```lua
vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>w<CR>", { silent = true })
```

按 Ctrl+S 保存当前文件。在 Insert 模式下保存后不会退出 Insert 模式，因为用了 `<Cmd>` 而不是通过 Escape 触发。这个习惯来自其他编辑器，很多新用户会本能地按 Ctrl+S。

### 缓冲区跳转

```lua
vim.keymap.set({ "n" }, "<Leader>bb", "<C-6>", { silent = true }, { desc = "jump last buffer" })
```

`<C-6>` 是 Vim 内建的"跳转到上一个缓冲区"命令（也可以用 `<C-^>`）。绑定到 `<Leader>bb`，方便单手触发。在两个文件间来回切换是极高频操作，这个映射值得习惯。

### 诊断浮窗

```lua
vim.keymap.set("n", "gl", vim.diagnostic.open_float, { desc = "show line diagnostics" })
```

按 `gl` 在当前光标位置打开一个浮动窗口，显示该行的 LSP 诊断信息（错误和警告）。`vim.diagnostic.open_float` 是一个 Lua 函数，直接传函数引用作为 rhs，不需要用字符串命令包装。注意 `gl` 在 LSP 章节的配置里也会被设置，那里的优先级更高（因为用了 `buffer = ev.buf` 限定在 LSP 缓冲区中），两者不冲突。

### 重启 Neovim

```lua
vim.keymap.set("n", "<Leader>rr", "<Cmd>restart<CR>", { silent = true, desc = "restart Neovim" })
```

Neovim 0.12 新增的 `:restart` 命令可以优雅地重启编辑器。这在切换主题、修改启动项配置、或插件加载出问题时特别有用。按 `<Leader>rr` 就能重启，不用退出重开。

### 终端管理

终端部分是 keymaps.lua 中最复杂的一段。先从两个辅助函数看起：

```lua
local function find_term_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buftype == "terminal" then
      return buf
    end
  end
end

local function find_term_win(buf)
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == buf then
      return win
    end
  end
end
```

`find_term_buf` 遍历所有缓冲区，返回第一个类型为 `terminal` 的缓冲区 ID。`find_term_win` 遍历所有窗口，返回某个缓冲区所在的窗口 ID。如果终端窗口已经关闭但缓冲还在（这是 Neovim 的默认行为，关闭窗口不会销毁终端缓冲区），`find_term_win` 会返回 `nil`。这两个函数组合起来就能判断"有没有终端、是否可见"。

**`<C-_>`（底部终端）**

```lua
vim.keymap.set({ "n", "t" }, "<C-_>", function()
  local buf = find_term_buf()
  if buf then
    local win = find_term_win(buf)
    if win then
      vim.api.nvim_win_close(win, true)
    else
      vim.cmd("botright 12split | buffer " .. buf)
    end
  else
    vim.cmd("botright 12split | terminal")
  end
end, { silent = true, desc = "toggle bottom terminal" })
```

这是一个切换型映射。三个分支：

- 如果存在终端窗口，关闭它（隐藏终端）。
- 如果存在终端缓冲区但窗口已关闭，在底部重新打开一个 12 行高的分割窗口并加载那个缓冲区（恢复终端）。
- 如果没有任何终端缓冲区，创建一个新的终端窗口。

`<C-_>` 是怎么来的？在大多数终端模拟器中，按 Ctrl + / 会产生 ASCII 码 31，Neovim 把它识别为 `<C-_>`（Ctrl + 下划线）。所以这个映射的效果是：按 Ctrl + / 切换底部终端。

注意 mode 包含 `"t"`，这意味着终端模式下按 Ctrl + / 也会触发切换。不用担心和终端内部程序的按键冲突，进入终端模式后 Neovim 默认不拦截任何按键，但你一旦设了映射，Neovim 就会优先处理它。

**`<Leader>tt`（全屏终端）**

```lua
vim.keymap.set({ "n" }, "<Leader>tt", function()
  local buf = find_term_buf()
  if buf then
    local win = find_term_win(buf)
    if win then
      vim.api.nvim_win_close(win, true)
    else
      vim.cmd("tabnew | buffer " .. buf)
    end
  else
    vim.cmd("tabnew | terminal")
  end
end, { silent = true, desc = "toggle fullscreen terminal" })
```

逻辑和 `C-_` 一样，区别在于它用 `tabnew` 而不是 `botright 12split`，终端会在新标签页中全屏打开。适合需要专注终端的场景。

**`<Leader>tn`（新标签终端）**

```lua
vim.keymap.set({ "n", "t" }, "<Leader>tn", "<Cmd>tabnew | terminal<CR>", { desc = "new tab terminal" })
```

简单直接：在新标签页打开终端，不检查已有的终端缓冲区。适合同时开多个终端的场景。

### 标签页浏览

```lua
vim.keymap.set("n", "<C-h>", "gT", { desc = "previous tab" })
vim.keymap.set("n", "<C-l>", "gt", { desc = "next tab" })
```

Normal 模式下，Ctrl+H 和 Ctrl+L 用来切换上一个和下一个标签页。`gT` 和 `gt` 是 Vim 内建的标签页导航命令。注意这两个没有用 `<Cmd>` 包，直接传了字符串 `"gT"` 和 `"gt"`，相当于模拟按键，效果和实际按 `g`、`T` 一样。

### 终端模式双击 Esc

```lua
local esc_timer = nil
vim.keymap.set("t", "<Esc>", function()
  if esc_timer then
    esc_timer:close()
    esc_timer = nil
    vim.cmd("stopinsert")
  else
    esc_timer = vim.uv.new_timer()
    esc_timer:start(300, 0, function()
      esc_timer:close()
      esc_timer = nil
    end)
  end
end, { desc = "double Esc → exit terminal mode" })
```

终端模式下按键默认传给终端内部进程，包括 Esc。这意味着按一次 Esc 不会退出 Terminal 模式回到 Normal，而是把 Esc 字符发给终端。想退出终端模式需要用 `<C-\><C-n>`，但这组键比较难按。

这个映射实现了一个"双击 Esc"机制。检测逻辑用 `vim.uv.new_timer()`，Neovim 的 libuv 定时器接口。第一次按 Esc 时，启动一个 300 毫秒的定时器。如果在 300 毫秒内再按一次 Esc（定时器还没超时），`esc_timer` 不为 `nil`，执行 `stopinsert` 退出终端模式。如果 300 毫秒后没有第二次按下，定时器回调把 `esc_timer` 清空，状态重置。

这个模式利用了 `vim.uv`（Neovim 的 libuv 绑定）来做计时，不需要额外的 Lua 库。这是一种在 Neovim 里实现"双击检测"的标准方法。

## 联系

选项系统和键位映射是整个配置体系的地基。`options.lua` 和 `keymaps.lua` 是 Neovim 启动时最先加载的模块（紧随 `init.lua` 之后）。

在接下来的章节中，这些基础知识会反复出现：

- LSP 键位映射（第 06 章）会用 `{ buffer = ev.buf }` 模式，把 `gd`、`K`、`<Leader>rn` 这些映射限定在 LSP 缓冲区中。
- mini.clue 插件（第 07 章）会读你给每个映射写的 `desc` 属性，在你按下 `<Leader>` 后弹出提示菜单。
- 各个插件的配置文件里，选项和键位的概念同样适用，只不过是通过这些 API 配置插件定义的选项而非编辑器的内建选项。

我当前 keymaps.lua 里有个值得注意的细节：`gl` 映射在 keymaps.lua 和 nvim-lspconfig.lua 中各定义了一次，后者通过 `{ buffer = ev.buf }` 在 LSP 缓冲区中覆盖前者。如果你发现某个映射不生效，可以检查是不是被更强的限定条件覆盖了。

如果你加了新功能，记得遵循本地的命名约定，用 `<Leader>` 前缀，选有含义的系列名称，始终带 `desc` 说明。这是让你的配置在未来仍然可维护的好习惯。

## 参考

- `:help vim.keymap.set`：键位映射函数的完整文档
- `:help mapleader`：Leader 键的详细说明
- `:help vim.opt`：`vim.opt` API 文档
- `:help options`：所有内建选项的完整列表
- `:help 'tabstop'`：具体选项的帮助，把选项名用单引号括起来
- `:help LspAttach`：LspAttach 自动事件
- `:help vim.uv`：libuv 绑定相关文档

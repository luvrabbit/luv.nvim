# 03 — 包管理器

## 为什么需要包管理器

Neovim 本身只是一个编辑器核心。语法高亮、代码补全、文件搜索、Git 集成……这些功能都由插件提供。没有包管理器的话，你要手动做事：

```bash
# 手动克隆插件到正确的位置
git clone https://github.com/nvim-treesitter/nvim-treesitter \
  ~/.local/share/nvim12/site/pack/core/opt/nvim-treesitter

# 更新时要手动 git pull
cd ~/.local/share/nvim12/site/pack/core/opt/nvim-treesitter && git pull

# 卸载要手动删目录
rm -rf ~/.local/share/nvim12/site/pack/core/opt/nvim-treesitter
```

三五个插件还应付得来。一旦超过十个，版本冲突、依赖缺失、忘记更新……这些问题就来了。包管理器主要解决三个问题：

1. **声明式配置**：在配置文件中列出插件，自动处理安装和加载
2. **版本锁定**：记录每个插件在某次提交的版本，确保所有人用同一份代码
3. **按需加载**：只在实际需要时才加载插件，缩短启动时间

### 历史上的几个阶段

| 时代           | 代表        | 特点                                               |
| -------------- | ----------- | -------------------------------------------------- |
| Vimscript 时代 | vim-plug    | 第一个广泛使用的声明式管理器，配置语法是 Vimscript |
| Lua 先驱       | packer.nvim | 第一个用 Lua 写的主流管理器，支持懒加载和编译优化  |
| 现代主流       | lazy.nvim   | 自动懒加载、漂亮的 UI、Lua 配置、当前社区最流行    |
| Neovim 内置    | vim.pack    | Neovim 0.11+ 内置，零外部依赖                      |

### 为什么 nvim12 选择 vim.pack

原因很简单：

- **零外部依赖**：不需要用包管理器来安装包管理器。`vim.pack` 开箱即用
- **足够简单**：nvim12 一共只有 12 个左右的插件，不需要复杂懒加载
- **学习价值**：先理解内置机制，以后换 lazy.nvim 时能更清楚它在解决什么问题

如果你的插件超过 50 个，或者对启动时间极其敏感，lazy.nvim 是更好的选择。如果规模跟中型配置差不多，vim.pack 足够了。

## vim.pack 原理

vim.pack 的基础概念来自 `:help packages`。核心是 `packpath` 下的目录约定：

```
packpath/
└── pack/
    └── <包名>/
        ├── start/     # 启动时自动加载
        └── opt/       # 可选，需要手动 :packadd
```

`包名`可以取任意名字（比如 `core` 或 `plugins`），它只是一个命名空间，用来区分不同来源的插件。真正决定加载行为的是 `start/` 和 `opt/`：

- **`start/`**：Neovim 启动时会扫描这里的每一个目录，自动执行 `:packadd <目录名>`
- **`opt/`**：Neovim 启动时忽略这里。你需要显式调用 `:packadd <插件名>`，或者在 Lua 中调用 `vim.cmd.packadd("<插件名>")` 来加载

### vim.pack.add() 做了什么

`vim.pack.add()` 是 Neovim 0.11 引入的 Lua 函数。当你写下：

```lua
vim.pack.add({
  { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" },
})
```

它在幕后做三件事：

1. **克隆仓库**：把插件仓库 `git clone` 到 `packpath/pack/core/opt/<name>/`
2. **锁定版本**：在 `nvim-pack-lock.json` 中记录当前克隆的 commit hash
3. **注册加载**：如果插件在 `opt/` 目录，后续被用到时会自动 `:packadd`

打开 `nvim-pack-lock.json` 看看：

```json
{
  "plugins": {
    "tokyonight": {
      "rev": "d1fec285cb43ec36bbed3e42d7033b74f4327d35",
      "src": "https://github.com/folke/tokyonight.nvim"
    }
  }
}
```

当 `git diff nvim-pack-lock.json` 显示某个插件的 `rev` 变化时，说明它被更新了。

完整文档参考 `:help packages`、`:help packadd` 和 `:help vim.pack.add()`。

## nvim12 中的 vim.pack 实践

在 nvim12 配置里，每个插件文件都以 `vim.pack.add({...})` 开头。拿主题插件举例，`lua/plugins/colorscheme.lua` 是这样的：

```lua
vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
  { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" },
  { src = "https://github.com/ellisonleao/gruvbox.nvim", name = "gruvbox.nvim" },
})
```

第一次用 `nvim12` 启动时，vim.pack.add 会依次克隆这四个仓库到 `~/.local/share/nvim12/site/pack/core/opt/`。之后的启动是实时从本地加载，不再有网络操作。

插件的加载入口是 `lua/plugins/init.lua`：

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

它在做什么：扫描 `lua/plugins/` 目录下所有 `.lua` 文件（不包括自身），依次用 `require` 加载。每个被加载的文件会先执行 `vim.pack.add()` 确保插件已安装，然后执行该插件的配置代码。

所以添加一个新插件的流程很简单：

1. 在 `lua/plugins/` 下创建 `xxx.lua`
2. 第一行写 `vim.pack.add({ { src = "...", name = "xxx" } })`
3. 后续写配置代码
4. 重启 Neovim，插件自动安装并加载

### 查看实际安装目录

```bash
# 看看 nvim12 的所有插件装在哪
ls ~/.local/share/nvim12/site/pack/core/opt/

# 看看某个插件的版本
cd ~/.local/share/nvim12/site/pack/core/opt/tokyonight
git log --oneline -3
```

## 动手实践：手动管理插件

理解包管理器最好的办法是绕过它，亲手做一遍。下面手动安装一个插件，不用任何包管理器，直接用 `git clone` + `:packadd`。

```bash
# 1. 找到 nvim12 的 packpath（默认位置）
ls ~/.local/share/nvim12/site/pack/

# 2. 手动创建一个 opt 目录（如果还没有）
mkdir -p ~/.local/share/nvim12/site/pack/manual/opt

# 3. 手动克隆一个插件
git clone https://github.com/nvim-lua/plenary.nvim \
  ~/.local/share/nvim12/site/pack/manual/opt/plenary.nvim

# 4. 启动 nvim12，手动加载它
# 打开 Neovim，执行：
#   :packadd plenary.nvim
# 然后验证：
#   :lua print(vim.inspect(require("plenary")))
```

逐条看一下。

**第 2 步**：我创建了一个叫 `manual` 的包目录，下面再建 `opt/`。Neovim 不关心里面的包名叫什么，重要的是 `start/` 和 `opt/` 的区分。

**第 3 步**：`plenary.nvim` 是一个没有副作用的工具库，适合做实验。克隆完成后看看它的目录结构：

```bash
ls ~/.local/share/nvim12/site/pack/manual/opt/plenary.nvim/
```

**第 4 步**：因为 `plenary.nvim` 被放在了 `opt/`，Neovim 启动时不会自动加载它。所以你得在编辑器里执行 `:packadd plenary.nvim` 来手动加载。加载后可以用 `require("plenary")` 验证。

**关键实验**：把 `plenary.nvim` 从 `opt/` 移到 `start/`，观察它会不会自动加载：

```bash
# 创建 start 目录
mkdir -p ~/.local/share/nvim12/site/pack/manual/start

# 把插件从 opt 复制到 start（不是移动，方便对比）
cp -r ~/.local/share/nvim12/site/pack/manual/opt/plenary.nvim \
  ~/.local/share/nvim12/site/pack/manual/start/plenary.nvim

# 重启 nvim12，不执行 :packadd，直接测试
# :lua print(vim.inspect(require("plenary")))
```

如果这次不需要 `:packadd` 就能正常 require，说明 `start/` 和 `opt/` 的区别你已经理解了。

**理解这些的意义**：所有包管理器（vim-plug、packer.nvim、lazy.nvim）最终做的事情都一样：把插件放到正确的目录、处理加载时机。vim.pack 只是把这个过程用 Lua 声明式封装了一层。你手动做了一遍，就明白了它们全部的原理。

清理现场：

```bash
rm -rf ~/.local/share/nvim12/site/pack/manual
```

## 与 lazy.nvim 的对比

| 维度     | lazy.nvim                      | vim.pack              |
| -------- | ------------------------------ | --------------------- |
| 依赖     | 需要从 GitHub 安装             | 内置，零依赖          |
| 安装方式 | `:Lazy install`                | 自动，启动时安装      |
| 懒加载   | 内置（事件/按键/文件类型触发） | 需要手动配置          |
| 版本锁定 | `lazy-lock.json`               | `nvim-pack-lock.json` |
| 更新 UI  | 漂亮的终端界面                 | 无专属 UI             |
| 学习曲线 | 中等                           | 低                    |
| 适用规模 | 50+ 插件                       | 小到中型配置          |

我选 vim.pack 的原因主要是规模匹配：只有 12 个插件，启动速度本身不是瓶颈（都在 100ms 以内），也没有复杂的懒加载需求。如果需要懒加载（比如只在打开 Markdown 文件时才加载渲染插件），可以通过 `:packadd` + `autocmd` 组合实现：

```lua
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*.md",
  callback = function()
    vim.cmd.packadd("render-markdown.nvim")
    require("render-markdown").setup({})
  end,
})
```

如果你的配置扩展到 50 个以上插件，或者你觉得 300ms 的启动时间太长，那时切换 lazy.nvim 是合理的升级路径。

## 联系

vim.pack 装好插件之后，真正的配置工作才刚开始。下一章（第 04 章）会详细讲 `lua/plugins/init.lua` 的加载机制。它负责把每个插件文件调度到 Neovim 的启动流程中。

你刚刚看到 `vim.pack.add()` 安装的插件位于 `pack/core/opt/`。这些插件如何被加载和配置？回到 `lua/plugins/init.lua`，它的 `require("plugins.xxx")` 调用链就是这个问题的答案。

第 05 章（LSP 配置）会展示一个更完整的例子：`vim.pack.add()` 声明依赖 → `require` 加载插件 → `vim.lsp.enable()` 启用语言服务器，一条链路走到底。

## 参考

- `:help packages`：包目录结构完整文档
- `:help packadd`：手动加载 opt 插件的命令
- `:help packpath`：搜索路径变量
- `:help vim.pack.add()`：vim.pack API 文档
- [vim.pack 官方说明](https://neovim.io/doc/user/starting.html#packages)：Neovim 文档中的包管理章节

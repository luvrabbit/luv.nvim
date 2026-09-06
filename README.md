# nvim12

Personal Neovim configuration using `vim.pack` (built-in package manager), designed for Neovim 0.12+.

## Usage

```bash
nvim12
```

Or create a launcher script:

```bash
cat > ~/.local/bin/nvim12 << 'EOF'
#!/bin/sh
export NVIM_APPNAME=nvim12
exec nvim "$@"
EOF
chmod +x ~/.local/bin/nvim12
```

## 教程

想理解这套配置背后的原理？[Neovim 配置新手教程](docs/tutorial/00-preface.md) 以本配置为范例，从零讲解 Neovim 配置体系。

## Features

| Category | Description |
|---|---|
| **Package Manager** | `vim.pack.add` — Neovim built-in, no external dependency |
| **UI2** | Uses `vim._core.ui2` (Neovim 0.12+ new UI) |
| **Colorschemes** | everforest (soft, active), tokyonight, catppuccin, rose-pine, gruvbox |
| **Treesitter** | Automatic syntax highlighting on file open |
| **LSP** | pyright, lua_ls, clangd via mason + nvim-lspconfig |
| **Formatter** | conform.nvim — auto-format on save (stylua, isort, black) |
| **Fuzzy Finder** | fzf-lua with fzf-native (files, live grep, buffers) |
| **File Explorer** | oil.nvim — edit directory as a buffer |
| **Mini Plugins** | icons, surround, pairs, ai, jump2d, snippets, completion, keymap, sessions, statusline, cursorword, diff, cmdline, indentscope, hipatterns, starter, clue |
| **Markdown** | render-markdown.nvim — preview rendered markdown |
| **Cursor** | smear-cursor.nvim — smooth cursor animation |
| **Terminal** | `<C-_>` toggle bottom terminal, `<Leader>tt` toggle fullscreen terminal |

## Keymaps

| Key | Mode | Action |
|---|---|---|
| `jk` | i, c | Escape |
| `<Space>` | n | Leader key |
| `<C-z>` / `<C-r>` | n, i | Undo / Redo |
| `<C-s>` | n, i | Save file |
| `<C-_>` | n, t | Toggle bottom terminal |
| `<Leader>tt` | n | Toggle fullscreen terminal |
| `<Leader>tn` | n, t | New tab terminal |
| `<C-h>` / `<C-l>` | n, t | Previous / Next tab |
| `<Leader>bb` | n | Jump to last buffer |
| `<Leader>rr` | n | Restart Neovim |
| `<Leader>e` | n | Open Oil file explorer |
| `<C-h>` / `<C-l>` | oil buffer | Toggle hidden files / Next tab |
| `<Leader>ff` | n | FzfLua files |
| `<Leader>fg` | n | FzfLua live grep |
| `<Leader>fb` | n | FzfLua buffers |
| `<Leader>cf` | n, x | Format buffer |
| `<Leader>rn` | n | LSP rename |
| `<Leader>ca` | n | LSP code action |
| `<Leader>cd` | n | LSP diagnostic float |
| `gd` / `gD` / `gr` / `gi` / `gy` | n | LSP navigation |
| `K` | n | LSP hover |
| `gl` | n | Show line diagnostics |
| `[d` / `]d` | n | Previous / Next diagnostic |
| `<C-k>` | n | LSP signature help |

## LSP Servers

- Python: pyright
- Lua: lua_ls
- C/C++: clangd

Install missing servers via `:Mason`.

# Neovim

A modular and opinionated Neovim config.
It's using _lazy.nvim_, modern lsp configuration, autoformatting, automatic light/dark mode, and more.

## Features

- **Package Manager:** [lazy.nvim](https://github.com/folke/lazy.nvim).
- **LSP & Formatting:** Full LSP support with auto-formatting.
- **Nix/NixOS:** Treesitter, LSP, and formatting support for `*.nix` files.
- **Puppet:** Treesitter highlighting and indentation for `*.pp` files,
  two-space indents per the Puppet style guide. In `*.epp` templates the
  Puppet code is highlighted, and the rest as the file it renders
  (`vhost.conf.epp` as `conf`).
- **LaTeX:** Robust LaTeX support with [VimTeX](https://github.com/lervag/vimtex).
  Auto-compiles on save and opens your PDF viewer (Skim on macOS & Zathura on Linux).
- **Theme:** [Catppuccin](https://github.com/catppuccin/nvim) that automatically
  syncs with your system's Light/Dark mode.
- **File Management:** [Snacks.nvim](https://github.com/folke/snacks.nvim)
  Explorer for the visual tree structure.
  [Oil.nvim](https://github.com/stevearc/oil.nvim) for editing directories like buffers.
- **Fuzzy Finder:** [Snacks.nvim](https://github.com/folke/snacks.nvim)
  Picker for finding files, grep, and LSP symbols.
- **Git:** [LazyGit](https://github.com/jesseduffield/lazygit) integration,
  and [Fugitive](https://github.com/tpope/vim-fugitive).
- **Shell:** Prefers [NuShell](https://www.nushell.sh/) on Windows if available.
- **Remaps:** Ctrl+j & Ctrl+k mapped to Escape.
- **Dashboard:** `fortune | cowsay | lolcat` as the header, in plain Lua with no
  external programs. The cows (`cows/`, from cowsay) and fortunes (`fortunes/`,
  from fortune-mod) are vendored verbatim; drop in more files to add your own.

## Prerequisites

- [Neovim](https://neovim.io/) (has to be recent)
- [Nerd Font](https://www.nerdfonts.com/) (required for icons)
- [Ripgrep](https://github.com/BurntSushi/ripgrep) (required for live grepping)
- [Lazygit](https://github.com/jesseduffield/lazygit)
- **Skim** (macOS) or **Zathura** (Linux) for LaTeX preview.

## Installation

1.  **Clone this repo:**

    ```bash
    git clone https://github.com/lov3b/neovim ~/.config/nvim
    ```

2.  **Start Neovim:**
    Run `nvim`. The plugins will install themselves.

## Keymaps

**Files & Navigation**

- `<leader>ff` — Find files
- `<leader>fg` — Live Grep
- `<leader>fe` — Toggle Explorer
- `<leader>fd` / `<leader>fs` — Diagnostics / LSP symbols
- `<leader>fh` / `<leader>fk` — Help / Keymaps
- `<leader>fu` — Undo history
- `<leader>fR` — Resume last picker
- `<leader>fl` — LSP servers and where they come from
- `<leader>-` — Edit directory
- `<leader>bp` / `<leader>bn` — Previous/Next buffer

**Coding & LSP**

- `gd` — Go to Definition
- `gr` — Go to References
- `K` — Hover documentation
- `<leader>rn` — Rename a variable with the LSP
- `<leader>F` — Manual Format
- `]r` / `[r` — Next/previous reference to the symbol under the cursor
- `ii` / `ai` — Inner/full indent scope textobject, `[i` / `]i` jump to its edges

**Toggles**

- `<leader>uf` — Format on save
- `<leader>uh` — Inlay hints
- `<leader>ud` — Diagnostics
- `<leader>uw` — Line wrap
- `<leader>uW` — Reference highlighting

Nix files use `nil` for LSP and `nixfmt` for formatting.

**Git**

- `<leader>gg` — Open Lazygit (Floating)
- `<leader>gs` — Git Status (Snacks picker)

**LaTeX**

- Just save the file (`:w`) to trigger compilation.

**Dashboard**

- `m` — New fortune and cow
- `:FortuneCategories` — Choose the fortune categories (`off/` are the offensive ones)
- `:CowsayCows` — Choose the cows

## Development

- **Test:** `nvim --clean --headless -l tests/fun_test.lua`
- **Format:** `stylua .`, checked with `stylua --check .`

## Remap caps and control (recommended)

### macOS

**Remap:**

```bash
hidutil property --set '{
  "UserKeyMapping": [
    {
      "HIDKeyboardModifierMappingSrc": 0x700000039,
      "HIDKeyboardModifierMappingDst": 0x7000000E0
    },
    {
      "HIDKeyboardModifierMappingSrc": 0x7000000E0,
      "HIDKeyboardModifierMappingDst": 0x700000039
    }
  ]
}'
```

**Reset:**

```bash
hidutil property --set '{"UserKeyMapping":[]}'
```

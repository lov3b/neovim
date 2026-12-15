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
- **MDX:** Treesitter highlighting, LSP, and formatting for `*.mdx` files, the
  Markdown with components that Astro uses. The language server runs on the
  project's own TypeScript, version 6 or older, so it starts only after
  `npm install`.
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

- [Neovim](https://neovim.io/) 0.12 or newer
- [Nerd Font](https://www.nerdfonts.com/) (required for icons)
- [Ripgrep](https://github.com/BurntSushi/ripgrep) (required for live grepping)
- [Lazygit](https://github.com/jesseduffield/lazygit)
- **Skim** (macOS) or **Zathura** (Linux) for LaTeX preview.
- The language servers, formatters and debuggers: see [Tools](#tools).

## Tools

Every language server, formatter and debugger is looked up on `PATH` first.
Mason installs only what is missing, and removes its own copy once the system
provides one. So the commands below install what each distribution packages
in a good version, and Mason fills in the rest on the first start. For that
Mason needs `curl`, `unzip`, `npm`, Python's `venv` and a JDK, which the
commands include. The second command in each block is LaTeX — TeX Live,
`latexmk` and Zathura — and is large.

Checked against Arch, Debian 13, Ubuntu 26.04, Fedora 45, Alpine 3.25 and
nixpkgs-unstable in December 2026.

Rust is not in the lists: `rust-analyzer` and `rustfmt` come with the
toolchain. Install Rust with [rustup](https://rustup.rs), whose default
profile includes `rustfmt`, then `rustup component add rust-analyzer`.

### Arch

```sh
sudo pacman -S --needed neovim git curl unzip base-devel ripgrep fd lazygit tree-sitter-cli \
  nodejs npm python jdk-openjdk \
  clang typescript-language-server ty ruff bash-language-server lua-language-server \
  texlab tinymist stylua prettier shfmt ktlint typstyle python-debugpy

sudo pacman -S --needed texlive-basic texlive-latex texlive-latexrecommended \
  texlive-latexextra texlive-fontsrecommended texlive-binextra \
  perl-yaml-tiny perl-file-homedir zathura zathura-pdf-mupdf
```

`perl-yaml-tiny` and `perl-file-homedir` are optional dependencies of
`texlive-binextra`, but its `latexindent` does not run without them.

### Debian and Ubuntu

Debian 13 ships Neovim 0.10 and Ubuntu 26.04 ships 0.11, so Neovim comes from
its release instead:

```sh
arch=$(uname -m | sed s/aarch64/arm64/)
curl -fL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz" | sudo tar -xz -C /opt
sudo ln -sf "/opt/nvim-linux-$arch/bin/nvim" /usr/local/bin/nvim
```

```sh
sudo apt install git curl unzip build-essential ripgrep fd-find lazygit \
  nodejs npm python3-venv default-jdk-headless \
  clangd clang-format shfmt python3-debugpy

sudo apt install texlive-latex-extra latexmk zathura
```

Leave out apt's `tree-sitter-cli`: it is older than the 0.26.1 that
nvim-treesitter needs, and Mason installs a current one only when none is on
`PATH`.

### Fedora

```sh
sudo dnf install neovim git curl unzip gcc make ripgrep fd-find lazygit tree-sitter-cli \
  nodejs-npm python3 java-25-openjdk-devel \
  clang-tools-extra ty ruff nodejs-bash-language-server

sudo dnf install texlive-scheme-medium latexmk zathura zathura-pdf-mupdf
```

### Alpine

```sh
doas apk add neovim git curl unzip tar gzip build-base ripgrep fd lazygit tree-sitter-cli \
  nodejs npm python3 openjdk21-jdk \
  clang-extra-tools nil jdtls ruff lua-language-server prettier stylua shfmt

doas apk add texlive texlive-binextra zathura zathura-pdf-mupdf
```

Mason has only glibc builds of `codelldb` and `latexindent`, which do not run
on Alpine's musl: there is no C, C++ or Rust debugger, and `latexindent` comes
from `texlive-binextra`.

### Nix

```sh
nix profile add nixpkgs#{neovim,git,curl,gnutar,gcc,ripgrep,fd,lazygit,tree-sitter} \
  nixpkgs#{clang-tools,nil,nixfmt,typescript-language-server,jdt-language-server} \
  nixpkgs#{kotlin-language-server,ty,ruff,bash-language-server,lua-language-server} \
  nixpkgs#{mdx-language-server,texlab,tinymist,stylua,prettier,shfmt,ktlint} \
  nixpkgs#{google-java-format,typstyle} \
  nixpkgs#{python3Packages.debugpy,vscode-extensions.vadimcn.vscode-lldb.adapter}

nix profile add nixpkgs#{texliveMedium,zathura}
```

nixpkgs has everything, so Mason has nothing left to install — which matters
on NixOS, where Mason's prebuilt binaries do not run. On NixOS the same names
go in `environment.systemPackages`.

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

Nix files use `nil` for LSP and `nixfmt` for formatting. Mason installs
neither, and of the distributions above only Alpine packages `nil`; elsewhere
`nix profile add nixpkgs#{nil,nixfmt}`.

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

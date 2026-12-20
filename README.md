# nvim

My Neovim config, built on [LazyVim](https://lazyvim.org). It runs on Linux and macOS, and it is also the editor in [hyprforge](https://github.com/Ramen96/hyprforge).

- **Colours follow the terminal.** The `ghostty` colorscheme asks the terminal for its palette and builds the theme from it, with a transparent background. Change your Ghostty theme and Neovim follows, locally or over SSH.
- **Languages:** Python, Rust, C/C++, CMake, TypeScript, Tailwind, Angular, Docker, CSS and C#.
- **AI:** Claude Code in a split and the Avante chat sidebar, both using your Claude Code login (see below).
- **Images and PDFs** open inside Neovim.

---

## Install

Neovim 0.12 or newer is needed (the terminal colour query uses `nvim_ui_send`). Both installers install it.

**Linux (Arch, CachyOS and other Arch-based systems):**

```bash
curl -fsSL https://raw.githubusercontent.com/Ramen96/nvim/main/install-linux.sh | bash
```

**macOS (needs [Homebrew](https://brew.sh)):**

```bash
curl -fsSL https://raw.githubusercontent.com/Ramen96/nvim/main/install-macos.sh | bash
```

The installer shows what it will do and asks before changing anything. It:

1. Installs the packages the plugins need, with pacman or Homebrew, skipping what you already have.
2. Installs rust-analyzer: as a rustup component if you use rustup, otherwise as a package.
3. Installs Claude Code and the Avante bridge into `~/.local/bin`, if they're missing.
4. Clones this repo into `~/.config/nvim`. An existing config is moved to `~/.config/nvim.bak-<date>` first, and an existing clone of this repo is updated instead.
5. Installs the plugins at the versions pinned in `lazy-lock.json`.

The first time you open `nvim`, Mason installs the language servers and Tree-sitter builds its parsers, which takes a minute.

| Setting | What it does |
|---------|--------------|
| `NVIM_YES=1` | Don't ask before installing |
| `NVIM_NO_AI=1` | Skip Claude Code and the Avante bridge |
| `NVIM_REPO=<url>` | Clone from another URL, for a fork |

For example: `curl -fsSL …/install-linux.sh | NVIM_NO_AI=1 bash`.

### Updating

```bash
git -C ~/.config/nvim pull
```

Then run `:Lazy restore` in Neovim to move the plugins to the versions in `lazy-lock.json`. Running the installer again does the same, plus any new packages.

### With hyprforge

hyprforge includes this repo as a git submodule at `.config/nvim`, so it is installed along with the rest of hyprforge. In that case the installer leaves `~/.config/nvim` alone: hyprforge decides which version is checked out.

---

## What gets installed

| | Linux (pacman) | macOS (Homebrew) |
|---|---|---|
| Editor | `neovim` | `neovim` |
| Search, git UI, parsers | `ripgrep` `fd` `lazygit` `tree-sitter-cli` | `ripgrep` `fd` `lazygit` `tree-sitter-cli` |
| Build and download tools | `git` `curl` `unzip` `tar` `gzip` `gcc` `make` | from the Command Line Tools |
| Language servers (via Mason) | `nodejs` `npm` `python` | `node` (python3 from the Command Line Tools) |
| C/C++ | `clang` (clangd) `cmake` | `cmake` (clangd comes from Mason) |
| Rust | `rust-analyzer` | `rust-analyzer` |
| Images and PDFs | `imagemagick` `ghostscript` | `imagemagick` `ghostscript` |
| Clipboard | `wl-clipboard` | built in |

C# is set up for `roslyn_ls`, which isn't in Mason's main registry and needs the .NET SDK, so the installers don't add it.

---

## AI Plugins

---

Two AI plugins are enabled as LazyVim extras in `lua/config/lazy.lua`, with adjustments in `lua/plugins/ai.lua`. Both run on the installed **Claude Code** (`claude`) and its login, so no API key is needed.

### Claude Code — `claudecode.nvim` (`<leader>a`)

Runs Claude Code in a split next to your code. Claude sees your open file and selection, and its proposed edits open as diffs you accept or reject.

| Shortcut | Mode | Action |
|----------|------|--------|
| `<leader>ac` | normal | Toggle Claude Code split |
| `<leader>af` | normal | Focus Claude Code |
| `<leader>ar` | normal | Resume a previous session (pick from list) |
| `<leader>aC` | normal | Continue the most recent session |
| `<leader>ab` | normal | Add current file to the conversation |
| `<leader>as` | visual | Send selection to Claude |
| `<leader>as` | file explorer | Add the file under the cursor |
| `<leader>aa` | normal | Accept Claude's proposed diff |
| `<leader>ad` | normal | Reject Claude's proposed diff |

### Avante — `avante.nvim` (`<leader>v`)

A Cursor-style chat sidebar. It drives Claude Code through ACP and **asks permission** before editing files or running commands (`ACP_PERMISSION_MODE = "default"` in `lua/plugins/ai.lua`). Its shortcuts are moved from `<leader>a` to `<leader>v` so they don't clash with Claude Code.

| Shortcut | Mode | Action |
|----------|------|--------|
| `<leader>va` | normal / visual | Ask Avante (about the selection, in visual mode) |
| `<leader>vc` | normal | Chat with Avante |
| `<leader>ve` | visual | Edit the selection with Avante |
| `<leader>vt` | normal | Toggle the sidebar |
| `<leader>vf` | normal | Focus the sidebar |
| `<leader>vn` | normal | New chat |
| `<leader>vh` | normal | Chat history |
| `<leader>vm` | normal | Select model |
| `<leader>vp` | normal | Switch provider |
| `<leader>vr` | normal | Refresh |
| `<leader>vs` | normal | Stop the current request |

### Setup Notes

1. **Claude Code:** the installers add it with Claude's own installer (`curl -fsSL https://claude.ai/install.sh | bash`). Log in once by running `claude`.
2. **Avante bridge:** `claude-agent-acp`, which lets Avante talk to Claude Code. The installers put it in `~/.local/bin`; by hand: `npm install -g --prefix ~/.local @agentclientprotocol/claude-agent-acp` (it was renamed from `@zed-industries/claude-agent-acp`, which no longer gets updates).
3. **Avante build:** uses `bash build.sh` to download prebuilt libraries, because building from source (`make`) needs a recent Rust toolchain.
4. **Extra dependencies:** current Avante needs `plenary.nvim`, `mega.cmdparse` and `mega.logging`; they're listed in `lua/plugins/ai.lua` since LazyVim's extra doesn't include them yet.

> Press `<leader>a` or `<leader>v` and wait a moment to see these shortcuts in the which-key popup.

---

## Images

---

`lua/plugins/image.lua` enables the snacks.nvim image viewer: opening a `.png`, `.jpg`, `.gif`, `.webp`, `.heic`, etc. shows the image (Ghostty supports it natively). Needs ImageMagick; PDFs also need Ghostscript. Both installers include them.

#!/usr/bin/env bash
# Installs this Neovim config on Arch Linux and Arch-based systems (CachyOS, EndeavourOS, ...):
# the packages its plugins need, Claude Code for the AI plugins, the config itself in
# ~/.config/nvim, and the plugins pinned in lazy-lock.json.
#
#   curl -fsSL https://raw.githubusercontent.com/Ramen96/nvim/main/install-linux.sh | bash
#
# Environment:
#   NVIM_YES=1     don't ask before installing
#   NVIM_NO_AI=1   skip Claude Code and the Avante bridge
#   NVIM_REPO=url  clone from another URL (a fork)

set -euo pipefail

REPO="${NVIM_REPO:-https://github.com/Ramen96/nvim.git}"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

PACKAGES=(
    neovim git curl unzip tar gzip gcc make   # Neovim, and what lazy.nvim and Mason download and build with
    ripgrep fd lazygit tree-sitter-cli        # search, git UI, Tree-sitter parsers
    nodejs npm python                         # Mason's language servers (TypeScript, Tailwind, Pyright, ...)
    clang cmake                               # C/C++: clangd, and CMake projects
    imagemagick ghostscript                   # images and PDFs inside Neovim
    wl-clipboard                              # the system clipboard on Wayland
)

bold=$'\e[1m' red=$'\e[31m' green=$'\e[32m' yellow=$'\e[33m' reset=$'\e[0m'
say()  { printf '%s==>%s %s\n' "$bold" "$reset" "$*"; }
ok()   { printf '  %s✓%s %s\n' "$green" "$reset" "$*"; }
warn() { printf '  %s!%s %s\n' "$yellow" "$reset" "$*"; }
die()  { printf '%serror:%s %s\n' "$red" "$reset" "$*" >&2; exit 1; }

# "owner/name" of a git URL (https or ssh, with or without .git), to compare clones of the same repo
repo_id() { sed -E 's#\.git$##; s#/$##; s#^.*[:/]([^/]+/[^/]+)$#\1#' <<<"$1" | tr '[:upper:]' '[:lower:]'; }

# ---- checks ----------------------------------------------------------------
[[ $(uname -s) == Linux ]] || die "This is the Linux installer. On a Mac use install-macos.sh."
command -v pacman >/dev/null || die "pacman not found: this installer is for Arch and Arch-based systems."
[[ $EUID -ne 0 ]] || die "Run this as your own user, not root (it asks for sudo when it needs it)."

# rust-analyzer: rustup provides it as a component, otherwise it's a package
rust_from_rustup=false
if pacman -Q rustup &>/dev/null; then
    rust_from_rustup=true
elif ! command -v rust-analyzer >/dev/null; then
    PACKAGES+=(rust-analyzer)
fi

missing=()
for pkg in "${PACKAGES[@]}"; do
    pacman -Q "$pkg" &>/dev/null || missing+=("$pkg")
done

ai=true
[[ -n ${NVIM_NO_AI:-} ]] && ai=false

# ---- plan --------------------------------------------------------------------
say "This will:"
if ((${#missing[@]})); then
    echo "  - install with pacman: ${missing[*]}"
else
    echo "  - install nothing with pacman (everything is already there)"
fi
$rust_from_rustup && echo "  - add the rust-analyzer component with rustup"
if $ai; then
    command -v claude >/dev/null || echo "  - install Claude Code (claude.ai/install.sh) into ~/.local/bin"
    command -v claude-agent-acp >/dev/null || echo "  - install the Avante bridge (claude-agent-acp) into ~/.local with npm"
fi
superproject=$(git -C "$CONFIG" rev-parse --show-superproject-working-tree 2>/dev/null || true)
if [[ -n $superproject ]]; then
    echo "  - leave the config in $CONFIG as it is (it's part of $superproject)"
elif [[ $(repo_id "$(git -C "$CONFIG" remote get-url origin 2>/dev/null)") == "$(repo_id "$REPO")" ]]; then
    echo "  - update the config in $CONFIG (git pull)"
elif [[ -e $CONFIG || -L $CONFIG ]]; then
    echo "  - move the config in $CONFIG aside to $CONFIG.bak-<date>, then clone this one there"
else
    echo "  - clone the config into $CONFIG"
fi
echo "  - install the plugins pinned in lazy-lock.json"

if [[ -z ${NVIM_YES:-} ]]; then
    exec 3</dev/tty || die "No terminal to ask on. Set NVIM_YES=1 to run without asking."
    printf '\nContinue? [y/N] '
    read -r answer <&3
    [[ $answer == [yY]* ]] || { echo "Nothing changed."; exit 0; }
fi

# ---- packages ----------------------------------------------------------------
if ((${#missing[@]})); then
    say "Installing packages"
    sudo pacman -S --needed --noconfirm "${missing[@]}"
fi
if $rust_from_rustup; then
    if rustup component add rust-analyzer &>/dev/null; then
        ok "rust-analyzer (rustup)"
    else
        warn "rustup has no default toolchain yet: run 'rustup default stable', then 'rustup component add rust-analyzer'"
    fi
fi

# ---- AI tools ----------------------------------------------------------------
if $ai; then
    say "AI tools"
    if command -v claude >/dev/null; then
        ok "Claude Code already installed"
    else
        curl -fsSL https://claude.ai/install.sh | bash
    fi
    if command -v claude-agent-acp >/dev/null; then
        ok "Avante bridge already installed"
    else
        npm install -g --silent --prefix "$HOME/.local" @agentclientprotocol/claude-agent-acp
        ok "Avante bridge installed into ~/.local/bin"
    fi
fi

# ---- the config --------------------------------------------------------------
say "Config"
if [[ -n $superproject ]]; then
    # A submodule of another repo (hyprforge): that repo decides which version is checked out
    ok "$CONFIG is part of $superproject; leaving it as it is"
elif [[ $(repo_id "$(git -C "$CONFIG" remote get-url origin 2>/dev/null)") == "$(repo_id "$REPO")" ]]; then
    if git -C "$CONFIG" pull --ff-only --quiet; then
        ok "Updated $CONFIG"
    else
        warn "Couldn't fast-forward $CONFIG (local changes?); left it as it is"
    fi
else
    if [[ -e $CONFIG || -L $CONFIG ]]; then
        backup="$CONFIG.bak-$(date +%Y%m%d-%H%M%S)"
        mv "$CONFIG" "$backup"
        ok "Moved your old config to $backup"
    fi
    mkdir -p "$(dirname "$CONFIG")"
    git clone --quiet "$REPO" "$CONFIG"
    ok "Cloned into $CONFIG"
fi

# ---- plugins -----------------------------------------------------------------
say "Installing plugins (this takes a minute)"
if nvim --headless "+Lazy! restore" +qa &>/dev/null; then
    ok "Plugins installed"
else
    warn "Plugin install reported a problem: open nvim and run :Lazy to see it"
fi

# ---- done --------------------------------------------------------------------
echo
say "Done. Open nvim: Mason installs the language servers on the first start."
if $ai; then
    case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) warn "$HOME/.local/bin isn't on your shell's PATH (Neovim finds it anyway). To run 'claude' in a terminal:"
       echo "      fish: fish_add_path ~/.local/bin     bash/zsh: export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
    esac
    echo "  Log in to Claude Code once by running: claude"
fi
exit 0

#!/usr/bin/env bash
# Set up this machine from the dotfiles repo. macOS or Linux Mint / Ubuntu.
#
#   ./install.sh           Install packages, then link the config files.
#   ./install.sh --links   Link the config files only (fast; use after a git pull that adds a file).
#
# Safe to run again: it installs only what is missing and leaves correct links as they are.
#
# Steps:
#   1. Linux: apt base packages (zsh, compilers, curl) and the Nerd Font.
#   2. Homebrew, if it is missing. Then `brew bundle` with ./Brewfile.
#   3. Tools with their own installers: uv, Claude Code.
#   4. Links from $HOME to the files in this repo (see "Links" below).
#   5. Linux: make zsh the login shell.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0
LINKS_ONLY=0
if [[ "${1:-}" == "--links" ]]; then
  LINKS_ONLY=1
fi

# Print a blue step header.
step() {
  printf '\n\033[1;34m==> %s\033[0m\n' "$*"
}

# Print a yellow warning to stderr.
warn() {
  printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2
}

# Return true if a command exists.
has() {
  command -v "$1" >/dev/null 2>&1
}

# With SUDO_ASKPASS set, sudo gets the password from that program (`sudo -A`).
# This lets install.sh run with no terminal, for example over `ssh host cmd`.
# The Homebrew installer reads SUDO_ASKPASS too.
sudo() {
  if [[ -n "${SUDO_ASKPASS:-}" ]]; then
    command sudo -A "$@"
  else
    command sudo "$@"
  fi
}

# zsh and bash load shell/*.sh from ~/dotfiles. A clone in another place does not work.
if [[ "$DOTFILES" != "$HOME/dotfiles" ]]; then
  echo "error: clone this repo to ~/dotfiles (it is at $DOTFILES)" >&2
  exit 1
fi

case "$OSTYPE" in
  darwin*)
    OS=mac
    ;;
  linux*)
    OS=linux
    ;;
  *)
    echo "error: unsupported OS: $OSTYPE" >&2
    exit 1
    ;;
esac

# ---------------------------------------------------------------------------
# 1. Linux base packages
# ---------------------------------------------------------------------------
linux_base() {
  if ! has apt-get; then
    echo "error: this script supports apt-based Linux only (Mint, Ubuntu, Debian)" >&2
    exit 1
  fi

  step "apt: base packages (needs sudo)"
  # build-essential, procps, curl, file, git: required by Homebrew. zsh: the login shell.
  sudo apt-get update -qq
  # vim: EDITOR is vim, and Mint has only vim.tiny (`vi`).
  sudo apt-get install -y -qq build-essential procps curl file git zsh unzip fontconfig vim

  local fontdir="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
  if [[ ! -d "$fontdir" ]]; then
    step "Font: JetBrainsMono Nerd Font (icons in the prompt and in eza)"
    mkdir -p "$fontdir"
    curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
      | tar -xJ -C "$fontdir"
    fc-cache -f "$fontdir" >/dev/null
  fi
}

# ---------------------------------------------------------------------------
# 2. Homebrew and the Brewfile
# ---------------------------------------------------------------------------
brew_packages() {
  local prefix=/opt/homebrew
  if [[ $OS == linux ]]; then
    prefix=/home/linuxbrew/.linuxbrew
  fi

  if [[ ! -x "$prefix/bin/brew" ]]; then
    step "Homebrew: install"
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$("$prefix/bin/brew" shellenv)"

  # Homebrew 7 loads formulae from a third-party tap only after `brew trust`.
  # Trust the taps that the Brewfile uses on this OS.
  local taps
  taps="$(brew bundle list --taps --file="$DOTFILES/Brewfile")"
  if [[ -n "$taps" ]]; then
    # shellcheck disable=SC2086  # one argument for each tap
    brew trust --tap $taps >/dev/null
  fi

  step "Homebrew: brew bundle (installs only what is missing)"
  if ! brew bundle --no-upgrade --file="$DOTFILES/Brewfile"; then
    warn "brew bundle could not install some packages. See the output above."
  fi

  mkdir -p "$HOME/.nvm"   # nvm from Homebrew needs this folder
}

# ---------------------------------------------------------------------------
# 3. Tools with their own installers (they go to ~/.local/bin)
# ---------------------------------------------------------------------------
other_tools() {
  if ! has uv && [[ ! -x "$HOME/.local/bin/uv" ]]; then
    step "uv: install"
    # UV_NO_MODIFY_PATH: do not edit the shell files. env.sh already has ~/.local/bin.
    curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
  fi
  if ! has claude && [[ ! -x "$HOME/.local/bin/claude" ]]; then
    step "Claude Code: install"
    curl -fsSL https://claude.ai/install.sh | bash
  fi
}

# tmux plugin manager, then the plugins listed in ~/.tmux.conf.
# Runs after the links, because it reads the plugin list from ~/.tmux.conf.
tmux_plugins() {
  local tpm="$HOME/.tmux/plugins/tpm"
  if [[ ! -d "$tpm" ]]; then
    step "tmux plugins: install"
    git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
    TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/" "$tpm/bin/install_plugins" \
      || warn "tmux plugins did not install. In tmux, push prefix + I."
  fi
}

# ---------------------------------------------------------------------------
# 4. Links
# Each package folder holds files at the same path they have under $HOME.
# Example: git/.config/git/ignore -> ~/.config/git/ignore
# Not linked: shell/ (zsh and bash load it from the repo) and starship/ (found by $STARSHIP_CONFIG).
# ghostty/ holds three packages: common (both machines), mac and linux (one config.ghostty each).
# ---------------------------------------------------------------------------
PACKAGES=(zsh bash git tmux nvim vim yazi gh ghostty/common "ghostty/$OS")
if [[ $OS == linux ]]; then
  PACKAGES+=(profile)   # ~/.profile for the graphical login (macOS does not use it)
fi

# Folders linked as one link, not file by file. A file that the app (or you)
# adds in the folder goes into the repo at once. Paths are relative to $HOME.
LINK_DIRS=(.config/nvim)

link() {
  local src="$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"
    mv "$dst" "$BACKUP/${dst#$HOME/}"
    echo "backup  ~/${dst#$HOME/}"
    BACKED_UP=1
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked  ~/${dst#$HOME/}"
}

link_all() {
  step "Links: ${PACKAGES[*]}"
  local pkg src dir
  local -a prune
  for pkg in "${PACKAGES[@]}"; do
    # Folders in LINK_DIRS: link the whole folder, and skip the files in it.
    prune=()
    for dir in "${LINK_DIRS[@]}"; do
      if [[ -d "$DOTFILES/$pkg/$dir" ]]; then
        link "$DOTFILES/$pkg/$dir" "$HOME/$dir"
        prune+=(-path "$DOTFILES/$pkg/$dir" -prune -o)
      fi
    done

    # All other files: one link for each file.
    # ${prune[@]+...}: an empty array is an error in bash 3.2 (macOS /bin/bash) with set -u.
    while IFS= read -r -d '' src; do
      link "$src" "$HOME/${src#"$DOTFILES/$pkg/"}"
    done < <(find "$DOTFILES/$pkg" ${prune[@]+"${prune[@]}"} \
               -type f ! -name .DS_Store ! -name '*.sw[po]' ! -name '*~' -print0)
  done
  if (( BACKED_UP )); then
    echo "Old files: $BACKUP"
  fi
}

# ---------------------------------------------------------------------------
# 5. Login shell (Linux; macOS already uses zsh)
# ---------------------------------------------------------------------------
login_shell() {
  local zsh_path=/usr/bin/zsh current
  current="$(getent passwd "$USER" | cut -d: -f7)"
  if [[ "$current" != "$zsh_path" ]]; then
    step "Login shell: $current -> $zsh_path (asks for your password)"
    if ! chsh -s "$zsh_path"; then
      warn "chsh failed. Run: chsh -s $zsh_path"
    fi
  fi
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
if (( ! LINKS_ONLY )); then
  if [[ $OS == linux ]]; then
    linux_base
  fi
  brew_packages
  other_tools
fi

link_all

if (( ! LINKS_ONLY )); then
  tmux_plugins
  if [[ $OS == linux ]]; then
    login_shell
  fi
fi

# An installer can add lines to a linked shell file. Show it, so it does not go into git by accident.
if [[ -n "$(git -C "$DOTFILES" status --porcelain)" ]]; then
  warn "files in ~/dotfiles changed. Check them with: git -C ~/dotfiles diff"
fi

step "Done. Open a new terminal (or run: exec zsh)."

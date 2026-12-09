#!/usr/bin/env bash
# Link the files in this repo to their places in $HOME.
# Safe to run again: a correct link is left as it is. A real file in the way
# is moved to ~/.dotfiles-backup/<time>/ before the link is made.
#
# To add a new file: copy it into this repo, add one `link` line below, run ./install.sh.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$DOTFILES/$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "ok      $dst"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    echo "backup  $dst -> $BACKUP/"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked  $dst"
}

# --- All machines -----------------------------------------------------------
link zsh/zshrc                 "$HOME/.zshrc"
link git/gitconfig             "$HOME/.gitconfig"
link git/ignore                "$HOME/.config/git/ignore"
link starship/starship.toml    "$HOME/.config/starship.toml"

# --- macOS only -------------------------------------------------------------
if [[ "$OSTYPE" == darwin* ]]; then
  link ghostty/config.ghostty  "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
  link ghostty/backgrounds     "$HOME/.config/ghostty/backgrounds"
fi

# --- Linux only -------------------------------------------------------------
if [[ "$OSTYPE" == linux* ]]; then
  :  # nothing yet
fi

echo "Done. Open a new shell to load the changes."

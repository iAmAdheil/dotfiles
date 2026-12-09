#!/usr/bin/env bash
# Link the files in this repo into $HOME.
#
# Each top-level folder is a "package". The files inside it have the same path
# they must have under $HOME. Example: git/.config/git/ignore -> ~/.config/git/ignore
# (This is the GNU stow layout, but stow is not necessary.)
#
# Safe to run again: a correct link is left as it is. A real file in the way
# is moved to ~/.dotfiles-backup/<time>/ before the link is made.
#
# To add a file: put it in a package at its $HOME path, then run ./install.sh.
# To add a package: make the folder and add its name to a list below.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0

# zsh and bash load shell/*.sh from ~/dotfiles. A clone in another place does not work.
if [[ "$DOTFILES" != "$HOME/dotfiles" ]]; then
  echo "error: clone this repo to ~/dotfiles (it is at $DOTFILES)" >&2
  exit 1
fi

# Not linked: shell/ (zsh and bash load it from the repo) and starship/ (found by $STARSHIP_CONFIG).
PACKAGES=(zsh bash git)
case "$OSTYPE" in
  darwin*) PACKAGES+=(ghostty) ;;
  linux*)  ;;
esac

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

for pkg in "${PACKAGES[@]}"; do
  while IFS= read -r -d '' src; do
    link "$src" "$HOME/${src#"$DOTFILES/$pkg/"}"
  done < <(find "$DOTFILES/$pkg" -type f ! -name .DS_Store ! -name '*.sw[po]' ! -name '*~' -print0)
done

echo "Done: ${PACKAGES[*]}. Open a new shell to load the changes."
(( BACKED_UP )) && echo "Old files: $BACKUP"
exit 0

# shellcheck shell=sh
# Login shells that are not zsh or bash. Linux only.
# The graphical login (LightDM on Mint) runs this file with /bin/sh (dash).
# Apps started from the menu get their PATH from here.
#
# bash reads ~/.bash_profile instead, and zsh reads ~/.zshenv.
# env.sh must stay plain POSIX sh: an error here can stop the graphical login.

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

if [ -f "$DOTFILES/shell/env.sh" ]; then
  . "$DOTFILES/shell/env.sh"
fi

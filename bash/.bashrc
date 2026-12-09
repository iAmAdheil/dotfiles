# bash: interactive shells, and commands run over SSH (`ssh host cmd`).
# zsh is the main shell. This file gives bash the same PATH and aliases.

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"
[ -f "$DOTFILES/shell/env.sh" ] && . "$DOTFILES/shell/env.sh"

# Stop here if the shell is not interactive.
[[ $- == *i* ]] || return

[ -f "$DOTFILES/shell/aliases.sh" ] && . "$DOTFILES/shell/aliases.sh"

HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize

[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"

if command -v starship >/dev/null; then
  eval "$(starship init bash)"
else
  PS1='\[\e[32m\]\u@\h\[\e[0m\]:\[\e[36m\]\w\[\e[0m\]\$ '
fi

[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"

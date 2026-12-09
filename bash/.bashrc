# shellcheck shell=bash
# bash: interactive shells, and commands run over SSH (`ssh host cmd`).
# zsh is the main shell. This file gives bash the same PATH and aliases.

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

if [ -f "$DOTFILES/shell/env.sh" ]; then
  . "$DOTFILES/shell/env.sh"
fi

# Stop here if the shell is not interactive.
if [[ $- != *i* ]]; then
  return
fi

if [ -f "$DOTFILES/shell/aliases.sh" ]; then
  . "$DOTFILES/shell/aliases.sh"
fi


# History
HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
shopt -s checkwinsize


# nvm
if [ -s "$NVM_DIR/nvm.sh" ]; then
  . "$NVM_DIR/nvm.sh"
fi


# Prompt
if command -v starship >/dev/null; then
  eval "$(starship init bash)"
else
  PS1='\[\e[32m\]\u@\h\[\e[0m\]:\[\e[36m\]\w\[\e[0m\]\$ '
fi


# fzf: Ctrl+R, Ctrl+T, Alt+C. Settings are in aliases.sh.
if command -v fzf >/dev/null; then
  for _file in completion.bash key-bindings.bash; do
    if [ -f "$HOMEBREW_PREFIX/opt/fzf/shell/$_file" ]; then
      # shellcheck source=/dev/null
      . "$HOMEBREW_PREFIX/opt/fzf/shell/$_file"
    fi
  done
  unset _file
fi

# zoxide: `z <part of a folder name>`. Must come after the prompt setup.
if command -v zoxide >/dev/null; then
  eval "$(zoxide init bash)"
fi


# Machine-only settings and secrets (not in git)
if [ -f "$HOME/.bashrc.local" ]; then
  . "$HOME/.bashrc.local"
fi

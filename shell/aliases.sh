# shellcheck shell=bash
# Aliases and small functions for interactive zsh and bash.
#
# Each alias that needs a tool is made only if the tool is installed,
# so this file works on a machine that does not have every tool.


# Return true if a command exists.
has() {
  command -v "$1" >/dev/null 2>&1
}


# ---------------------------------------------------------------------------
# Files and folders
# ---------------------------------------------------------------------------

if has eza; then
  alias ls="eza --group-directories-first"     # `command ls` runs the real ls
  alias l="eza -l --icons=auto --git --group-directories-first"
  alias la="eza -la --icons=auto --git --group-directories-first"
  alias lt="eza --tree --level=2 --icons=auto --git-ignore"
else
  alias l="ls -lh"
  alias la="ls -lAh"
fi

alias ll="l"
alias md="mkdir -p"
alias cp="cp -i"      # ask before overwrite
alias mv="mv -i"      # ask before overwrite
alias -- -="cd -"     # `-` goes back to the previous folder

alias grep='grep --color=auto --exclude-dir={.git,.hg,.svn,.idea,.tox,.venv,venv,node_modules}'
alias printpath='echo "$PATH" | tr ":" "\n"'


# ---------------------------------------------------------------------------
# Tools
# ---------------------------------------------------------------------------

# man pages through bat: colored headings and flags.
if has bat; then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT="-c"
fi


# ---------------------------------------------------------------------------
# OS-specific aliases
# ---------------------------------------------------------------------------

case "$OSTYPE" in
  darwin*)
    if has gcc-16; then
      alias gcc="gcc-16"
      alias g++="g++-16"
    fi
    ;;
  linux*)
    if ! has eza; then
      alias ls="ls --color=auto"
    fi
    ;;
esac

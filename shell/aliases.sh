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

# fzf: settings for the key bindings. The bindings load in ~/.zshrc and ~/.bashrc.
#   Ctrl+R  search history
#   Ctrl+T  pick files, paste them on the command line
#   Alt+C   cd into a folder
if has fzf; then
  export FZF_DEFAULT_OPTS="--height=50% --layout=reverse --border --info=inline"

  # Use fd: it is fast, it shows hidden files, and it obeys .gitignore.
  if has fd; then
    export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
  fi

  # Preview the file under the cursor with bat, and the folder with eza.
  if has bat; then
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
  fi
  if has eza; then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}'"
  fi
fi

# delta: `gds` shows a side-by-side diff (wide windows only).
if has delta; then
  alias gds="DELTA_FEATURES=+side-by-side git diff"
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

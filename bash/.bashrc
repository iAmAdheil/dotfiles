# shellcheck shell=bash
# bash: interactive shells, and commands run over SSH (`ssh host cmd`).
# zsh is the main shell. This file gives bash the same PATH, aliases, history
# and tools. Key bindings are in ~/.inputrc.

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


# ---------------------------------------------------------------------------
# History: large, no duplicates, written after each command.
# ---------------------------------------------------------------------------

# Not in the repo: history can contain secrets. Same folder as the zsh history.
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/bash/history"
if [ ! -d "${HISTFILE%/*}" ]; then
  mkdir -p "${HISTFILE%/*}"
fi
HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups     # no duplicates, no commands that start with a space
HISTIGNORE="ls:l:ll:la:pwd:clear:history:exit"
HISTTIMEFORMAT="%F %T  "             # `history` shows the date and time

shopt -s histappend    # add to the file, do not overwrite it
shopt -s cmdhist       # save a multi-line command as one entry
shopt -s histverify    # `!!` shows the command before it runs

# Write each command to the file at once, so a new shell sees it.
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"


# ---------------------------------------------------------------------------
# Options
# ---------------------------------------------------------------------------

shopt -s checkwinsize  # update LINES and COLUMNS after a window resize
shopt -s no_empty_cmd_completion

# These options need bash 4 or later (macOS /bin/bash is 3.2).
if (( BASH_VERSINFO[0] >= 4 )); then
  shopt -s autocd      # type a folder name to cd into it
  shopt -s cdspell     # correct small typing errors in cd
  shopt -s dirspell    # correct small typing errors in folder names at Tab
  shopt -s globstar    # `**` matches all files and folders below
  shopt -s checkjobs   # warn at exit if jobs still run
fi


# ---------------------------------------------------------------------------
# Completion (bash-completion): Homebrew first, then the apt copy on Linux.
# Skip it if /etc/bash.bashrc loaded it already.
# ---------------------------------------------------------------------------

if [ -z "${BASH_COMPLETION_VERSINFO:-}" ]; then
  for _file in \
      "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh" \
      /usr/share/bash-completion/bash_completion; do
    if [ -r "$_file" ]; then
      # shellcheck source=/dev/null
      . "$_file"
      break
    fi
  done
  unset _file
fi


# ---------------------------------------------------------------------------
# Terminal tab title: the current folder.
# ---------------------------------------------------------------------------

_title_prompt() {
  printf '\e]0;%s\a' "${PWD/#$HOME/\~}"
}
PROMPT_COMMAND="_title_prompt; $PROMPT_COMMAND"


# ---------------------------------------------------------------------------
# Tools
# ---------------------------------------------------------------------------

# nvm (slow: about 300 ms of startup)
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


# ---------------------------------------------------------------------------
# Machine-only settings and secrets (not in git)
# ---------------------------------------------------------------------------

if [ -f "$HOME/.bashrc.local" ]; then
  . "$HOME/.bashrc.local"
fi

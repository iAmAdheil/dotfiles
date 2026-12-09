# shellcheck shell=sh
# Shared environment for zsh, bash and sh: PATH and exports.
#
# Loaded by every shell, including scripts and `ssh host cmd`:
#   zsh  -> ~/.zshenv (and ~/.zprofile again on macOS)
#   bash -> ~/.bashrc
#   sh   -> ~/.profile (Linux graphical login runs it with dash)
#
# Write plain POSIX sh here: no [[ ]], no ${var//old/new}, no arrays.
# `shellcheck -s sh` finds mistakes. Keep this file fast: no subprocesses,
# no `eval "$(tool init)"`.

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"
# Interactive things (aliases, prompt, completion) go in aliases.sh or ~/.zshrc.


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

# Remove a folder from PATH.
# Plain POSIX sh: dash has no ${var//old/new}, so walk the entries one by one.
_path_remove() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) return 0 ;;    # not in PATH: nothing to do
  esac

  _path_rest="$PATH:"
  _path_new=""
  while [ -n "$_path_rest" ]; do
    _path_dir="${_path_rest%%:*}"     # first entry
    _path_rest="${_path_rest#*:}"     # the entries after it
    if [ -n "$_path_dir" ] && [ "$_path_dir" != "$1" ]; then
      _path_new="${_path_new:+$_path_new:}$_path_dir"
    fi
  done
  PATH="$_path_new"
  unset _path_rest _path_new _path_dir
}

# Put a folder at the front of PATH. Do nothing if the folder does not exist.
# If the folder is already in PATH, move it to the front.
path_prepend() {
  if [ ! -d "$1" ]; then
    return 0
  fi
  _path_remove "$1"
  PATH="$1:$PATH"
}

# Put a folder at the end of PATH. Do nothing if the folder does not exist
# or is already in PATH.
path_append() {
  if [ ! -d "$1" ]; then
    return 0
  fi
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$PATH:$1" ;;
  esac
}


# ---------------------------------------------------------------------------
# General
# ---------------------------------------------------------------------------

# Linux over SSH often has no locale. Icons then show as broken characters.
export LANG="${LANG:-en_US.UTF-8}"

export EDITOR=vim
export VISUAL=vim
export PAGER=less

# less options:
#   -F  quit at once if the text fits on one screen
#   -i  case-insensitive search
#   -R  show colors
#   -S  do not wrap long lines (use the arrow keys)
#   -M  long prompt (line numbers, percent)
# No -X, so the mouse wheel scrolls inside less.
export LESS='-F -g -i -M -R -S -w -z-4'

# Colors for ls/eza and completion.
export CLICOLOR=1
export LSCOLORS="Gxfxcxdxbxegedabagacad"
export LS_COLORS="di=1;36:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"

# uv manages python. Refuse any pip install outside an active venv.
export PIP_REQUIRE_VIRTUALENV=true


# ---------------------------------------------------------------------------
# Homebrew
#   macOS: /opt/homebrew
#   Linux: /home/linuxbrew/.linuxbrew
# Same result as `eval "$(brew shellenv)"`, but without starting brew.
# ---------------------------------------------------------------------------

for _brew in /opt/homebrew /home/linuxbrew/.linuxbrew; do
  if [ ! -x "$_brew/bin/brew" ]; then
    continue
  fi

  export HOMEBREW_PREFIX="$_brew"
  export HOMEBREW_CELLAR="$_brew/Cellar"
  if [ -d "$_brew/Homebrew" ]; then
    export HOMEBREW_REPOSITORY="$_brew/Homebrew"   # Linux layout
  else
    export HOMEBREW_REPOSITORY="$_brew"            # macOS layout
  fi

  path_prepend "$_brew/sbin"
  path_prepend "$_brew/bin"

  case ":${MANPATH:-}:" in
    *":$_brew/share/man:"*) ;;
    *) export MANPATH="$_brew/share/man${MANPATH+:$MANPATH}:" ;;
  esac

  case ":${INFOPATH:-}:" in
    *":$_brew/share/info:"*) ;;
    *) export INFOPATH="$_brew/share/info:${INFOPATH:-}" ;;
  esac

  break
done
unset _brew


# ---------------------------------------------------------------------------
# Tools
# ---------------------------------------------------------------------------

export GOPATH="$HOME/go"
export BUN_INSTALL="$HOME/.bun"
export NVM_DIR="$HOME/.nvm"

# Node from nvm, for shells that do not load nvm: scripts, `ssh host cmd`, agents.
# (Interactive shells load nvm itself in ~/.zshrc and ~/.bashrc.)
# Uses the version in ~/.nvm/alias/default if it is a number (22 or 22.15.0).
# Otherwise (for example lts/*) it uses the last folder in name order.
_nvm_default_bin() {
  if [ -n "${ZSH_VERSION:-}" ]; then
    emulate -L sh    # zsh: a glob with no match is not an error, as in sh
  fi
  _nvm_want=""
  if [ -r "$NVM_DIR/alias/default" ]; then
    read -r _nvm_want < "$NVM_DIR/alias/default"
  fi
  _nvm_want="${_nvm_want#v}"
  _nvm_pick=""
  for _nvm_dir in "$NVM_DIR"/versions/node/v*; do
    if [ ! -d "$_nvm_dir/bin" ]; then
      continue
    fi
    case "$_nvm_want" in
      [0-9]*)
        case "${_nvm_dir##*/v}" in
          "$_nvm_want" | "$_nvm_want".*) _nvm_pick="$_nvm_dir" ;;
        esac
        ;;
      *) _nvm_pick="$_nvm_dir" ;;
    esac
  done
  if [ -n "$_nvm_pick" ]; then
    path_append "$_nvm_pick/bin"
  fi
  unset _nvm_want _nvm_pick _nvm_dir
}
_nvm_default_bin

# Starship reads its config directly from the repo (no link in ~/.config).
export STARSHIP_CONFIG="$DOTFILES/starship/starship.toml"

# Prepend only a folder that must win over an earlier one.
# ~/.local/bin holds my own tools (native claude, uv tools).
path_prepend "$HOME/.cargo/bin"
path_prepend "$HOME/.local/bin"

path_append "$GOPATH/bin"
path_append "$BUN_INSTALL/bin"
path_append "$HOME/.kilo/bin"        # has its own tree-sitter. Appended, so homebrew's wins.
path_append "$HOME/.kimi-code/bin"   # has an older fd. Appended, so homebrew's wins.
path_append "$HOME/.maestro/bin"
path_append "$HOME/.antigravity/antigravity/bin"


# ---------------------------------------------------------------------------
# OS-specific settings
# ---------------------------------------------------------------------------

# bash and zsh set $OSTYPE. dash does not, so ask uname.
# shellcheck disable=SC3028
case "${OSTYPE:-$(uname -s)}" in
  darwin* | Darwin*)
    if [ -f "$DOTFILES/shell/macos.sh" ]; then
      . "$DOTFILES/shell/macos.sh"
    fi
    ;;
  linux* | Linux*)
    if [ -f "$DOTFILES/shell/linux.sh" ]; then
      . "$DOTFILES/shell/linux.sh"
    fi
    ;;
esac

export PATH

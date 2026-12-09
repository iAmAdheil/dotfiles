# Shared environment for zsh and bash: PATH and exports.
# Loaded by every shell, including scripts and `ssh host cmd`:
#   zsh  -> ~/.zshenv (and ~/.zprofile again on macOS)
#   bash -> ~/.bashrc
# Keep this file fast: no subprocesses, no `eval "$(tool init)"`.
# Interactive things (aliases, prompt, completion) go in aliases.sh or ~/.zshrc.

# --- Helpers ---------------------------------------------------------------
# Add a folder to PATH only if it exists. Prepend moves it to the front.
_path_remove()  { PATH=":$PATH:"; PATH="${PATH//:$1:/:}"; PATH="${PATH#:}"; PATH="${PATH%:}"; }
path_prepend()  { [ -d "$1" ] || return 0; _path_remove "$1"; PATH="$1:$PATH"; }
path_append()   { [ -d "$1" ] || return 0; case ":$PATH:" in *":$1:"*) ;; *) PATH="$PATH:$1" ;; esac; }

# --- General ---------------------------------------------------------------
export LANG="${LANG:-en_US.UTF-8}"   # Linux over SSH often has no locale. Icons then break.
export EDITOR=vim VISUAL=vim PAGER=less
# less: quit if the text fits one screen (-F), case-insensitive search (-i),
# show colors (-R), no line wrap (-S, use arrow keys), long prompt (-M).
# No -X, so the mouse wheel scrolls inside less.
export LESS='-F -g -i -M -R -S -w -z-4'

# Colors for ls/eza and completion.
export CLICOLOR=1
export LSCOLORS="Gxfxcxdxbxegedabagacad"
export LS_COLORS="di=1;36:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"

# uv manages python. Refuse any pip install outside an active venv.
export PIP_REQUIRE_VIRTUALENV=true

# --- Homebrew (macOS: /opt/homebrew, Linux: /home/linuxbrew/.linuxbrew) ------
# Same result as `eval "$(brew shellenv)"`, without starting brew.
for _brew in /opt/homebrew /home/linuxbrew/.linuxbrew; do
  if [ -x "$_brew/bin/brew" ]; then
    export HOMEBREW_PREFIX="$_brew" HOMEBREW_CELLAR="$_brew/Cellar"
    if [ -d "$_brew/Homebrew" ]; then export HOMEBREW_REPOSITORY="$_brew/Homebrew"
    else export HOMEBREW_REPOSITORY="$_brew"; fi
    path_prepend "$_brew/sbin"
    path_prepend "$_brew/bin"
    case ":${MANPATH:-}:" in *":$_brew/share/man:"*) ;; *) export MANPATH="$_brew/share/man${MANPATH+:$MANPATH}:" ;; esac
    case ":${INFOPATH:-}:" in *":$_brew/share/info:"*) ;; *) export INFOPATH="$_brew/share/info:${INFOPATH:-}" ;; esac
    break
  fi
done
unset _brew

# --- Tools -----------------------------------------------------------------
export GOPATH="$HOME/go"
export BUN_INSTALL="$HOME/.bun"
export NVM_DIR="$HOME/.nvm"
# Starship reads this file directly from the repo (no link in ~/.config).
export STARSHIP_CONFIG="$DOTFILES/starship/starship.toml"

# Prepend only a folder that must win over an earlier one.
# ~/.local/bin holds my own tools (native claude, uv tools).
path_prepend "$HOME/.cargo/bin"
path_prepend "$HOME/.local/bin"

path_append "$GOPATH/bin"
path_append "$BUN_INSTALL/bin"
path_append "$HOME/.kilo/bin"        # ships its own tree-sitter. Appended, so homebrew's wins.
path_append "$HOME/.kimi-code/bin"   # ships an older fd. Appended, so homebrew's wins.
path_append "$HOME/.maestro/bin"
path_append "$HOME/.antigravity/antigravity/bin"

# --- OS-specific -------------------------------------------------------------
case "$OSTYPE" in
  darwin*) [ -f "$DOTFILES/shell/macos.sh" ] && . "$DOTFILES/shell/macos.sh" ;;
  linux*)  [ -f "$DOTFILES/shell/linux.sh" ] && . "$DOTFILES/shell/linux.sh" ;;
esac

export PATH

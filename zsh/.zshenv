# Runs for every zsh: login, interactive, scripts and `ssh host cmd`.
# PATH and exports live in $DOTFILES/shell/env.sh, shared with bash.
export DOTFILES="${DOTFILES:-$HOME/dotfiles}"
typeset -U path PATH fpath FPATH manpath MANPATH
[ -f "$DOTFILES/shell/env.sh" ] && . "$DOTFILES/shell/env.sh"

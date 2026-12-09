# Runs for every zsh: login, interactive, scripts and `ssh host cmd`.
# PATH and exports live in $DOTFILES/shell/env.sh, shared with bash.

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

# Keep only the first copy of each entry in these lists.
typeset -U path PATH fpath FPATH manpath MANPATH

if [[ -f "$DOTFILES/shell/env.sh" ]]; then
  source "$DOTFILES/shell/env.sh"
fi

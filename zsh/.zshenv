# Runs for every zsh: login, interactive, scripts and `ssh host cmd`.
# PATH and exports live in ~/.config/shell/env.sh, shared with bash.
typeset -U path PATH fpath FPATH manpath MANPATH
[ -f "$HOME/.config/shell/env.sh" ] && . "$HOME/.config/shell/env.sh"

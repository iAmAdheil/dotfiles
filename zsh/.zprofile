# Login shells only. Runs after ~/.zshenv.
# On macOS, /etc/zprofile (path_helper) runs between ~/.zshenv and this file.
# It moves /usr/bin and other system folders to the front of PATH, so Apple's
# git and python would win over homebrew's. Load env.sh again to fix the order.
[[ $OSTYPE == darwin* && -f "$HOME/.config/shell/env.sh" ]] && . "$HOME/.config/shell/env.sh"

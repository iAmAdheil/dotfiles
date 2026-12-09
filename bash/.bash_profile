# shellcheck shell=bash
# Login bash reads this file and not ~/.bashrc.
# Load ~/.bashrc so that login and non-login bash act the same.

if [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi

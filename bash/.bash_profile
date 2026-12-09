# Login bash reads this file and not ~/.bashrc. Load ~/.bashrc so both act the same.
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"

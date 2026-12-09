# shellcheck shell=sh
# Linux-only environment. Loaded at the end of env.sh. No aliases here (see aliases.sh).

# Locale: Mint sets LANG=en_IN, with no ".UTF-8". tmux checks the name for "UTF-8".
# Without it, tmux shows every non-ASCII character (starship icons, ❯) as "_".
case "$LANG" in
  *.UTF-8 | *.utf8 | *.utf-8 | *.UTF8) ;;
  *) export LANG="${LANG%%.*}.UTF-8" ;;
esac

# grep: GNU grep reads GREP_COLORS. It prints a warning if GREP_COLOR is set.
unset GREP_COLOR
export GREP_COLORS="ms=1;33:mc=1;33:fn=35:ln=32:bn=32:se=36"

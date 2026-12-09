# shellcheck shell=bash
# Linux-only environment. Loaded at the end of env.sh. No aliases here (see aliases.sh).

# grep: GNU grep reads GREP_COLORS. It prints a warning if GREP_COLOR is set.
unset GREP_COLOR
export GREP_COLORS="ms=1;33:mc=1;33:fn=35:ln=32:bn=32:se=36"

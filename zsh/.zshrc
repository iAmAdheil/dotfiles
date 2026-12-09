# Interactive zsh only. Plain zsh, no framework.
#   PATH and exports  -> ~/.config/shell/env.sh   (loaded by ~/.zshenv)
#   Aliases           -> ~/.config/shell/aliases.sh
#   Secrets, settings for this machine only -> ~/.zshrc.local (not in git)

# Source the first file in the list that exists.
_source_first() { local f; for f in "$@"; do [[ -r $f ]] && { source "$f"; return 0; }; done; return 1; }

# ---------------------------------------------------------------------------
# Options
# ---------------------------------------------------------------------------
setopt auto_cd auto_pushd pushd_ignore_dups pushd_minus   # `..` cds. `cd -<TAB>` lists recent dirs.
setopt interactive_comments long_list_jobs no_flow_control
setopt complete_in_word always_to_end
setopt prompt_subst

# History: large, no duplicates, shared between open shells.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=1000000
SAVEHIST=1000000
HISTORY_IGNORE="(ls|l|ll|la|pwd|clear|history|exit)"
setopt extended_history share_history hist_verify
setopt hist_ignore_all_dups hist_save_no_dups hist_ignore_space hist_reduce_blanks

# ---------------------------------------------------------------------------
# Completion
# ---------------------------------------------------------------------------
[[ -n $HOMEBREW_PREFIX ]] && fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
_zcache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d $_zcache ]] || mkdir -p "$_zcache"
autoload -Uz compinit
compinit -d "$_zcache/zcompdump-$HOST"
# Compile the completion dump in the background. The next shell starts faster.
{
  _dump="$_zcache/zcompdump-$HOST"
  [[ -s $_dump && ( ! -s $_dump.zwc || $_dump -nt $_dump.zwc ) ]] && zcompile "$_dump"
} &!
zmodload zsh/complist
zstyle ':completion:*' menu select                          # arrow keys in the menu
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"     # colored file list
zstyle ':completion:*' matcher-list ''                      # case-sensitive
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$_zcache/compcache"
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}-- no matches --%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'

# ---------------------------------------------------------------------------
# Keys (emacs mode)
# ---------------------------------------------------------------------------
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
# Up/Down: history entries that start with what you already typed.
bindkey '^[[A' up-line-or-beginning-search   '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line  '^[OH' beginning-of-line
bindkey '^[[F' end-of-line        '^[OF' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word    '^[[1;5D' backward-word   # ctrl+arrows
bindkey '^[[1;3C' forward-word    '^[[1;3D' backward-word   # alt+arrows
bindkey '^[[Z' reverse-menu-complete                        # shift+tab
bindkey '^X^E' edit-command-line                            # open the line in $EDITOR

# Type `...` and it becomes `../..`. Each extra `.` adds `/..`.
_expand_dot() { if [[ $LBUFFER == *.. ]]; then LBUFFER+=/..; else LBUFFER+=.; fi }
zle -N _expand_dot
bindkey '.' _expand_dot
bindkey -M isearch '.' self-insert

# Quote URLs automatically when you paste them.
autoload -Uz bracketed-paste-magic url-quote-magic
zle -N bracketed-paste bracketed-paste-magic
zle -N self-insert url-quote-magic

# Terminal tab title: the directory at the prompt, the command while it runs.
autoload -Uz add-zsh-hook
_title_precmd()  { print -Pn "\e]0;%~\a" }
_title_preexec() { print -Pn "\e]0;%~ : ${(q)1[1,60]}\a" }
add-zsh-hook precmd  _title_precmd
add-zsh-hook preexec _title_preexec

# ---------------------------------------------------------------------------
# Aliases (shared with bash)
# ---------------------------------------------------------------------------
_source_first "$HOME/.config/shell/aliases.sh"
alias printpath='print -l $path'

# ---------------------------------------------------------------------------
# Tools
# ---------------------------------------------------------------------------
# nvm (slow: about 300 ms of startup)
_source_first "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" "$NVM_DIR/nvm.sh"
_source_first "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" "$NVM_DIR/bash_completion"

# bun completions (needs compinit above)
_source_first "$BUN_INSTALL/_bun"

# Skill library: skill-ls, skill-add, skill-rm
_source_first "$HOME/.agents/skill-library/skill-tools.zsh"

# Prompt
(( $+commands[starship] )) && eval "$(starship init zsh)"

# ---------------------------------------------------------------------------
# Plugins: homebrew path first, then the apt path on Linux.
# Keep syntax-highlighting last.
# ---------------------------------------------------------------------------
if _source_first \
    "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh; then
  bindkey '^ ' autosuggest-accept   # ctrl+space
fi

if _source_first \
    "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; then
  ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern root)
  # Existing file and folder paths: light burgundy, underlined.
  ZSH_HIGHLIGHT_STYLES[path]='fg=#b48ba7,underline'
  ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#b48ba7,underline'
  # Red warning background on `rm -rf`.
  ZSH_HIGHLIGHT_PATTERNS+=('rm -rf *' 'fg=white,bold,bg=red')
fi

# Machine-only settings and secrets (not in git)
_source_first "$HOME/.zshrc.local"
unset _zcache

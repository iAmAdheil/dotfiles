# Interactive zsh only. Plain zsh, no framework.
#
#   PATH and exports  -> $DOTFILES/shell/env.sh      (loaded by ~/.zshenv)
#   Aliases           -> $DOTFILES/shell/aliases.sh
#   Secrets, settings for this machine only -> ~/.zshrc.local (not in git)


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

# Source the first file in the list that exists.
# Returns 1 if none of the files exist.
_source_first() {
  local file
  for file in "$@"; do
    if [[ -r $file ]]; then
      source "$file"
      return 0
    fi
  done
  return 1
}


# ---------------------------------------------------------------------------
# Options
# ---------------------------------------------------------------------------

setopt auto_cd               # type a folder name to cd into it
setopt auto_pushd            # cd keeps a stack of folders. `cd -<TAB>` lists them.
setopt pushd_ignore_dups
setopt pushd_minus
setopt interactive_comments  # allow `# comments` on the command line
setopt long_list_jobs
setopt no_flow_control       # Ctrl+S and Ctrl+Q do not freeze the terminal
setopt complete_in_word
setopt always_to_end
setopt prompt_subst


# ---------------------------------------------------------------------------
# History: large, no duplicates, shared between open shells.
# ---------------------------------------------------------------------------

# The history file is not in the repo: it contains secrets (API keys, tokens).
# ~/.local/state is the XDG location for state files.
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
if [[ ! -d "${HISTFILE:h}" ]]; then
  mkdir -p "${HISTFILE:h}"
fi
HISTSIZE=100000
SAVEHIST=100000
HISTORY_IGNORE="(ls|l|ll|la|pwd|clear|history|exit)"

setopt extended_history      # save the time of each command
setopt share_history         # all open shells see new commands
setopt hist_verify           # `!!` shows the command before it runs
setopt hist_ignore_all_dups  # a repeated command replaces the older copy
setopt hist_save_no_dups
setopt hist_ignore_space     # a command that starts with a space is not saved
setopt hist_reduce_blanks


# ---------------------------------------------------------------------------
# Completion
# ---------------------------------------------------------------------------

if [[ -n $HOMEBREW_PREFIX ]]; then
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
fi

_zcache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$_zcache"

autoload -Uz compinit
compinit -d "$_zcache/zcompdump-$HOST"

# Compile the completion dump in the background. The next shell starts faster.
{
  _dump="$_zcache/zcompdump-$HOST"
  if [[ -s $_dump && ( ! -s $_dump.zwc || $_dump -nt $_dump.zwc ) ]]; then
    zcompile "$_dump"
  fi
} &!

zmodload zsh/complist
zstyle ':completion:*' menu select                          # arrow keys in the menu
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"     # colored file list
zstyle ':completion:*' matcher-list ''                      # case-sensitive
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$_zcache/compcache"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}-- no matches --%f'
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
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Home / End / Delete
bindkey '^[[H'  beginning-of-line
bindkey '^[OH'  beginning-of-line
bindkey '^[[F'  end-of-line
bindkey '^[OF'  end-of-line
bindkey '^[[3~' delete-char

# Ctrl+arrows and Alt+arrows: move one word.
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word

bindkey '^[[Z' reverse-menu-complete   # Shift+Tab: previous item in the menu
bindkey '^X^E' edit-command-line       # Ctrl+X Ctrl+E: edit the line in $EDITOR

# Type `...` and it becomes `../..`. Each extra `.` adds `/..`.
_expand_dot() {
  if [[ $LBUFFER == *.. ]]; then
    LBUFFER+=/..
  else
    LBUFFER+=.
  fi
}
zle -N _expand_dot
bindkey '.' _expand_dot
bindkey -M isearch '.' self-insert     # keep a plain `.` in Ctrl+R search

# Quote URLs automatically when you paste them.
autoload -Uz bracketed-paste-magic url-quote-magic
zle -N bracketed-paste bracketed-paste-magic
zle -N self-insert url-quote-magic


# ---------------------------------------------------------------------------
# Terminal tab title: the folder at the prompt, the command while it runs.
# ---------------------------------------------------------------------------

autoload -Uz add-zsh-hook

_title_precmd() {
  print -Pn "\e]0;%~\a"
}

_title_preexec() {
  local command="${(q)1[1,60]}"    # first 60 characters of the command
  print -Pn "\e]0;%~ : $command\a"
}

add-zsh-hook precmd  _title_precmd
add-zsh-hook preexec _title_preexec


# ---------------------------------------------------------------------------
# Aliases (shared with bash)
# ---------------------------------------------------------------------------

_source_first "$DOTFILES/shell/aliases.sh"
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
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# fzf: Ctrl+R, Ctrl+T, Alt+C, and `**<Tab>` completion. Settings are in aliases.sh.
# Load the files from Homebrew directly: no subprocess at startup.
# Only when input is a terminal: in `zsh -i -c cmd` from a script, the files
# print "can't change option: zle".
if [[ -t 0 ]] && (( $+commands[fzf] )); then
  _source_first "$HOMEBREW_PREFIX/opt/fzf/shell/completion.zsh"
  _source_first "$HOMEBREW_PREFIX/opt/fzf/shell/key-bindings.zsh"
fi

# zoxide: `z <part of a folder name>` jumps there. `zi` picks with fzf.
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi


# ---------------------------------------------------------------------------
# Plugins: homebrew path first, then the apt path on Linux.
# Keep syntax-highlighting last.
# ---------------------------------------------------------------------------

if _source_first \
    "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
then
  bindkey '^ ' autosuggest-accept   # Ctrl+Space: accept the suggestion
fi

if _source_first \
    "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
then
  ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern root)

  # Existing file and folder paths: light burgundy, underlined.
  ZSH_HIGHLIGHT_STYLES[path]='fg=#b48ba7,underline'
  ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#b48ba7,underline'

  # Red warning background on `rm -rf`.
  ZSH_HIGHLIGHT_PATTERNS+=('rm -rf *' 'fg=white,bold,bg=red')
fi


# ---------------------------------------------------------------------------
# Machine-only settings and secrets (not in git)
# ---------------------------------------------------------------------------

_source_first "$HOME/.zshrc.local"
unset _zcache

# Packages for `brew bundle` (install.sh runs it). Homebrew runs on macOS and Linux.
# - Top section: installed on both machines.
# - `if OS.mac?` section: macOS only (casks, Apple tools, and tools I use only on the Mac).
# To install a tool on both machines, move its line to the top section.
#
# brew bundle does not remove packages that are not listed here.
# To see what is installed but not listed: brew bundle cleanup --file ~/dotfiles/Brewfile

# --- Both machines -----------------------------------------------------------
tap "oven-sh/bun"

# Shell
brew "starship"
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "bash-completion@2"

# Core command-line tools
brew "git"
brew "gh"
brew "bat"
brew "eza"
brew "fd"
brew "ripgrep"
brew "jq"
brew "tree"
brew "tlrc"          # tldr pages
brew "tmux"
brew "neovim"
brew "micro"
brew "fzf"           # fuzzy finder: Ctrl+R, Ctrl+T, Alt+C
brew "zoxide"        # z: jump to folders you use often
brew "git-delta"     # colored git diffs with syntax highlighting

# Terminal UIs and system monitors
brew "btop"
brew "htop"
brew "dust"
brew "ncdu"
brew "lazygit"
brew "tig"
brew "yazi"

# Development
brew "go"
brew "nvm"
brew "oven-sh/bun/bun"
brew "shellcheck"
brew "pre-commit"

# --- macOS only --------------------------------------------------------------
if OS.mac?
  tap "anomalyco/tap"
  tap "deskflow/tap"
  tap "jaesuny/tap"
  tap "kamillobinski/thock"
  tap "kartiklabhshetwar/lazycommit", "https://github.com/KartikLabhshetwar/lazycommit"
  tap "mobai-app/tap"

  brew "zsh"
  brew "bash"
  brew "gcc"           # zsh alias: gcc -> gcc-16
  brew "make"
  brew "duti"
  brew "iproute2mac"
  brew "mactop"
  brew "mole"
  brew "xcodes"
  brew "ios-deploy"
  brew "cocoapods"
  brew "watchman"

  brew "anomalyco/tap/opencode"
  brew "gemini-cli"
  brew "kartiklabhshetwar/lazycommit/lazycommit"
  brew "herdr"
  brew "fastfetch"
  brew "aria2"
  brew "awscli"
  brew "cloudflared"
  brew "render"
  brew "helm"
  brew "helm@3"
  brew "k3d"
  brew "kubernetes-cli"
  brew "git-filter-repo"
  brew "git-gui"
  brew "gdb"
  brew "nasm"
  brew "ninja"
  brew "maven"
  brew "mingw-w64"
  brew "open-mpi"
  brew "tree-sitter-cli"
  brew "typescript"
  brew "jupyterlab"
  brew "mkcert"
  brew "mobai-app/tap/simslim"
  brew "mdfried"
  brew "mongosh"
  brew "mysql@8.4"
  brew "postgresql@18"
  brew "redis"
  brew "mpv"
  brew "poppler"
  brew "tesseract"
  brew "qemu"
  brew "xorriso"
  brew "netcat"
  brew "telnet"

  cask "font-jetbrains-mono-nerd-font"
  cask "ghostty"
  cask "zed"
  cask "bruno"
  cask "deskflow"
  cask "flutter"
  cask "ibm-cloud-cli"
  cask "json-viewer"
  cask "markedit"
  cask "md-sticky-notes"
  cask "moonlight"
  cask "stats"
  cask "thaw"
  cask "thock"
  cask "tigervnc"
end

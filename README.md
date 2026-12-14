# dotfiles

Shell and tool config for my Mac and my Linux machine.

## Set up a machine

```sh
git clone https://github.com/iAmAdheil/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` does these steps. It is safe to run again: it installs only what is missing.

1. Linux (Mint, Ubuntu): installs base packages with apt (zsh, compilers, curl) and the JetBrainsMono Nerd Font. Needs sudo.
2. Installs Homebrew if it is missing, then runs `brew bundle` with the [Brewfile](Brewfile).
3. Installs uv and Claude Code with their own installers, if they are missing.
4. Links the config files into `$HOME`. A file in the way moves to `~/.dotfiles-backup/`.
5. Linux: makes zsh the login shell.

`./install.sh --links` does step 4 only.

### Packages

The [Brewfile](Brewfile) has one list for both machines and a `macOS only` section.
To install a tool on both machines, move its line to the top section.

## Daily use

- Edit the files in `~/dotfiles`, or edit the linked file where it is (`~/.zshrc`, `~/.gitconfig`, ...). Both change the same file.
- Commit and push from one machine. Run `git -C ~/dotfiles pull` on the other.
- Run `install.sh` again after you add a file or a package. Use `--links` if you added only a file.

## Layout

Each top-level folder is a package. The files in it have the same path they have under `$HOME`
(the GNU stow layout). Example: `git/.config/git/ignore` is linked to `~/.config/git/ignore`.

Exceptions, not linked:
- `shell/`: zsh and bash load its files directly from `~/dotfiles/shell/`.
- `starship/`: `env.sh` sets `STARSHIP_CONFIG=~/dotfiles/starship/starship.toml`.

`ghostty/` holds three packages, because the Mac and Linux need different settings:
`ghostty/common` (both machines), `ghostty/mac` and `ghostty/linux`. `install.sh` links
`common` and the folder for this OS. A setting for both machines goes into both config files.

Folders in `LINK_DIRS` (in `install.sh`) get one link for the whole folder, not one link
for each file. Now only `~/.config/nvim`. A new file in that folder goes into the repo at once.
For all other packages, run `./install.sh --links` after you add a file.

The repo must be at `~/dotfiles`.

| Package | Contents | Machines |
|---|---|---|
| `shell` (not linked) | `env.sh`: PATH and exports, shared by zsh and bash | all |
| | `aliases.sh`: aliases, shared by zsh and bash | all |
| | `macos.sh`, `linux.sh`: environment for one OS | all |
| `zsh` | `.zshenv` (loads env.sh), `.zprofile` (macOS PATH order fix), `.zshrc` (interactive) | all |
| `bash` | `.bashrc`, `.bash_profile`: load the same env.sh and aliases.sh. `.inputrc`: readline keys | all |
| `git` | `.gitconfig`, `.config/git/ignore` | all |
| `tmux` | `.tmux.conf`. install.sh installs TPM and the plugins | all |
| `nvim` | `.config/nvim`, based on kickstart.nvim (upstream commit `8e35dbe`). Linked as one folder | all |
| `vim` | `.vimrc` (vim is `$EDITOR`) | all |
| `yazi` | `.config/yazi/yazi.toml` | all |
| `gh` | `.config/gh/config.yml` only. `hosts.yml` holds the GitHub token: never add it | all |
| `starship` (not linked) | `starship.toml`, found by `$STARSHIP_CONFIG` | all |
| `ghostty/common` | backgrounds, cursor shader | all |
| `ghostty/mac` | `.config/ghostty/config.ghostty` for macOS | macOS |
| `ghostty/linux` | `.config/ghostty/config.ghostty` for Linux | Linux |

### Where to put a change

| Change | File |
|---|---|
| PATH folder or exported variable | `shell/env.sh` (or `shell/macos.sh` / `shell/linux.sh`) |
| Alias | `shell/aliases.sh` |
| zsh option, key binding, plugin, completion | `zsh/.zshrc` |
| Secret or setting for one machine only | `~/.zshrc.local` (not in git) |

### zsh load order

| File | Runs for |
|---|---|
| `~/.zshenv` -> `shell/env.sh` | every zsh, including scripts and `ssh host cmd` |
| `/etc/zprofile`, then `~/.zprofile` -> `env.sh` again (macOS) | login shells |
| `~/.zshrc` -> `aliases.sh`, `~/.zshrc.local` | interactive shells |

## Not in this repo

- `~/.zshrc.local`, `~/.bashrc.local`: secrets (API keys) and settings for one machine only.

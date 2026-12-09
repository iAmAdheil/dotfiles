# dotfiles

Shell and tool config for my Mac and my Linux machine.

## Set up a machine

```sh
git clone https://github.com/iAmAdheil/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` makes symlinks from `$HOME` to the files in this repo. It moves any file in the way to `~/.dotfiles-backup/`.

## Daily use

- Edit the files where they are (`~/.zshrc`, `~/.config/shell/aliases.sh`, ...). They are symlinks into this repo.
- Commit and push from one machine. Run `git -C ~/dotfiles pull` on the other.
- Run `install.sh` again only after you add a new file.

## Layout

Each top-level folder is a package. The files in it have the same path they have under `$HOME`
(the GNU stow layout). Example: `git/.config/git/ignore` is linked to `~/.config/git/ignore`.

| Package | Contents | Machines |
|---|---|---|
| `shell` | `~/.config/shell/env.sh`: PATH and exports, shared by zsh and bash | all |
| | `~/.config/shell/aliases.sh`: aliases, shared by zsh and bash | all |
| | `~/.config/shell/macos.sh`, `linux.sh`: environment for one OS | all |
| `zsh` | `.zshenv` (loads env.sh), `.zprofile` (macOS PATH order fix), `.zshrc` (interactive) | all |
| `bash` | `.bashrc`, `.bash_profile`: load the same env.sh and aliases.sh | all |
| `git` | `.gitconfig`, `.config/git/ignore` | all |
| `starship` | `.config/starship.toml` | all |
| `ghostty` | `.config/ghostty/config.ghostty`, backgrounds | macOS |

### Where to put a change

| Change | File |
|---|---|
| PATH folder or exported variable | `shell/.config/shell/env.sh` (or `macos.sh` / `linux.sh`) |
| Alias | `shell/.config/shell/aliases.sh` |
| zsh option, key binding, plugin, completion | `zsh/.zshrc` |
| Secret or setting for one machine only | `~/.zshrc.local` (not in git) |

### zsh load order

| File | Runs for |
|---|---|
| `~/.zshenv` -> `env.sh` | every zsh, including scripts and `ssh host cmd` |
| `/etc/zprofile`, then `~/.zprofile` -> `env.sh` again (macOS) | login shells |
| `~/.zshrc` -> `aliases.sh`, `~/.zshrc.local` | interactive shells |

## Not in this repo

- `~/.zshrc.local`, `~/.bashrc.local`: secrets (API keys) and settings for one machine only.

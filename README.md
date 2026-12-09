# dotfiles

Shell and tool config for my Mac and my Linux machine.

## Set up a machine

```sh
git clone https://github.com/iAmAdheil/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` makes symlinks from `$HOME` to the files in this repo. It moves any file in the way to `~/.dotfiles-backup/`.

## Daily use

- Edit the files where they are (`~/.zshrc`, `~/.config/starship.toml`, ...). They are symlinks into this repo.
- Commit and push from one machine. Run `git -C ~/dotfiles pull` on the other.
- Run `install.sh` again only after you add a new `link` line.

## Not in this repo

- `~/.zshrc.local` - secrets (API keys) and settings for one machine only. `.zshrc` loads it at the end.

## Layout

| Repo path | Linked to | Machines |
|---|---|---|
| `zsh/zshrc` | `~/.zshrc` | all |
| `git/gitconfig` | `~/.gitconfig` | all |
| `git/ignore` | `~/.config/git/ignore` | all |
| `starship/starship.toml` | `~/.config/starship.toml` | all |
| `ghostty/config.ghostty` | `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty` | macOS |
| `ghostty/backgrounds/` | `~/.config/ghostty/backgrounds` | macOS |

---
name: dotfiles-and-shell
description: Manage shell startup files, PATH, aliases and prompts on Linux and macOS, and version dotfiles with stow or chezmoi. USE WHEN the user asks to fix a broken shell, debug slow startup, change PS1/PROMPT or aliases, add something to PATH, set up or sync dotfiles across machines, or make a zsh/bash/fish config portable between Linux and macOS.
---

# Dotfiles and Shell Configuration

## Know which files load

The same shell reads different files depending on login vs interactive and on the OS. Guessing here is why "it works in one terminal but not another".

**bash**

| Shell kind | Files, in order (first existing wins for the login group) |
|---|---|
| Login | `/etc/profile`, then `~/.bash_profile` or `~/.bash_login` or `~/.profile` |
| Interactive non-login | `/etc/bash.bashrc` (distro), `~/.bashrc` |
| Non-interactive | neither; only `$BASH_ENV` |

macOS Terminal opens **login** shells by default, so put `[[ -f ~/.bashrc ]] && source ~/.bashrc` inside `~/.bash_profile`, or a `~/.bashrc` change will not apply in new windows.

**zsh**

| Shell kind | Files |
|---|---|
| All | `/etc/zshenv`, `~/.zshenv` |
| Login | `/etc/zprofile`, `~/.zprofile` |
| Interactive | `/etc/zshrc`, `~/.zshrc` |
| Login (after) | `/etc/zlogin`, `~/.zlogin` |

`~/.zshenv` runs for every zsh invocation including scripts, so keep it tiny and side-effect free.

**fish**: `~/.config/fish/config.fish` (and `conf.d/`).

## Debug startup

```bash
echo "$SHELL"; echo "$0"; ps -p $$ -o comm=
```

```bash
# zsh: trace which file takes time
PS4='+%N:%i> ' zsh -x -i -c exit 2>&1 | head -80
# zsh profiling
zmodload zsh/zprof; exec zsh; zprof | head
# bash
bash -x -i -c exit 2>&1 | head -80
```

A slow prompt is usually a version manager (`nvm`, `conda`, `rbenv`) sourcing on every shell. Lazy-load it or cache the result.

## PATH hygiene

```bash
echo "$PATH" | tr ':' '\n' | nl
```

- Append, do not prepend, unless you must override: `export PATH="$PATH:$HOME/.local/bin"`.
- zsh can keep it unique: `typeset -U path` before adding entries.
- After changing PATH in the current shell run `rehash` / `hash -r`.
- `command -v NAME` is the portable existence check (`which` lies under aliases and differs across distros).
- Put user binaries in `~/.local/bin` on both OSes; Homebrew uses `$(brew --prefix)/bin`.

## Aliases and functions

Aliases are fine for flags, functions for arguments.

```bash
alias ll='ls -alF'
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
```

Quote and use `--` before user-supplied paths. Do not define an alias that silently changes a destructive command (`rm`, `mv`) unless it always prompts.

## Prompt

- bash: `PS1` with `\u \h \w \$`; do not run command substitution directly in `PS1` on every render.
- zsh: `PROMPT`/`RPROMPT`; prefer a theme manager (starship, oh-my-zsh, powerlevel10k) over hand-rolled escape codes.
- Keep startup under ~200 ms; measure with `time zsh -i -c exit`.

## Portable config

Guard OS-specific lines instead of maintaining two files:

```bash
case "$(uname -s)" in
  Darwin)
    eval "$(/opt/homebrew/bin/brew shellenv)"
    alias ls='ls -G'
    ;;
  Linux)
    alias ls='ls --color=auto'
    ;;
esac
```

See the `cross-platform-shell` skill for GNU-vs-BSD command differences.

## Version dotfiles

**stow** (symlink farm, one repo, per-machine folders):

```bash
brew install stow            # macOS; dnf/apt/pacman package is also stow
cd ~/dotfiles
stow -v -t ~ shell           # symlinks shell/.zshrc -> ~/.zshrc
stow -v -D -t ~ shell        # remove
stow -v -R -t ~ shell        # restow after adding files
```

**chezmoi** (cross-platform, templates, secrets, works on both OSes):

```bash
sh -c "$(curl -fsLS get.chezmoi.io)"      # or brew install chezmoi
chezmoi init --apply git@github.com:USER/dotfiles.git
chezmoi add ~/.zshrc
chezmoi edit ~/.zshrc
chezmoi diff
chezmoi apply -v
chezmoi cd
```

Templates let one file serve both: `{{ if eq .chezmoi.os "darwin" }}...{{ end }}`.

**Never commit secrets.** Keep tokens in `~/.config/secrets/` (mode 600), a password manager, or a chezmoi encrypted file; reference them from the shell config.

After changing a dotfile, verify in a fresh login shell (`exec zsh -l`) and on the other OS before declaring it portable.

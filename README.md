
```shell
___________                  ________          __    _____.__.__
\__    ___/_______ __ __ __  \______ \   _____/  |__/ ____\__|  |   ____   ______
  |    | /  ___/  |  \  |  \  |    |  \ /  _ \   __\   __\|  |  | _/ __ \ /  ___/
  |    | \___ \|  |  /  |  /  |    `   (  <_> )  |  |  |  |  |  |_\  ___/ \___ \
  |____|/____  >____/|____/  /_______  /\____/|__|  |__|  |__|____/\___  >____  >
             \/                      \/                                \/     \/
```
# My Dotfiles

This repository contains my personal configurations for development and daily use.

## Overview

- [delta](https://github.com/dandavison/delta) - A syntax-highlighting pager for git, diff, and grep output.
- [bottom](https://github.com/ClementTsang/bottom) - alternative to `top`, interactive text-based system monitor, process viewer and process manager.
- [procs](https://github.com/dalance/procs) - alternative to `ps`, tool for getting information about processes. It provides convenient, human-readable (and colored) output format by default.
- [eza](https://github.com/eza-community/eza) - alternative to `ls`, tool for listing directory contents (the older `exa` also works).
- [bat](https://github.com/sharkdp/bat) - alternative to `cat`, tool for see files with syntax highlighting (`batcat` on Debian/Ubuntu also works).
- [Github CLI](https://cli.github.com/) - Tool for working with Github from command line (create PR, issues, etc)

- [Fish shell](https://fishshell.com/) - shell user-friendly
- [starship](https://starship.rs/) - cool shell theme
- [ASDF](https://asdf-vm.com/) - Version manager for same languages
- [Tmux](https://github.com/tmux/tmux) - Terminal multiplexer
- [Neovim](https://neovim.io/) - Modern text editor

## Installation

Works on macOS, any Linux distro and Windows. Nothing requires root except the optional package installation.

### macOS and Linux

Requires `git`, `make` and `curl`, and [fish](https://fishshell.com) 4.10.0 or newer:

```sh
curl -fsSL https://raw.githubusercontent.com/Tsugami/dotfiles/main/install.sh | sh
```

It clones the repo to `~/.dotfiles` and links the configs into your home. Anything already in place (for example an existing `~/.config/fish`) is moved to `<name>.backup.<date>` first.

To install the tools with your package manager (Homebrew, apt, dnf, pacman, zypper or apk; uses `sudo` when not root):

```sh
make -C ~/.dotfiles install-packages
```

When your distro ships a fish older than 4.10.0, `install-packages` also installs the official fish build to `~/.local/bin`, without root. To make it your login shell (needs root once):

```sh
echo ~/.local/bin/fish | sudo tee -a /etc/shells
chsh -s ~/.local/bin/fish
```

Without root, install the tools in your home instead: `~/.local/bin`, `~/.local/go` and `~/.local/nvim` are already on the PATH, and `GOROOT`, `CARGO_HOME`, `BUN_INSTALL`, `ASDF_DIR`, `JAVA_HOME` and `ANDROID_HOME` are respected when set. Put machine-specific values in `~/.env.fish`, which is loaded first and never versioned.

Set your git identity once; it goes to `~/.gitconfig`, outside the repo:

```sh
git config --global user.name "Your Name"
git config --global user.email you@example.com
```

### Windows

See [windows/README.md](windows/README.md). fish, tmux and Ghostty run inside [WSL](https://learn.microsoft.com/windows/wsl/install), using the Linux installation above.

## 🔧 Project Structure

```
.dotfiles/
├── .config/
│   ├── fish/         # fish configurations
│   ├── ghostty/      # Ghostty configuration
│   ├── git/          # Git configurations
│   └── tmux/         # Oh my tmux! copy migrated from Tsugami/.tmux (not loaded)
├── scripts/          # install, link and release scripts (POSIX sh)
├── tests/            # fish tests, run with make test
├── .github/          # release workflow
├── windows/          # PowerShell, Windows Terminal and git setup for Windows
├── install.sh        # macOS and Linux installer
└── Makefile          # setup, link, install-packages, test
```

### Fish layout

Fish's own directories, one theme per file name:

| Path | Loaded | Holds |
|---|---|---|
| `conf.d/<theme>.fish` | at startup, alphabetical | PATH, variables and abbreviations of one theme (`go.fish`, `git.fish`, `kubernetes.fish`...) |
| `functions/<name>.fish` | on first call | one function per file |
| `completions/<cmd>.fish` | on first `<Tab>` after `<cmd>` | completion of one command (`aws.fish`, `stern.fish`...) |
| `config.fish` | after `conf.d/` | prompt and key bindings |

`conf.d/00-env.fish` sources `~/.env.fish` (machine-local secrets, not versioned) and `conf.d/00-path.fish` sets the base PATH; the `00-` prefix makes them run first. `nvm.fish` and `fisher.fish` are managed by [fisher](https://github.com/jorgebucaran/fisher) through `fish_plugins`: don't edit them.

Fish functions and `conf.d/` themes are tested with [fishtape](https://github.com/jorgebucaran/fishtape), downloaded to `.cache/` on the first run:

```bash
make test
```

### Releases

Every push to `main` runs the tests and publishes a GitHub Release. The version comes from the commit messages since the last release: `feat:` bumps the minor, `type!:` or a `BREAKING CHANGE:` footer bumps the major, and anything else bumps the patch.

## 🔄 Maintenance

To update all configurations:

```bash
make setup
```

## Tmux Shortcuts

`tmux.conf` enables `allow-passthrough`, `extended-keys` and `focus-events`, so Shift+Enter and desktop notifications work in [Claude Code](https://claude.com/claude-code) inside tmux. After changing them, detach, attach again and restart Claude Code.

Prefix: `Ctrl+b` or `Ctrl+a`

### Sessions

| Shortcut | Action |
|---|---|
| `prefix + C-c` | New session |
| `prefix + C-f` | Find session |
| `prefix + BTab` | Last session |

### Windows

| Shortcut | Action |
|---|---|
| `prefix + C-h` | Previous window |
| `prefix + C-l` | Next window |
| `prefix + Tab` | Last active window |

### Panes

| Shortcut | Action |
|---|---|
| `prefix + -` | Split horizontal |
| `prefix + _` | Split vertical |
| `prefix + h/j/k/l` | Navigate panes |
| `prefix + H/J/K/L` | Resize pane |
| `prefix + <` / `>` | Swap pane |
| `prefix + +` | Maximize pane |
| `prefix + z` | Toggle zoom pane |
| `prefix + q` | Show pane indexes |

### Copy mode

| Shortcut | Action |
|---|---|
| `prefix + Enter` | Enter copy mode |
| `v` | Begin selection |
| `y` | Copy selection |
| `C-v` | Rectangle selection |

### General

| Shortcut | Action |
|---|---|
| `prefix + r` | Reload config |
| `prefix + e` | Edit local config |
| `prefix + m` | Toggle mouse |
| `prefix + t` | Clock |

## FAQ

### Unzip ssh folder

if you unzipped your `.ssh` folder from the FAT formatted pendrive, It's the permissions would not have been kept, you would need to run:

```sh
sudo chmod -R 700 "$HOME/.ssh"; chmod -R 600 "$HOME/.ssh";
```

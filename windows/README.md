## Installation

fish, tmux and Ghostty don't run natively on Windows. To use them, install [WSL](https://learn.microsoft.com/windows/wsl/install) and follow the Linux installation in the [main README](../README.md) inside it. The steps below set up PowerShell, Windows Terminal, git and starship.

1. Install [Chocolatey](https://chocolatey.org/).
2. Run this command in PowerShell as administrator

```powershell
Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/Tsugami/dotfiles/main/windows/install.ps1'))
```

To install Windows dependents, run the [`deps.ps1`](https://github.com/Tsugami/dotfiles/blob/main/windows/deps.ps1):

```powershell
. deps.ps1
```

You should run [`bootstrap.ps1`](https://github.com/Tsugami/dotfiles/blob/main/windows/bootstrap.ps1) to update something:

```powershell
. bootstrap.ps1
```

## Overview

- [nvm-windows](https://github.com/coreybutler/nvm-windows) Manage multiple installations of node.js on a Windows machine.
- [chocolatey](https://chocolatey.org/) The package manager for Windows.
  - [vscode](https://code.visualstudio.com/) IDE for multi languages.
  - [git](https://git-scm.com/) Version control system for tracking changes in files and coordinating the work.
  - [Windows Terminal](https://apps.microsoft.com/store/detail/windows-terminal/9N0DX20HK701?hl=pt-br&gl=BR) The modern terminal for Windows.

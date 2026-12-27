#Requires -RunAsAdministrator

if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
  throw "choco was not found in PATH (expected the Chocolatey package manager, see https://chocolatey.org/install)"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  choco install git.install --limit-output -params '"/GitAndUnixToolsOnPath /NoShellIntegration /NoGuiHereIntegration /WindowsTerminalProfile"'
}

$DotfilesDir = Join-Path $env:USERPROFILE '.dotfiles'

if (Test-Path $DotfilesDir) {
  Write-Host "$DotfilesDir already exists; to update it, run: . $DotfilesDir\windows\bootstrap.ps1"
  return
}

git clone https://github.com/Tsugami/dotfiles.git $DotfilesDir
. (Join-Path $DotfilesDir 'windows\bootstrap.ps1')

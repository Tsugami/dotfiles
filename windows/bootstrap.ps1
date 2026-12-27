$DotfilesDir = Join-Path $env:USERPROFILE '.dotfiles'
$ProfileDir = Split-Path -Parent $PROFILE
$ConfigDir = Join-Path $env:USERPROFILE '.config'
$DevelopmentDir = Join-Path $env:USERPROFILE 'Documents\development'
$TerminalDirs = @(
  (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState'),
  (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal')
)

foreach ($Dir in @($ProfileDir, $ConfigDir, $DevelopmentDir) + $TerminalDirs) {
  New-Item $Dir -ItemType Directory -Force | Out-Null
}

Push-Location $DotfilesDir
Copy-Item -Path .config/git -Destination $ConfigDir -Recurse -Force
Copy-Item -Path .config/starship.toml -Destination $ConfigDir -Force
Copy-Item -Path windows/powershell/* -Destination $ProfileDir -Force
foreach ($Dir in $TerminalDirs) {
  Copy-Item -Path windows/window-terminal/* -Destination $Dir -Force
}
Pop-Location

$GitConfigLocal = Join-Path $env:USERPROFILE '.gitconfig'
if (-not (Test-Path $GitConfigLocal)) {
  New-Item $GitConfigLocal -ItemType File | Out-Null
  Write-Warning "git identity not set: run git config --global user.name 'Your Name'; git config --global user.email you@example.com"
}

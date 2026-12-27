#!/bin/sh
set -eu

repo_dir=$(cd "$(dirname "$0")/.." && pwd)

link_into_home() {
    source_path="$repo_dir/$1"
    target_path="$2"
    if [ -e "$target_path" ] && [ ! -L "$target_path" ]; then
        backup_path="$target_path.backup.$(date +%Y%m%d%H%M%S)"
        mv "$target_path" "$backup_path"
        echo "[INFO] moved existing $target_path to $backup_path"
    fi
    ln -sfn "$source_path" "$target_path"
}

warn_missing_git_identity() {
    [ -e "$HOME/.gitconfig" ] || touch "$HOME/.gitconfig"
    git config --global user.email >/dev/null 2>&1 && return
    echo "[WARN] git identity not set: run git config --global user.name 'Your Name' && git config --global user.email you@example.com"
}

mkdir -p "$HOME/.config"
link_into_home .config/fish "$HOME/.config/fish"
link_into_home .config/git "$HOME/.config/git"
link_into_home .config/ghostty "$HOME/.config/ghostty"
link_into_home .config/starship.toml "$HOME/.config/starship.toml"
link_into_home tmux.conf "$HOME/.tmux.conf"
warn_missing_git_identity

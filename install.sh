#!/bin/sh
set -eu

dotfiles_dir="$HOME/.dotfiles"
repo_url="https://github.com/Tsugami/dotfiles.git"

for tool in git make; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "install.sh: '$tool' is not installed (expected git and make in PATH)" >&2
        exit 1
    fi
done

if [ -d "$dotfiles_dir" ]; then
    echo "install.sh: $dotfiles_dir already exists; to update it, run: make -C $dotfiles_dir setup"
    exit 0
fi

git clone --recursive "$repo_url" "$dotfiles_dir"
make -C "$dotfiles_dir"

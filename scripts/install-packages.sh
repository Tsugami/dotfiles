#!/bin/sh
set -eu

required_packages="git fish tmux neovim"

as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
        return
    fi
    if ! command -v sudo >/dev/null 2>&1; then
        echo "install-packages: '$*' needs root, but sudo is not installed (expected root or sudo; without them, install the tools in your home, see README)" >&2
        exit 1
    fi
    sudo "$@"
}

detect_package_manager() {
    for package_manager in brew apt-get dnf pacman zypper apk; do
        if command -v "$package_manager" >/dev/null 2>&1; then
            echo "$package_manager"
            return
        fi
    done
    echo "install-packages: no supported package manager found (expected one of: brew apt-get dnf pacman zypper apk)" >&2
    exit 1
}

refresh_package_index() {
    case "$1" in
        apt-get) as_root apt-get update ;;
        pacman) as_root pacman -Syu --noconfirm ;;
        apk) as_root apk update ;;
    esac
}

install_packages() {
    package_manager="$1"
    shift
    case "$package_manager" in
        brew) brew install "$@" ;;
        apt-get) as_root apt-get install -y "$@" ;;
        dnf) as_root dnf install -y "$@" ;;
        pacman) as_root pacman -S --needed --noconfirm "$@" ;;
        zypper) as_root zypper --non-interactive install "$@" ;;
        apk) as_root apk add "$@" ;;
    esac
}

optional_packages() {
    case "$1" in
        brew) echo "gh git-delta starship claude-code" ;;
        apt-get | dnf | zypper) echo "gh git-delta starship" ;;
        pacman) echo "github-cli git-delta starship" ;;
        apk) echo "github-cli delta starship" ;;
    esac
}

package_manager=$(detect_package_manager)
refresh_package_index "$package_manager"
install_packages "$package_manager" $required_packages
for package in $(optional_packages "$package_manager"); do
    install_packages "$package_manager" "$package" || echo "[WARN] optional package '$package' is not available in $package_manager, skipped" >&2
done

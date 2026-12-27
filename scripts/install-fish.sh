#!/bin/sh
set -eu

fish_version="4.10.0"
install_dir="${FISH_INSTALL_DIR:-$HOME/.local/bin}"

fail() {
    echo "install-fish: $1" >&2
    exit 1
}

is_supported() {
    command -v "$1" >/dev/null 2>&1 || return 1
    installed=$("$1" --no-config -c "echo \$version" 2>/dev/null) || return 1
    printf '%s\n' "$installed" | awk -F. -v minimum="$fish_version" '{
        split(minimum, required, ".")
        for (i = 1; i <= 3; i++) {
            if ($i + 0 > required[i] + 0) exit 0
            if ($i + 0 < required[i] + 0) exit 1
        }
        exit 0
    }'
}

warn_if_not_in_path() {
    case ":$PATH:" in
        *":$install_dir:"*) ;;
        *) echo "[WARN] $install_dir is not in PATH: add it to PATH in your shell profile to use this fish" >&2 ;;
    esac
}

if is_supported fish; then
    echo "[INFO] fish $installed is already installed"
    exit 0
fi

if is_supported "$install_dir/fish"; then
    echo "[INFO] fish $installed is already installed at $install_dir/fish"
    warn_if_not_in_path
    exit 0
fi

system=$(uname -s)
[ "$system" = Linux ] || fail "fish $fish_version or newer is required, and there is no prebuilt fish for '$system' (expected Linux; on macOS run brew upgrade fish)"

machine=$(uname -m)
case "$machine" in
    x86_64 | amd64)
        arch=x86_64
        checksum=94536e26ee0edfc849ca6fa51dd43250365d3f26f17340a1d54af1749c8ffae6
        ;;
    aarch64 | arm64)
        arch=aarch64
        checksum=9565abfb3c873a542728ff9a2f9748971c9067d67362f4280fa86ae62502c5d6
        ;;
    *) fail "unsupported architecture '$machine' (expected x86_64 or aarch64)" ;;
esac

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
archive="$work_dir/fish.tar.xz"
url="https://github.com/fish-shell/fish-shell/releases/download/$fish_version/fish-$fish_version-linux-$arch.tar.xz"

curl --retry 3 -fsSL -o "$archive" "$url" || fail "could not download '$url'"
downloaded=$(sha256sum "$archive" | cut -d ' ' -f 1)
[ "$downloaded" = "$checksum" ] || fail "checksum of '$url' is '$downloaded' (expected '$checksum')"
tar -xJf "$archive" -C "$work_dir" || fail "could not extract '$archive' (expected tar with xz support: install xz)"
mkdir -p "$install_dir"
mv "$work_dir/fish" "$install_dir/fish"
is_supported "$install_dir/fish" || fail "installed '$install_dir/fish' does not run or reports fish '${installed:-}' (expected fish $fish_version or newer)"
echo "[INFO] Installed fish $installed at $install_dir/fish"
warn_if_not_in_path

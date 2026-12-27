function __dot_install_tmux_platform
    set -l os (uname -s | string lower | string replace darwin macos)
    set -l arch (uname -m | string replace aarch64 arm64)
    if not contains -- $os-$arch macos-arm64 macos-x86_64 linux-arm64 linux-x86_64
        echo "dot_install_tmux: unsupported platform '"(uname -s)-(uname -m)"' (expected macOS or Linux on arm64 or x86_64)" >&2
        return 1
    end

    echo $os-$arch
end

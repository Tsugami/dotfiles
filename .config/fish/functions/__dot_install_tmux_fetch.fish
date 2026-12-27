function __dot_install_tmux_fetch --argument-names tmux_version platform dest_dir
    set -l asset tmux-$tmux_version-$platform.tar.gz
    set -l url https://github.com/tmux/tmux-builds/releases/download/v$tmux_version/$asset

    echo "Downloading $url"
    if not curl -fsSL -o $dest_dir/$asset $url
        echo "dot_install_tmux: download failed for '$url' (expected an existing tmux-builds release asset)" >&2
        return 1
    end

    if not tar -xzf $dest_dir/$asset -C $dest_dir
        echo "dot_install_tmux: could not extract '$dest_dir/$asset' (expected a .tar.gz with the tmux binary)" >&2
        return 1
    end
end

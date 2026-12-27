function dot_install_tmux --description 'Instala em ~/.local/bin o tmux estático da última release do tmux-builds'
    set -l fallback_version 3.6a
    set -l tmux_version (tmux_latest_version; or echo $fallback_version)
    set -l platform (__dot_install_tmux_platform); or return 1
    set -l work_dir (mktemp -d)

    __dot_install_tmux_fetch $tmux_version $platform $work_dir
    and mkdir -p ~/.local/bin
    and mv $work_dir/tmux ~/.local/bin/
    set -l install_status $status

    rm -rf $work_dir
    test $install_status -eq 0; and echo "tmux $tmux_version installed in ~/.local/bin"
    return $install_status
end

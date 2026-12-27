function __dotfiles_check_fish_version --argument-names checked_version
    set -l minimum 4.10.0
    set -l required (string split . -- $minimum)
    set -l current (string match -r '^(\d+)\.(\d+)\.(\d+)' -- $checked_version)[2..4]
    if set -q current[3]
        set -l current_number (math "$current[1] * 1000000 + $current[2] * 1000 + $current[3]")
        set -l required_number (math "$required[1] * 1000000 + $required[2] * 1000 + $required[3]")
        test $current_number -ge $required_number; and return 0
    end

    echo "dotfiles: fish $checked_version is not supported (expected fish $minimum or newer; run make install-packages)" >&2
    return 1
end

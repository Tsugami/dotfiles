function __switch_kubeconfig_check_choice --argument-names choice max_choice
    if string match -qr '^[0-9]+$' -- $choice; and test $choice -ge 1 -a $choice -le $max_choice
        return 0
    end

    echo "switch_kubeconfig_path: invalid option '$choice' (expected a number from 1 to $max_choice)" >&2
    return 1
end

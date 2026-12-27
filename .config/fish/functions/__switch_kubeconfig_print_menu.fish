function __switch_kubeconfig_print_menu
    set -l active_configs (string split : -- "$KUBECONFIG")
    echo 'Select the kubeconfig:'
    for i in (seq (count $argv))
        set -l color normal
        set -l marker ''
        if contains -- $argv[$i] $active_configs
            set color green
            set marker ' (current)'
        end
        printf '%s%2d) %s%s%s\n' (set_color $color) $i (basename $argv[$i]) $marker (set_color normal)
    end
end

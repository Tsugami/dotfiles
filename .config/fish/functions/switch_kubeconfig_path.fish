function switch_kubeconfig_path --description 'Troca o KUBECONFIG da sessão por um arquivo de ~/.kube'
    set -l configs ~/.kube/*config*
    if not set -q configs[1]
        echo "switch_kubeconfig_path: no file matches '$HOME/.kube/*config*' (expected at least one kubeconfig)" >&2
        return 1
    end

    set configs (printf '%s\n' $configs | sort)
    __switch_kubeconfig_print_menu $configs
    read -l -P 'Enter the number: ' choice
    __switch_kubeconfig_check_choice "$choice" (count $configs); or return 1

    set -gx KUBECONFIG $configs[$choice]
    echo "KUBECONFIG switched to: $KUBECONFIG"
end

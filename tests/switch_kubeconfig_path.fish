source (status dirname)/support/setup.fish

mkdir -p ~/.kube
touch ~/.kube/config ~/.kube/config-work ~/.kube/notes.txt

@test "aceita número dentro da faixa" (__switch_kubeconfig_check_choice 2 3; echo $status) = 0
@test "recusa número fora da faixa" (__switch_kubeconfig_check_choice 4 3 2>/dev/null; echo $status) = 1
@test "recusa zero" (__switch_kubeconfig_check_choice 0 3 2>/dev/null; echo $status) = 1
@test "recusa entrada vazia" (__switch_kubeconfig_check_choice '' 3 2>/dev/null; echo $status) = 1
@test "erro mostra o valor recebido e a faixa esperada" (__switch_kubeconfig_check_choice abc 3 2>&1) = "switch_kubeconfig_path: invalid option 'abc' (expected a number from 1 to 3)"

set -gx KUBECONFIG ~/.kube/config
@test "menu marca o kubeconfig em uso" (__switch_kubeconfig_print_menu ~/.kube/config ~/.kube/config-work | string replace -ra $terminal_codes_pattern '' | string match -e current) = " 1) config (current)"

set -l menu_lines (echo 2 | switch_kubeconfig_path | string replace -ra $terminal_codes_pattern '' | string match -r '^ *\d+\) .*')
@test "lista só arquivos com config no nome, em ordem" "$menu_lines" = " 1) config (current)  2) config-work"
@test "troca o KUBECONFIG para o arquivo escolhido" $KUBECONFIG = ~/.kube/config-work

echo 9 | switch_kubeconfig_path >/dev/null 2>&1
@test "opção inválida não altera o KUBECONFIG" $KUBECONFIG = ~/.kube/config-work

mkdir -p $TMPDIR/empty-home
@test "sem kubeconfig em ~/.kube, falha e diz o padrão procurado" (HOME=$TMPDIR/empty-home switch_kubeconfig_path 2>&1) = "switch_kubeconfig_path: no file matches '$TMPDIR/empty-home/.kube/*config*' (expected at least one kubeconfig)"

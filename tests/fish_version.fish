source (status dirname)/support/setup.fish

@test "fish 4.10.0 é suportado, sem mensagem" (__dotfiles_check_fish_version 4.10.0 2>&1; echo $status) = 0
@test "patch, minor e major acima do mínimo são suportados" (for v in 4.10.1 4.11.0 5.0.0; __dotfiles_check_fish_version $v; echo $status; end | string join ,) = 0,0,0
@test "build de desenvolvimento do 4.10 é suportado" (__dotfiles_check_fish_version 4.10.0-12-gabcdef; echo $status) = 0
@test "fish 4.9.3 não é suportado e a mensagem mostra a versão" (__dotfiles_check_fish_version 4.9.3 2>&1) = "dotfiles: fish 4.9.3 is not supported (expected fish 4.10.0 or newer; run make install-packages)"
@test "minor maior não compensa major menor" (__dotfiles_check_fish_version 3.99.0 2>/dev/null; echo $status) = 1
@test "texto que não é versão não é suportado" (__dotfiles_check_fish_version abc 2>/dev/null; echo $status) = 1

set -l installer_version (string match -r '^fish_version="([^"]+)"' <(status dirname)/../scripts/install-fish.sh)[2]
@test "a versão que o install-fish.sh instala é suportada" (__dotfiles_check_fish_version $installer_version 2>&1; echo $status) = 0

set -l startup_check (env HOME=$HOME (status fish-path) --no-config -i -c "function __dotfiles_check_fish_version; echo checked \$argv; end; source $conf_d_dir/dotfiles.fish" 2>&1 | string replace -ra $terminal_codes_pattern '')
@test "shell interativo confere a versão do fish ao iniciar" "$startup_check" = "checked $version"
set -l script_check (env HOME=$HOME (status fish-path) --no-config -c "function __dotfiles_check_fish_version; echo checked \$argv; end; source $conf_d_dir/dotfiles.fish" 2>&1)
@test "script não interativo não confere a versão" -z "$script_check"

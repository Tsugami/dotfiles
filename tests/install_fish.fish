set -g install_fish (path resolve (status dirname)/../scripts/install-fish.sh)
set -g fish_url https://github.com/fish-shell/fish-shell/releases/download/4.10.0/fish-4.10.0

mkdir -p ~/fakebin ~/.local/bin
for command in fish uname curl
    cp (status dirname)/support/fake_$command ~/fakebin/$command
end
set -gx PATH ~/fakebin $PATH
set -gx FAKE_CURL_LOG $TMPDIR/curl.log
set -gx FAKE_UNAME_KERNEL Linux
set -gx FAKE_UNAME_MACHINE x86_64

function run_installer --argument-names path_fish_version
    rm -f $FAKE_CURL_LOG ~/fakebin/fish-version
    touch $FAKE_CURL_LOG
    test -n "$path_fish_version"; and echo $path_fish_version >~/fakebin/fish-version
    $install_fish 2>&1
end

@test "fish suportado no PATH não baixa nada" (run_installer 4.10.0) = "[INFO] fish 4.10.0 is already installed"
@test "o download só acontece quando o fish é antigo" (count (cat $FAKE_CURL_LOG)) -eq 0

run_installer 3.6.0 >/dev/null
@test "fish antigo baixa o build oficial para x86_64" (cat $FAKE_CURL_LOG) = $fish_url-linux-x86_64.tar.xz

run_installer "" >/dev/null
@test "sem fish nenhum também baixa o build oficial" (cat $FAKE_CURL_LOG) = $fish_url-linux-x86_64.tar.xz

set FAKE_UNAME_MACHINE arm64
run_installer 3.6.0 >/dev/null
@test "arm64 usa o asset aarch64" (cat $FAKE_CURL_LOG) = $fish_url-linux-aarch64.tar.xz

@test "checksum diferente falha com a soma esperada" (run_installer 3.6.0 | string replace -r "is '[0-9a-f]+'" "is '<soma>'") = "install-fish: checksum of '$fish_url-linux-aarch64.tar.xz' is '<soma>' (expected '9565abfb3c873a542728ff9a2f9748971c9067d67362f4280fa86ae62502c5d6')"
@test "checksum diferente não instala nada" ! -e ~/.local/bin/fish

set FAKE_UNAME_MACHINE riscv64
@test "arquitetura sem build falha e mostra o valor" (run_installer 3.6.0) = "install-fish: unsupported architecture 'riscv64' (expected x86_64 or aarch64)"

set FAKE_UNAME_KERNEL Darwin
@test "macOS com fish antigo pede brew upgrade" (run_installer 4.9.3) = "install-fish: fish 4.10.0 or newer is required, and there is no prebuilt fish for 'Darwin' (expected Linux; on macOS run brew upgrade fish)"

cp (status dirname)/support/fake_fish ~/.local/bin/fish
echo 4.10.0 >~/.local/bin/fish-version
set -l reused_output (run_installer 3.6.0)
@test "fish já instalado em ~/.local/bin não é baixado de novo" "$reused_output[1]" = "[INFO] fish 4.10.0 is already installed at $HOME/.local/bin/fish"
@test "avisa quando ~/.local/bin não está no PATH" "$reused_output[2]" = "[WARN] $HOME/.local/bin is not in PATH: add it to PATH in your shell profile to use this fish"
@test "FISH_INSTALL_DIR troca a pasta de instalação" (FISH_INSTALL_DIR=$HOME/nowhere run_installer 3.6.0) = "install-fish: fish 4.10.0 or newer is required, and there is no prebuilt fish for 'Darwin' (expected Linux; on macOS run brew upgrade fish)"

source (status dirname)/support/setup.fish
source (status dirname)/support/fake_curl.fish
source (status dirname)/support/fake_uname.fish

@test "macOS vira macos no nome do asset, não Darwin" (__dot_install_tmux_platform) = macos-arm64

set fake_uname_kernel Linux
set fake_uname_machine aarch64
@test "Linux ARM vira linux-arm64, não aarch64" (__dot_install_tmux_platform) = linux-arm64

set fake_uname_kernel FreeBSD
set fake_uname_machine amd64
@test "plataforma sem build falha e mostra o valor recebido" (__dot_install_tmux_platform 2>&1) = "dot_install_tmux: unsupported platform 'FreeBSD-amd64' (expected macOS or Linux on arm64 or x86_64)"

set fake_uname_kernel Darwin
set fake_uname_machine arm64
mkdir -p $TMPDIR/fixture $TMPDIR/fetch
printf '#!/bin/sh\n' >$TMPDIR/fixture/tmux
chmod +x $TMPDIR/fixture/tmux
tar -czf $TMPDIR/tmux-asset.tar.gz -C $TMPDIR/fixture tmux
echo 'Not Found' >$TMPDIR/not-a-tarball

set fake_curl_payload $TMPDIR/not-a-tarball
@test "download que não é tar.gz falha em vez de seguir adiante" (__dot_install_tmux_fetch 3.6a macos-arm64 $TMPDIR/fetch >/dev/null 2>&1; echo $status) = 1

set fake_curl_payload $TMPDIR/tmux-asset.tar.gz
set fake_curl_body '{"tag_name":"v3.8a"}'
dot_install_tmux >/dev/null
@test "instala o binário executável em ~/.local/bin" -x ~/.local/bin/tmux
@test "baixa a última versão no nome de asset do tmux-builds" $fake_curl_urls[-1] = https://github.com/tmux/tmux-builds/releases/download/v3.8a/tmux-3.8a-macos-arm64.tar.gz

set fake_curl_body ''
dot_install_tmux >/dev/null 2>&1
@test "usa a 3.6a quando a API do GitHub não responde" $fake_curl_urls[-1] = https://github.com/tmux/tmux-builds/releases/download/v3.6a/tmux-3.6a-macos-arm64.tar.gz

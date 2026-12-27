source (status dirname)/support/setup.fish
source (status dirname)/support/fake_curl.fish

set fake_curl_body '{"tag_name":"v3.8a"}'
@test "devolve a versão sem o v da tag" (tmux_latest_version) = 3.8a
@test "consulta o tmux-builds, de onde o binário é baixado" $fake_curl_urls[-1] = https://api.github.com/repos/tmux/tmux-builds/releases/latest

set fake_curl_body '{"message":"API rate limit exceeded"}'
@test "resposta sem tag falha" (tmux_latest_version 2>/dev/null; echo $status) = 1
@test "erro mostra a tag recebida e o formato esperado" (tmux_latest_version 2>&1) = "tmux_latest_version: unexpected tag '' from https://api.github.com/repos/tmux/tmux-builds/releases/latest (expected something like v3.8a)"

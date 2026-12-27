source (status dirname)/support/setup.fish

mkdir -p ~/.local/go/bin ~/custom-go/bin ~/gobin ~/gopath/bin
cp (status dirname)/support/fake_go ~/.local/go/bin/go
cp (status dirname)/support/fake_go ~/custom-go/bin/go

set -l print_path 'string join \n -- $PATH'

set -l default_path (eval_after_conf_d go $print_path)
@test "Go instalado na home, sem root, entra no PATH" (contains --index -- ~/.local/go/bin $default_path; or echo 0) -gt 0

set -l custom_path (eval_after_conf_d go $print_path GOROOT=$HOME/custom-go)
@test "GOROOT configurado vem antes de ~/.local/go" (contains --index -- ~/custom-go/bin $custom_path; or echo 99) -lt (contains --index -- ~/.local/go/bin $custom_path; or echo 0)

set -l gobin_path (eval_after_conf_d go $print_path FAKE_GO_GOBIN=$HOME/gobin)
@test "GOBIN configurado entra no PATH" (contains --index -- ~/gobin $gobin_path; or echo 0) -gt 0

set -l gopath_path (eval_after_conf_d go $print_path FAKE_GO_GOPATH=$HOME/gopath)
@test "sem GOBIN, os binários de go install vêm de GOPATH/bin" (contains --index -- ~/gopath/bin $gopath_path; or echo 0) -gt 0

@test "GOBIN vazio não coloca o diretório atual no PATH" (contains -- . $gopath_path; and echo presente; or echo ausente) = ausente

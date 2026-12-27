source (status dirname)/support/setup.fish

set -l completion_file (path resolve (status dirname)/../.config/fish/completions/terragrunt.fish)
mkdir -p ~/elsewhere/bin
cp (status dirname)/support/fake_terragrunt ~/elsewhere/bin/terragrunt

set -l completions (env PATH=$HOME/elsewhere/bin (status fish-path) --no-config -c "source $completion_file; complete -C 'terragrunt '")
@test "completa com o terragrunt do PATH, instalado fora de ~/.terragrunt" "$completions" = "apply init plan"

set -l without_terragrunt (env PATH=$HOME/fakebin (status fish-path) --no-config -c "source $completion_file; complete -C 'terragrunt '" 2>&1)
@test "sem terragrunt instalado, não completa nem mostra erro" (count $without_terragrunt) -eq 0

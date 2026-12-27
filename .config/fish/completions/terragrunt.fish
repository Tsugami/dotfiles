function __complete_terragrunt
    command -q terragrunt; or return
    set -l current_token (commandline -ct)
    set -lx COMP_LINE (commandline -cp)
    test -z "$current_token"; and set COMP_LINE "$COMP_LINE "
    command terragrunt
end

complete -f -c terragrunt -a "(__complete_terragrunt)"

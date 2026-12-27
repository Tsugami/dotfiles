set --prepend fish_function_path (path resolve (status dirname)/../../.config/fish/functions)

set --global terminal_codes_pattern '\e\[[0-9;]*[A-Za-z]'
set --global conf_d_dir (path resolve (status dirname)/../../.config/fish/conf.d)

function eval_after_conf_d --argument-names conf_name expression
    set -l env_assignments $argv[3..]
    mkdir -p ~/fakebin
    env -i HOME=$HOME PATH=$HOME/fakebin $env_assignments (status fish-path) --no-config -c "source $conf_d_dir/$conf_name.fish; $expression"
end

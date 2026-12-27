set -l cargo_home ~/.cargo
set -q CARGO_HOME; and set cargo_home $CARGO_HOME
test -f $cargo_home/env.fish; and source $cargo_home/env.fish

if status is-interactive
    abbr -a c cargo
end

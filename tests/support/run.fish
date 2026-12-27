set -l fishtape_file $argv[1]
set -l fish_release (string split . -- $version)
if test $fish_release[1] -lt 3; or test $fish_release[1] -eq 3 -a $fish_release[2] -lt 5
    echo "make test: fish $version is too old (expected fish 3.5 or newer, required by fishtape)" >&2
    exit 1
end

source $fishtape_file
fishtape (path resolve (status dirname)/..)/*.fish

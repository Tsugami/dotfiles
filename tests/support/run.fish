source (status dirname)/../../.config/fish/functions/__dotfiles_check_fish_version.fish
__dotfiles_check_fish_version $version; or exit 1

source $argv[1]
fishtape (path resolve (status dirname)/..)/*.fish

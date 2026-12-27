set -q DOTFILES; or set -gx DOTFILES ~/.dotfiles
set -q DEV_HOME; or set -gx DEV_HOME ~/development
set -gx SHELL_NAME fish
set -gx SHELL_PATH (command -v fish)

test -d $DEV_HOME; or mkdir -p $DEV_HOME

if status is-interactive
    abbr -a dev 'cd $DEV_HOME'
    abbr -a dotfiles 'cd $DOTFILES'
end

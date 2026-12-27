for editor in vim nvim vi nano
    set -q EDITOR; and break
    command -q $editor; and set -gx EDITOR $editor
end

fish_add_path --path --append ~/.local/nvim/bin /opt/nvim/bin

if status is-interactive
    abbr -a v nvim
end

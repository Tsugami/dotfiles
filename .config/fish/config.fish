if status is-interactive
    if command -q starship
        starship init fish | source
    end

    bind \ce edit_command_buffer
end

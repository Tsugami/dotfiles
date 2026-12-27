if status is-interactive
    if command -q starship
        starship init fish | source
    end

    bind \ce edit_command_buffer
end

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

# opencode
fish_add_path /home/baiacu/.opencode/bin

# cargo
if test -f "$HOME/.cargo/env.fish"
    source "$HOME/.cargo/env.fish"
end

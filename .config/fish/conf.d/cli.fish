if command -q eza
    alias ls 'eza --icons'
else if command -q exa
    alias ls 'exa --icons'
end

if command -q bat
    alias cat 'bat --style=auto'
else if command -q batcat
    alias cat 'batcat --style=auto'
end

if command -q procs
    alias ps procs
end

if command -q btm
    alias top btm
end

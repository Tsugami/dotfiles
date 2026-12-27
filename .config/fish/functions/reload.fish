function reload --description 'Atualiza os dotfiles e reinicia o fish'
    cd $DOTFILES; or return
    git pull; or return
    make setup; or return
    exec fish
end

if command -q asdf; and test -d $ASDF_DIR/plugins/golang
    set -l go_install (asdf where golang)
    set -gx GOPATH $go_install/packages
    set -gx GOROOT $go_install/go
    test -f $ASDF_DIR/plugins/golang/set-env.fish
    and source $ASDF_DIR/plugins/golang/set-env.fish
end

fish_add_path --path --append $GOROOT/bin ~/.local/go/bin /usr/local/go/bin

if command -q go
    set -l go_env (go env GOBIN GOPATH)
    test -n "$go_env[1]"; and fish_add_path --path --append $go_env[1]
    fish_add_path --path --append $go_env[2]/bin
end

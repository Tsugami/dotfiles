if command -q asdf; and test -d $ASDF_DIR/plugins/java
    set -gx JAVA_HOME (asdf where java)
end

fish_add_path --path --append $JAVA_HOME/bin

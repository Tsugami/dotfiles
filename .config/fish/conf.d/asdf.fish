set -q ASDF_DIR; or set -gx ASDF_DIR ~/.asdf

set -l asdf_data_dir $ASDF_DIR
set -q ASDF_DATA_DIR; and set asdf_data_dir $ASDF_DATA_DIR
fish_add_path --path $asdf_data_dir/shims

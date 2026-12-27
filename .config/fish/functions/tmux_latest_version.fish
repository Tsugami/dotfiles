function tmux_latest_version --description 'Versão da última release do tmux-builds, sem o v'
    set -l api_url https://api.github.com/repos/tmux/tmux-builds/releases/latest
    set -l tag (curl -fsS $api_url | string replace -rf '.*"tag_name": *"([^"]*)".*' '$1')
    if not string match -qr '^v[0-9]' -- "$tag"
        echo "tmux_latest_version: unexpected tag '$tag' from $api_url (expected something like v3.8a)" >&2
        return 1
    end

    string replace -r '^v' '' -- $tag
end

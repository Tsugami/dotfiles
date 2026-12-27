#!/bin/sh
set -eu

script_dir=$(cd "$(dirname "$0")" && pwd)
retry_delay="${PUBLISH_RETRY_DELAY:-5}"

version_tags() {
    git tag --list --sort=-v:refname "$@" 'v*' | grep -E '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
}

version_at_head() {
    version_tags --points-at HEAD | head -n 1
}

previous_version() {
    version_tags --merged HEAD | grep -vxF "$1" | head -n 1
}

compute_version() {
    previous=$(previous_version "")
    if [ -z "$previous" ]; then
        version=$("$script_dir/next-version.sh" </dev/null)
    else
        version=$(git log --format=%B "$previous..HEAD" | "$script_dir/next-version.sh" "$previous")
    fi
    while git rev-parse -q --verify "refs/tags/$version" >/dev/null; do
        version=$(printf '' | "$script_dir/next-version.sh" "$version")
    done
    echo "$version"
}

write_release_notes() {
    previous=$(previous_version "$1")
    if [ -z "$previous" ]; then
        git log --format='- %s (%h)' HEAD
        return
    fi
    git log --format='- %s (%h)' "$previous..HEAD"
}

publish_release() {
    for attempt in 1 2 3; do
        gh release view "$1" >/dev/null 2>&1 && return 0
        gh release create "$1" --target "$(git rev-parse HEAD)" --title "$1" --notes-file "$2" && return 0
        sleep $((attempt * retry_delay))
    done
    echo "publish-release: could not create release '$1' after 3 attempts (expected gh release create to succeed; check that the job has contents: write)" >&2
    return 1
}

main() {
    version=$(version_at_head)
    [ -n "$version" ] || version=$(compute_version)
    if gh release view "$version" >/dev/null 2>&1; then
        echo "Release $version already exists, nothing to do"
        return 0
    fi
    notes_file=$(mktemp)
    trap 'rm -f "$notes_file"' EXIT
    write_release_notes "$version" >"$notes_file"
    publish_release "$version" "$notes_file"
    echo "Released $version"
}

main "$@"

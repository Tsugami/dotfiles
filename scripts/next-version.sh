#!/bin/sh
set -eu

first_version="v1.0.0"

fail() {
    echo "next-version: $1" >&2
    exit 1
}

bump_kind() {
    if printf '%s\n' "$1" | grep -Eq '^[a-zA-Z]+(\([^)]*\))?!:|^BREAKING[ -]CHANGE:'; then
        echo major
    elif printf '%s\n' "$1" | grep -Eq '^feat(\([^)]*\))?:'; then
        echo minor
    else
        echo patch
    fi
}

bump_version() {
    version="$1"
    printf '%s\n' "$version" | grep -Eq '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$' ||
        fail "invalid version '$version' (expected vMAJOR.MINOR.PATCH without leading zeros, like v1.2.3)"
    numbers=${version#v}
    major=${numbers%%.*}
    minor_and_patch=${numbers#*.}
    minor=${minor_and_patch%%.*}
    patch=${minor_and_patch#*.}
    case "$2" in
        major) echo "v$((major + 1)).0.0" ;;
        minor) echo "v$major.$((minor + 1)).0" ;;
        patch) echo "v$major.$minor.$((patch + 1))" ;;
    esac
}

if [ $# -eq 0 ]; then
    echo "$first_version"
    exit 0
fi

bump_version "$1" "$(bump_kind "$(cat)")"

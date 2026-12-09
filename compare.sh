#!/usr/bin/env bash
set -eu

changes_only=0
if [[ "$#" -eq 3 && "$1" == --changes-only ]]; then
    changes_only=1
    shift
fi
if [ "$#" -ne 2 ]; then
    printf '%s\n' 'Usage: bash compare.sh [--changes-only] previous.tsv current.tsv' >&2
    exit 2
fi

manifest_path() {
    if [[ ( "$OSTYPE" == msys* || "$OSTYPE" == cygwin* ) && "$1" =~ ^[A-Za-z]: ]]; then
        cygpath -u -- "$1"
    elif [[ "$1" == /* ]]; then
        printf '%s\n' "$1"
    else
        printf './%s\n' "$1"
    fi
}

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
previous=$(manifest_path "$1")
current=$(manifest_path "$2")
if [[ ! -f "$previous" || ! -f "$current" ]]; then
    printf '%s\n' 'Both manifests must be regular files.' >&2
    exit 2
fi
export LC_ALL=C

if ! changes=$(awk -v changes_only="$changes_only" -f "$script_dir/compare.awk" edition=previous "$previous" edition=current "$current"); then
    exit 2
fi
printf 'Status\tPrevious path\tCurrent path\n'
if [ -n "$changes" ]; then
    printf '%s\n' "$changes" | sort
fi

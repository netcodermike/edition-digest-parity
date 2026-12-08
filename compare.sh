#!/usr/bin/env bash
set -eu

if [ "$#" -ne 2 ] || [ ! -f "$1" ] || [ ! -f "$2" ]; then
    printf '%s\n' 'Usage: bash compare.sh previous.tsv current.tsv' >&2
    exit 2
fi

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
case "$1" in /*) previous=$1 ;; *) previous=./$1 ;; esac
case "$2" in /*) current=$2 ;; *) current=./$2 ;; esac
export LC_ALL=C

if ! changes=$(awk -f "$script_dir/compare.awk" edition=previous "$previous" edition=current "$current"); then
    exit 2
fi
printf 'Status\tPrevious path\tCurrent path\n'
if [ -n "$changes" ]; then
    printf '%s\n' "$changes" | sort
fi

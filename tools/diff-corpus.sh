#!/usr/bin/env bash
# Diff the Blood parser against the Go parser on every .php file under a directory:
#   tools/diff-corpus.sh <version> <dir>
set -euo pipefail

version=$1
dir=$2
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

(cd "$root/tools/go-oracle" && go build -o "$work/go-oracle" .)
(cd "$root" && blood build php_parser.main -o "$work/php_parser" >/dev/null)

mapfile -d '' files < <(find "$dir" -name '*.php' -type f -print0)
printf '%s\0' "${files[@]}" | xargs -0 -n 2000 "$work/go-oracle" "$version" "$work/go"
printf '%s\0' "${files[@]}" | xargs -0 -n 500 -P "$(nproc)" "$work/php_parser" dump "$version" "$work/blood"

if diff -rq "$work/go" "$work/blood" > "$work/diff.txt"; then
    echo "all ${#files[@]} files match"
else
    echo "$(wc -l < "$work/diff.txt") of ${#files[@]} outputs differ:"
    head -50 "$work/diff.txt"
    exit 1
fi

#!/usr/bin/env bash
# Parse every fixture and compare the dump and errors with the Go parser's,
# recorded by php-parser-in-rust's tools/go-oracle:
#   tests/fixtures.sh [kind] [filter]
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
kind=${1:-php8}
filter=${2:-}
bin="$root/target/php_parser"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

mkdir -p "$root/target"
(cd "$root" && blood build php_parser.main -o "$bin" >/dev/null)

pass=0
fail=0
failed=()
# group fixtures by version, one process per version
for version in $(cat "$root"/tests/fixtures/$kind/*.meta | sed -n 's/^version: //p' | sort -u); do
    files=()
    for meta in $(grep -l "^version: $version\$" "$root"/tests/fixtures/$kind/*.meta); do
        php=${meta%.meta}.php
        [[ -z $filter || $php == *$filter* ]] && files+=("$php")
    done
    [[ ${#files[@]} -eq 0 ]] && continue
    printf '%s\0' "${files[@]}" | xargs -0 -n 200 "$bin" dump "$version" "$out" 2>/dev/null || true
    for php in "${files[@]}"; do
        base=${php%.php}
        name=$(basename "$base")
        if cmp -s "$base.dump" "$out/$name.dump" && cmp -s "$base.meta" "$out/$name.meta"; then
            pass=$((pass + 1))
        else
            fail=$((fail + 1))
            failed+=("$name")
        fi
    done
done

if [[ ${#failed[@]} -gt 0 ]]; then
    printf '%s\n' "${failed[@]}" > "$root/target/failed-$kind.txt"
fi
echo "$kind: $pass passed, $fail failed"
[[ $fail -eq 0 ]]

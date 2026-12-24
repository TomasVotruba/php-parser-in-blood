#!/usr/bin/env bash
# Print every php8 fixture the Go parser reads without errors back as PHP and
# require the source byte for byte: tests/printer.sh [filter]
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
filter=${1:-}
bin="$root/target/php_parser"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

mkdir -p "$root/target"
(cd "$root" && blood build php_parser.main -o "$bin" >/dev/null)

# empty heredocs: like Go, the parser drops the first byte of the closing label
skip=" x4dca1df5a81d5151 x889d96b9c74c57c6 xc13fff94789be801 xdc55c6e11aab1c98 "

pass=0
fail=0
failed=()
for meta in "$root"/tests/fixtures/php8/*.meta; do
    grep -q '^error' "$meta" && continue
    php=${meta%.meta}.php
    [[ $skip == *" $(basename "$php" .php) "* ]] && continue
    [[ -n $filter && $php != *$filter* ]] && continue
    version=$(sed -n 's/^version: //p' "$meta")
    if "$bin" print "$version" "$php" > "$out/got" 2>/dev/null && cmp -s "$php" "$out/got"; then
        pass=$((pass + 1))
    else
        fail=$((fail + 1))
        failed+=("$(basename "$php")")
    fi
done

if [[ ${#failed[@]} -gt 0 ]]; then
    printf '%s\n' "${failed[@]}" > "$root/target/failed-printer.txt"
fi
echo "printer: $pass passed, $fail failed"
[[ $fail -eq 0 ]]

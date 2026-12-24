#!/usr/bin/env bash
# Build an optimized php_parser with thin LTO and PGO, trained by parsing the .php files of a corpus:
#   tools/build-release.sh <out> [train-dir]
# train-dir defaults to tests/fixtures/php8; a larger corpus gives a better profile.
set -euo pipefail

out=$(realpath -m "$1")
root=$(cd "$(dirname "$0")/.." && pwd)
train=${2:-$root/tests/fixtures/php8}
# llvm-profdata of the clang that Blood compiles with
major=$(clang --version | sed -n 's/.*clang version \([0-9]*\).*/\1/p' | head -1)
profdata=$(command -v "llvm-profdata-$major" || command -v llvm-profdata)
pgo="$root/target/pgo"

rm -rf "$pgo"
cd "$root"
blood build php_parser.main --lto thin --pgo "generate=$pgo" -o "$pgo/php_parser" >/dev/null
"$pgo/php_parser" bench "$train" 3 >/dev/null
"$profdata" merge -o "$pgo/merged.profdata" "$pgo"/*.profraw
blood build php_parser.main --lto thin --pgo "use=$pgo/merged.profdata" -o "$out" >/dev/null

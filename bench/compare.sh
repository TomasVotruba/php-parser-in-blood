#!/usr/bin/env bash
# Parse every .php file of a corpus with php-parser-in-blood, php-parser-in-rust and
# php-parser-in-go, and print a markdown table of average wall-clock and peak memory:
#   bench/compare.sh <dir> [runs] [pgo-train-dir]
# The Blood binary is built with thin LTO and PGO, see tools/build-release.sh.
set -euo pipefail

dir=$1
runs=${2:-5}
root=$(cd "$(dirname "$0")/.." && pwd)
bin="$root/target/bench"
mkdir -p "$bin"

"$root/tools/build-release.sh" "$bin/blood" ${3:+"$3"}

if [ ! -f "$bin/php-parser-in-rust/Cargo.toml" ]; then
    rm -rf "$bin/php-parser-in-rust"
    git clone --quiet --depth 1 https://github.com/rectorphp/php-parser-in-rust "$bin/php-parser-in-rust"
fi
cargo build --release --quiet --manifest-path "$bin/php-parser-in-rust/Cargo.toml" --bin benchmark
cp "$bin/php-parser-in-rust/target/release/benchmark" "$bin/rust"

if [ ! -f "$bin/php-parser-in-go/go.mod" ]; then
    rm -rf "$bin/php-parser-in-go"
    git clone --quiet --depth 1 https://github.com/rectorphp/php-parser-in-go "$bin/php-parser-in-go"
fi
(cd "$bin/php-parser-in-go" && go build -o "$bin/go" ./benchmark)

# average wall-clock in ms, as reported by the benchmark itself
average() {
    total=0
    for _ in $(seq 1 "$runs"); do
        ms=$("$@" | awk '{print $5}')
        total=$((total + ms))
    done
    echo $((total / runs))
}

# peak resident set size in MB of a single run
peak_memory() {
    /usr/bin/time -v "$@" 2> "$bin/mem.log" > /dev/null
    awk '/Maximum resident set size/{printf "%d", $NF/1024}' "$bin/mem.log"
}

files=$("$bin/rust" "$dir" | awk '{print $2}')

echo "Parsing $files files on $(nproc) cores, average over $runs runs."
echo ""
echo "| Parser | Avg | Peak mem |"
echo "|:-------|----:|---------:|"
for parser in blood rust go; do
    case $parser in
        blood) name="php-parser-in-blood"; cmd=("$bin/blood" bench "$dir") ;;
        rust) name="[php-parser-in-rust](https://github.com/rectorphp/php-parser-in-rust)"; cmd=("$bin/rust" "$dir") ;;
        go) name="[php-parser-in-go](https://github.com/rectorphp/php-parser-in-go)"; cmd=("$bin/go" "$dir") ;;
    esac
    echo "| $name | $(average "${cmd[@]}") ms | $(peak_memory "${cmd[@]}") MB |"
done

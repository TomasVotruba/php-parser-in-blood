#!/usr/bin/env bash
# Time php-parser-in-blood and php-parser-in-rust on 1, 2, 4, ... cores of a corpus, best of `runs`:
#   bench/scaling.sh <dir> [runs]
# Uses the binaries bench/compare.sh builds in target/bench.
set -euo pipefail

dir=$1
runs=${2:-3}
bin="$(cd "$(dirname "$0")/.." && pwd)/target/bench"
cores=$(nproc)

# best wall-clock in ms, as reported by the benchmark itself
best() {
    for _ in $(seq 1 "$runs"); do "$@" | awk '{print $5}'; done | sort -n | head -1
}

counts=()
for ((t = 1; t < cores; t *= 2)); do counts+=("$t"); done
counts+=("$cores")

echo "| Cores | php-parser-in-blood | php-parser-in-rust |"
echo "|--:|--:|--:|"
for t in "${counts[@]}"; do
    cpus="0-$((t - 1))"
    b=$(best env BLOOD_THREADS="$t" taskset -c "$cpus" "$bin/blood" bench "$dir")
    r=$(best taskset -c "$cpus" "$bin/rust" "$dir")
    echo "| $t | $b ms | $r ms |"
done

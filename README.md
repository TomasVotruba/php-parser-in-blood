# php-parser-in-blood

A PHP parser written in [Blood](https://github.com/anomalyco/blood), a memory-safe systems language with no garbage collector. It is a port of [rectorphp/php-parser-in-rust](https://github.com/rectorphp/php-parser-in-rust): it lexes and parses PHP 8 source into the same AST as the Rust and the Go parser, and dumps it byte-identical to them.

This is an experiment. Blood is pre-alpha, so don't use this in production.

## Benchmark

Parsing the full Laravel framework (`src/` + Composer `vendor/`, 17944 files) on 4 cores, average over 5 runs, in CI:

| Parser | Avg | Peak mem |
|:-------|----:|---------:|
| php-parser-in-blood | 266 ms | 110 MB |
| [php-parser-in-rust](https://github.com/rectorphp/php-parser-in-rust) | 269 ms | 82 MB |
| [php-parser-in-go](https://github.com/rectorphp/php-parser-in-go) | 1663 ms | 4461 MB |

- All three benchmarks read the files while timing.
- CI runners vary a lot: two runs of the same commit gave Blood 308 and 266 ms and Rust 316 and 269 ms.
- The Blood binary is built with thin LTO and PGO trained on `tests/fixtures/php8` (`tools/build-release.sh`). The Rust one is a plain `cargo build --release`.
- The Go benchmark runs with the GC disabled, which explains most of its memory.

Blood scales better with cores. `bench/scaling.sh <dir>` times both on 1, 2, 4, ... cores, and CI runs it on its 4 cores. On a laptop (Ryzen AI 9 HX 370, `kimai/vendor`, 14910 files, best of 3):

| Threads | Blood | Rust |
|--:|--:|--:|
| 1 | 840 ms | 977 ms |
| 4 | 242 ms | 270 ms |
| 8 | 117 ms | 149 ms |
| 12 | 101 ms | 133 ms |
| 24 | 92 ms | 115 ms |

CI reruns this on the Laravel framework (`src/` + Composer `vendor/`) on every push and every 12 hours, see the **Summary** of the Benchmark workflow. Run it locally on any corpus:

```bash
bench/compare.sh ./laravel
```

What keeps it fast:

- the tree is a few flat vectors: tokens, free-floating tokens, nodes and node fields are addressed by `u32` index, so there is no allocation per node
- token values are offsets into the source
- byte classes are compile-time lookup tables
- files are parsed in parallel with `std.tasks.par_map_dynamic`
- release builds use thin LTO and PGO, which take about a third off the time of a plain `blood build`

## What is ported

- the PHP 8 lexer (`src/lexer.blood`), a port of the Rust port of the Go ragel lexer, Go quirks included
- the hand-written PHP 8 parser: statements, expressions, classes, names (`src/php8_*.blood`)
- the goyacc table recognizer that re-parses files with syntax errors, so error messages and recovered trees match Go too (`src/php8_recognizer.blood`, tables in `src/gen/php8_tables.blood`)
- the PHP 7 grammar (7.0 to 7.4): the lexer's legacy mode, the hand-written parser (`src/php7_parser.blood`, `php7_expr.blood`, `php7_class.blood`), and on syntax errors the goyacc driver with the Go grammar actions, which recovers exactly like Go (`src/php7_lalr.blood`, tables in `src/gen/php7_tables.blood`)
- the dumper (`src/dumper.blood`)
- the PHP 5 parser (`src/php5_*.blood`) with its goyacc recognizer (tables in `src/gen/php5_tables.blood`), on the legacy mode of the lexer (`Lexer.legacy`)
- the tree walks (`src/walk.blood`, child order in `src/gen/children.blood`), the namespace resolver (`src/nsresolver.blood`), the class registry (`src/classresolver.blood`), doc comments (`src/doccomment.blood`) and `typescope` (`src/typescope.blood`)
- the printer, which writes a tree back as PHP source, and the formatter, which lays it out from scratch (`src/printer.blood`, `src/formatter.blood`)

## Walking a tree

Nodes are `u32` indices into the `Tree`, so a visitor is a callback per node, parents before children, children in the Rust traverser order:

```blood
let r = parse(src, Version.new(8, 4))
let root = r.root ?? 0
r.tree.walk(root) { n => if r.tree.kind(n) == .ExprNew { count += 1 } }
// the tree is mutable in the callback
walk_mut(mut r.tree, root) { t, n => if t.kind(n) == .Identifier { t.with_value(n, .Value, "renamed") } }
```

`Walk` is the cursor under both: `while w.next(t) is .Some(n) { .. }`, with `w.skip_children()` to prune. A node's children are read on the step after it, so a node changed in between is walked in its new form. `t.children_of(n)` gives the direct children.

Node attributes live beside the tree in an `Attrs` map: `resolve_names(t, root)` returns one with the fully qualified name of every resolvable name and declaration (`resolved_name(attrs, n)`). `Registry.collect(t, root)` runs it and records class hierarchies and method signatures across files.

## Build

Install [Blood](https://github.com/anomalyco/blood#install) and Clang 16+, then:

```bash
blood build php_parser.main -o php_parser

php_parser file.php                            # dump the tree, as PHP 8.4
php_parser dump 8.3 out/ a.php b.php           # write out/<file>.dump and .meta, like the Go oracle
php_parser bench ./laravel                     # parse every .php file and report the time
php_parser print 8.4 a.php                     # print the tree back as PHP
php_parser format 8.4 a.php                    # print it laid out from scratch
```

For the fastest binary, build with thin LTO and PGO (needs the `llvm-profdata` of your Clang):

```bash
tools/build-release.sh php_parser [train-dir]
```

## Same output as Go

The dumper prints trees byte-identical to the Go dumper, so the parsers can be diffed:

- `tests/fixtures/php8`, `tests/fixtures/php7` and `tests/fixtures/php5` - every PHP 8, 7 and 5 source the Go test suite parses, with the Go dump and errors; `tests/fixtures.sh php8|php7|php5` compares them.
- `tools/diff-corpus.sh <version> <dir>` - dumps a whole corpus with the Go oracle (`tools/go-oracle`) and the Blood parser and diffs them. CI runs it on Laravel at PHP 8.4, 8.0, 7.4 and 5.6.

```bash
blood test                 # unit tests
tests/fixtures.sh php8     # 904 of 904 fixtures match
tests/fixtures.sh php7     # 368 of 368 fixtures match
tests/fixtures.sh php5     # 304 of 304 fixtures match
```

`src/gen/` is generated from php-parser-in-rust by `tools/generate.py`, `tools/gen_php8_tables.py`, `tools/gen_php7_tables.py` and `tools/gen_php5_tables.py`.

## Credits

Port of [rectorphp/php-parser-in-rust](https://github.com/rectorphp/php-parser-in-rust), itself a port of [rectorphp/php-parser-in-go](https://github.com/rectorphp/php-parser-in-go), which is based on [z7zmey/php-parser](https://github.com/z7zmey/php-parser).

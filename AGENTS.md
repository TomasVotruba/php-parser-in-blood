# php-parser-in-blood

This is a Blood package (`package.blood` + `.blood` files). Run `blood guide` for syntax and laws, `blood guide std` for stdlib signatures.

- Run `blood check`, `blood test` and `tests/fixtures.sh php8` after edits.
- The dump must stay byte-identical to the Go parser. Check with `tools/diff-corpus.sh <version> <dir>`.
- When a change moves the performance numbers, update the benchmark table in `README.md` in the same PR.
- Don't edit `src/gen/` by hand; regenerate it with `tools/generate.py` and `tools/gen_php8_tables.py`.

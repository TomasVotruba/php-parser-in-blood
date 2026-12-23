// Command go-oracle dumps files with the Go parser, the reference the Blood port
// is diffed against.
//
//	go-oracle <version> <out-dir> <file>...
//
// For every file it writes <out-dir>/<file>.dump (tree with tokens and
// positions) and <out-dir>/<file>.meta (version and errors).
package main

import (
	"bytes"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"sync"

	"github.com/rectorphp/php-parser-in-go/pkg/conf"
	"github.com/rectorphp/php-parser-in-go/pkg/errors"
	"github.com/rectorphp/php-parser-in-go/pkg/parser"
	"github.com/rectorphp/php-parser-in-go/pkg/version"
	"github.com/rectorphp/php-parser-in-go/pkg/visitor/dumper"
)

func main() {
	if len(os.Args) < 4 {
		fmt.Fprintln(os.Stderr, "usage: go-oracle <version> <out-dir> <file>...")
		os.Exit(2)
	}
	phpVersion, err := version.New(os.Args[1])
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(2)
	}
	outDir := os.Args[2]
	files := os.Args[3:]

	jobs := make(chan string)
	var wg sync.WaitGroup
	for range runtime.GOMAXPROCS(0) {
		wg.Go(func() {
			for path := range jobs {
				dumpFile(path, outDir, phpVersion, os.Args[1])
			}
		})
	}
	for _, path := range files {
		jobs <- path
	}
	close(jobs)
	wg.Wait()
}

func dumpFile(path, outDir string, phpVersion *version.Version, versionString string) {
	source, err := os.ReadFile(path)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		return
	}
	var parseErrors []*errors.Error
	root, _ := parser.Parse(source, conf.Config{
		Version:          phpVersion,
		ErrorHandlerFunc: func(e *errors.Error) { parseErrors = append(parseErrors, e) },
	})

	var dump bytes.Buffer
	if root != nil {
		dumper.NewDumper(&dump).WithTokens().WithPositions().Dump(root)
	} else {
		dump.WriteString("<nil>\n")
	}

	var meta bytes.Buffer
	fmt.Fprintf(&meta, "version: %s\n", versionString)
	for _, e := range parseErrors {
		if e.Pos != nil {
			fmt.Fprintf(&meta, "error: %d %d %d %d %q\n", e.Pos.StartLine, e.Pos.EndLine, e.Pos.StartPos, e.Pos.EndPos, e.Msg)
		} else {
			fmt.Fprintf(&meta, "error: nil %q\n", e.Msg)
		}
	}

	target := filepath.Join(outDir, path)
	os.MkdirAll(filepath.Dir(target), 0o755)
	os.WriteFile(target+".dump", dump.Bytes(), 0o644)
	os.WriteFile(target+".meta", meta.Bytes(), 0o644)
}

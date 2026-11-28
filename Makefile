# Builds the examples into dist/ with TinyGo, and runs their checks in ztk.
#
#   make          build each example
#   make test     run the checks (ZTK names the ztk program)
#   make run APP=hello
#
# The target wasm-unknown has no WASI import. The conservative collector
# frees memory: the default of the target does not.
APPS = hello sheet vector escape
TINYGO = tinygo
TINYGOFLAGS = -target=wasm-unknown -gc=conservative -opt=z -no-debug
ZTK ?= ztk
APP ?= hello

all: $(APPS:%=dist/%.wasm)

dist/%.wasm: examples/%/main.go tk/tk.go tk/raw.go
	mkdir -p dist
	$(TINYGO) build $(TINYGOFLAGS) -o $@ ./examples/$*

test: all
	ZTK=$(ZTK) tests/run.sh

run: dist/$(APP).wasm
	$(ZTK) dist/$(APP).wasm

clean:
	rm -rf dist shots

.PHONY: all test run clean

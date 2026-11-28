# From Go to a program file

This page goes from a Go program to an app that a user starts with a double click: build the module, run it, test it, and bundle it.

## 1. Build the module

```sh
tinygo build -target=wasm-unknown -gc=conservative -opt=z -no-debug -o app.wasm .
```

| Flag | Why |
|---|---|
| `-target=wasm-unknown` | A module with no WASI import and no browser glue. Its only imports are the functions of `tk`. |
| `-gc=conservative` | The collector that frees memory. The default of this target does not free. |
| `-opt=z -no-debug` | A small module. The hello example has 7,869 bytes. |

TinyGo needs `wasm-opt` of Binaryen: put it on the `PATH`, or name it in `WASMOPT`.

The module exports `app_init` (your function with `//go:wasmexport app_init`) and `app_event` (from the package `tk`).

## 2. Run it

```sh
ztk app.wasm
```

`ztk --headless --screenshot shot.png --exit-after-frames 2 app.wasm` draws the window with no display and writes an image.

## 3. Test it

A Tcl script can run the module and drive it with real events. Give a widget a name with the option `ID`, and the script finds it:

```go
name := tk.NewEntry(root, tk.Opts{ID: "name", Width: 24})
```

```tcl
ztk::wasm::run app.wasm
update
[ztk::wasm::widget name] insert end Tk
[ztk::wasm::widget greet] invoke
puts [[ztk::wasm::widget msg] cget -text]
exit
```

```sh
ztk --headless check.tcl
```

`tests/lib.tcl` of this repository has helpers for clicks, drags, and typed text, and `tests/run.sh` runs each example with its check script.

## 4. Bundle it

`ztk bundle` makes one app from a main script and its files. The main script of a module app is one line, which loads the module next to it:

```tcl
# main.tcl
ztk::wasm::run [file join [file dirname [info script]] app.wasm]
```

One program file, for this computer or for another target:

```sh
ztk bundle -o myapp main.tcl app.wasm
ztk bundle -o myapp.exe --target x86_64-windows main.tcl app.wasm
ztk bundle -o myapp --target x86_64-linux main.tcl app.wasm
```

A macOS app folder, with a name and an icon:

```sh
ztk bundle -o MyApp.app --name "My App" --icon icon.png main.tcl app.wasm
```

The program file has the ztk runtime and your module. On arm64 macOS the hello app is one file of 32,624,070 bytes. The targets other than this computer need the ztk runtimes of the release (`lib/ztk/runtime`). `ztk bundle --help` has each option.

The app has the capabilities of `--allow` (the default is `file,channels,clock`). The module itself reaches only its own memory and the functions of `tk`.

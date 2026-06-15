# nightshift

Toggle macOS Night Shift from the command line.

## Usage

```sh
nightshift toggle
```

`toggle` turns Night Shift on when it is off, and turns it off when it is on.

## Install

Install to `/usr/local/bin/nightshift`:

```sh
./install.sh
```

Install to a custom prefix:

```sh
PREFIX="$HOME/.local" ./install.sh
```

The installer copies the executable script to `$PREFIX/bin/nightshift`.
Make sure that directory is in your `PATH`.

## Run Without Installing

```sh
./nightshift toggle
```

## Requirements

- macOS with Night Shift support
- Xcode Command Line Tools, including `clang`

Install the command line tools with:

```sh
xcode-select --install
```

## Notes

This tool uses the private macOS `CoreBrightness` framework. Apple does not
provide a stable public Night Shift command-line API, so future macOS releases
may change or remove the underlying private methods.

The script compiles a small temporary Objective-C helper at runtime, runs it,
and removes the temporary files before exiting.

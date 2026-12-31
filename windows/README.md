# Go60 Layer Viewer for Windows

The Windows version of [Go60 Layer Viewer](../README.md). It is a fork of [peekaboard](https://github.com/Intersebbtor/peekaboard) by Intersebbtor, with the Go60 view added.

It reads your `.keymap` file. Unlike the Mac app, it can't read the keymap from the keyboard, and it doesn't check for updates.

## Build

Needs Rust and, on Windows, the Visual Studio C++ build tools.

```
cargo run -p go60-layer-viewer -- --simulate --hud examples/go60.keymap
cargo test --workspace
node --test app/ui/go60.test.js
```

`--simulate` fakes a keyboard. `--hid-check` lists the connected keyboards and prints what they send for 10 seconds, which helps when the live layer doesn't work.

## Where things are

- `app/ui/go60.js`: the Go60 drawing, a port of `Go60View.swift`
- `crates/keymap-core/src/holds.rs`: which layer a key leads to, and combos
- Everything else is peekaboard, see its [README](https://github.com/Intersebbtor/peekaboard#readme)

MIT licence, see [LICENSE](LICENSE).

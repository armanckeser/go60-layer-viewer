# Live view firmware for the Go60

MoErgo's stock firmware doesn't report layers or key presses. These files add that, on the left half only.

> The add-ons and settings here run on a real Go60. That firmware was built with CMake on a Mac. The GitHub build below has not been run yet, so please [open an issue](https://github.com/armanckeser/go60-layer-viewer/issues) if it fails.

## Build

1. Create a repo from [MoErgo's Go60 template](https://github.com/moergo-keyboards/go60-zmk-config).
2. In [MoErgo's editor](https://my.moergo.com/go60/), choose Export, `.keymap`, Download. Save it as `config/go60.keymap`.
3. Copy `default.nix`, `live-view.conf` and `name-layers.sed` from this folder into `config/`.
4. Replace `.github/workflows/build.yml` with the `build.yml` from this folder.
5. Push. When the build finishes, download `go60.uf2` from the Actions run.

## Flash

1. Save a way back first: in MoErgo's editor, download the normal firmware for your layout.
2. Follow [MoErgo's flashing guide](https://docs.moergo.com/go60-user-guide/customizing-key-layout/#loading-new-zmk-firmware-onto-your-go60). Flash the right half, then the left, with the same file.
3. On your Mac, remove the Go60 in Bluetooth settings and pair it again.

Flashing from MoErgo's editor later removes the live view.

## Good to know

`live-view.conf` turns ZMK Studio's lock off, because TailorKey has no unlock key. Any app that can reach the keyboard can then change its keys. If your layout has a `&studio_unlock` key, delete the `CONFIG_ZMK_STUDIO_LOCKING=n` line.

The add-ons are [zmk-raw-hid](https://github.com/zzeneg/zmk-raw-hid) and [zmk-keypeek-layer-notifier](https://github.com/srwi/zmk-keypeek-layer-notifier).

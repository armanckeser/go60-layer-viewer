# Live view firmware for the Go60

MoErgo's stock firmware doesn't report layers or key presses. This firmware does.

## Which one do I need?

- **You use TailorKey v4.2m for macOS (Bilateral), unchanged:** download [`tailorkey-mac.uf2`](https://github.com/armanckeser/go60-layer-viewer/raw/main/firmware/tailorkey-mac.uf2) and go to [Flash](#flash). It has the same keys as [this layout](https://my.moergo.com/go60/#/layout/user/31727dad-ce01-4aac-ab5c-9a0bd6676cdb).
- **Anything else** (you changed keys, or use the Windows or Linux version, or another layout): [build your own](#build-your-own). The ready-made file would replace your layout.

## Flash

1. Save a way back first: in MoErgo's editor, download the normal firmware for your layout.
2. Follow [MoErgo's flashing guide](https://docs.moergo.com/go60-user-guide/customizing-key-layout/#loading-new-zmk-firmware-onto-your-go60). Flash the right half, then the left, with the same file.
3. On your computer, remove the Go60 in Bluetooth settings and pair it again.

Flashing from MoErgo's editor later removes the live view.

## Build your own

> The GitHub build below has not been run yet. The ready-made file uses the same add-ons and settings, but was built with CMake on a Mac. Please [open an issue](https://github.com/armanckeser/go60-layer-viewer/issues) if yours fails.

1. Create a repo from [MoErgo's Go60 template](https://github.com/moergo-keyboards/go60-zmk-config).
2. In [MoErgo's editor](https://my.moergo.com/go60/), choose Export, `.keymap`, Download. Save it as `config/go60.keymap`.
3. Copy `default.nix`, `live-view.conf` and `name-layers.sed` from this folder into `config/`.
4. Replace `.github/workflows/build.yml` with the `build.yml` from this folder.
5. Push. When the build finishes, download `go60.uf2` from the Actions run.
6. [Flash](#flash) it.

## Good to know

ZMK Studio's lock is off, in the ready-made file too, because TailorKey has no unlock key. Any app that can reach the keyboard can then change its keys. If you build your own and your layout has a `&studio_unlock` key, delete the `CONFIG_ZMK_STUDIO_LOCKING=n` line in `live-view.conf`.

The add-ons are [zmk-raw-hid](https://github.com/zzeneg/zmk-raw-hid) by zzeneg and [zmk-keypeek-layer-notifier](https://github.com/srwi/zmk-keypeek-layer-notifier) by srwi.

The ready-made file is built from [MoErgo's ZMK](https://github.com/moergo-sc/zmk) v26.09 and TailorKey by Moosy Research. Its SHA-256 is `af7d21e30cb4fc7197156a6628a80b7963f891869857ee55868aec009e37af6b`.

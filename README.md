# Go60 Layer Viewer

See what every key on your MoErgo Go60 does, live, while you type. Made for learning [TailorKey](https://sites.google.com/view/tailorkey/).

**[Download for Mac](https://github.com/armanckeser/go60-layer-viewer/releases/latest)** (macOS 13 or later)

![The base layer, with the layer each key opens](assets/go60-base.png)

- **Follows you live:** hold a key and the view switches to that layer. Keys light up as you press them.
- **Shows what holding does:** `Space` is labelled Symbol, `F` is labelled Shift.
- **Shows combos:** `1` + `Q` for F1, `Backspace` + `Space` for Caps Lock.
- **Plain words:** Copy, Undo and Select word, not `LG(C)`.
- **Stays on top:** drag it anywhere, resize it, hide it with `Cmd+Shift+K`.

![The Symbol layer while Space is held](assets/go60-symbol.png)

## Set up

1. Open the DMG and drag **Go60 Layer Viewer** to Applications.
2. Open it. The app isn't notarized by Apple, so macOS will block it the first time. Go to System Settings, Privacy & Security, and click **Open Anyway**.
3. In [MoErgo's editor](https://my.moergo.com/go60/), choose Export, `.keymap`, Download. Open that file in the app. Your keyboard doesn't report combos, so they come from this file.
4. To follow your keyboard live, [add two modules to your firmware](firmware/README.md). Without them you can still click through the layers.

## Privacy

The app sees the keys you press on the Go60, to light them up. It doesn't store or send them. It only goes online to check GitHub for a new version, and to download it when you click.

## Good to know

- Tested on one Go60 with TailorKey v4.2m for macOS. Other Go60 layouts should work, but some labels may be less friendly. [Tell me what looks wrong](https://github.com/armanckeser/go60-layer-viewer/issues).
- Other ZMK keyboards get the original grid view.
- On Windows or Linux, try [peekaboard](https://github.com/Intersebbtor/peekaboard) by the original author. It doesn't have the Go60 view.

## Credits

This is a fork of [ZMK Keymap Viewer](https://github.com/Intersebbtor/ZMK-keymap-viewer) by Intersebbtor, who built the app, the live layer and the keymap reading. Its [README](https://github.com/Intersebbtor/ZMK-keymap-viewer#readme) covers every other feature. The Go60 view is modelled on the TailorKey print sheets by Moosy Research. This project isn't affiliated with MoErgo or TailorKey.

To build it yourself, run `./scripts/build-release.sh`. MIT licence, see [LICENSE](LICENSE).

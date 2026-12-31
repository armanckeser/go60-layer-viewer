# Go60 Layer Viewer

See what every key on your MoErgo Go60 does, live, while you type. Made for learning [TailorKey](https://sites.google.com/view/tailorkey/).

**[Download for Mac or Windows](https://github.com/armanckeser/go60-layer-viewer/releases/latest)** (macOS 13 or later, Windows 11)

![Holding Space, Backspace and Delete, and the view switching to each layer](assets/go60-demo.gif)

- **Follows you live:** hold a key and the view switches to that layer. Keys light up as you press them.
- **Shows what holding does:** `Space` is labelled Symbol, `F` is labelled Shift.
- **Shows combos:** `1` + `Q` for F1, `Backspace` + `Space` for Caps Lock.
- **Plain words:** Copy, Undo and Select word, not `LG(C)`.
- **Stays on top:** drag it anywhere, resize it, hide it with `Cmd+Shift+K` (`Ctrl+Shift+K` on Windows).

## Set up

1. **Mac:** open the DMG and drag **Go60 Layer Viewer** to Applications. **Windows:** save the `.exe` anywhere, there is no installer.
2. Open it. The app isn't signed, so your computer will warn you the first time. On a Mac, go to System Settings, Privacy & Security, and click **Open Anyway**. On Windows, click **More info**, then **Run anyway**.
3. In [MoErgo's editor](https://my.moergo.com/go60/), choose Export, `.keymap`, Download. Open that file in the app. Your keyboard doesn't report combos, so they come from this file.
4. To follow your keyboard live, [flash the live view firmware](firmware/README.md). There is a ready-made file for TailorKey on macOS, and a guide for other layouts. Without it you can still click through the layers.

## Privacy

The app sees the keys you press on the Go60, to light them up. It doesn't store or send them. The Mac app only goes online to check GitHub for a new version, and to download it when you click. The Windows app has no update check.

## Good to know

- Tested on one Go60 with TailorKey v4.2m for macOS. Other Go60 layouts should work, but some labels may be less friendly. [Tell me what looks wrong](https://github.com/armanckeser/go60-layer-viewer/issues).
- Other ZMK keyboards get the original grid view.
- The Windows app is new and hasn't been tried with a real Go60 yet. It reads your keymap from the file only, so open the new file after you change your layout.
- Layouts made for the Mac show their Mac shortcuts on Windows too, because that is what the keys send. Use a Windows layout there.

## Credits

This is a fork of [ZMK Keymap Viewer](https://github.com/Intersebbtor/ZMK-keymap-viewer) by Intersebbtor, who built the app, the live layer and the keymap reading. The Windows app is a fork of their [peekaboard](https://github.com/Intersebbtor/peekaboard). Its [README](https://github.com/Intersebbtor/ZMK-keymap-viewer#readme) covers every other feature. The Go60 view is modelled on the TailorKey print sheets by Moosy Research. This project isn't affiliated with MoErgo or TailorKey.

To build it yourself, run `./scripts/build-release.sh` on a Mac, or see [windows](windows/README.md). MIT licence, see [LICENSE](LICENSE).

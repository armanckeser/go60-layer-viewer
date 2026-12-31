import Foundation

/// A Raw HID packet sent by the zmk-keypeek-layer-notifier firmware module
/// (usage page 0xFF60, usage 0x61).
enum LayerPacket: Equatable {
    /// Bitmasks of the default and the currently active layers (bit N = layer N).
    case layerState(defaultLayers: UInt32, activeLayers: UInt32)
    /// The key at `position` was pressed or released.
    case keyEvent(position: Int, pressed: Bool)
    /// A chunk of the ZMK Studio RPC stream (StudioHIDTunnel)
    case studioChunk([UInt8])

    static let layerStateMarker: UInt8 = 0xFF
    static let keyEventMarker: UInt8 = 0xF1

    /// Decodes one report. Returns nil for unknown or truncated reports.
    static func decode(_ bytes: [UInt8]) -> LayerPacket? {
        guard let marker = bytes.first else { return nil }

        switch marker {
        case layerStateMarker:
            // [0xFF, 0x04, default mask (u32 LE), active mask (u32 LE)]
            guard bytes.count >= 10 else { return nil }
            return .layerState(
                defaultLayers: uint32LittleEndian(bytes, at: 2),
                activeLayers: uint32LittleEndian(bytes, at: 6)
            )
        case keyEventMarker:
            // [0xF1, 0x00, position, pressed]
            guard bytes.count >= 4 else { return nil }
            return .keyEvent(position: Int(bytes[2]), pressed: bytes[3] == 1)
        case StudioHIDTunnel.marker:
            return StudioHIDTunnel.payload(of: bytes).map(LayerPacket.studioChunk)
        default:
            return nil
        }
    }

    private static func uint32LittleEndian(_ bytes: [UInt8], at offset: Int) -> UInt32 {
        (0..<4).reduce(UInt32(0)) { value, i in
            value | UInt32(bytes[offset + i]) << (8 * i)
        }
    }
}

enum ActiveLayerResolver {
    /// The highest active layer is the one ZMK looks up keys on first, so it is
    /// the layer to show. Layer 0 counts as always active.
    static func highestLayer(activeLayers: UInt32, defaultLayers: UInt32) -> Int {
        let mask = activeLayers | defaultLayers | 1
        return UInt32.bitWidth - 1 - mask.leadingZeroBitCount
    }
}

enum MenuBarSymbol: Equatable {
    /// Split keyboard with the layer number between the halves (SplitKeyboardIcon).
    /// One width for all single-digit layers and for no number, so the menu
    /// bar item doesn't jump.
    case splitKeyboard(layer: Int?)

    /// The live layer as a split keyboard, including 0 for the base layer.
    /// No number while no keyboard is connected (e.g. during a reset) or the
    /// layer is hidden, so the icon stays the same.
    static func forLayer(_ liveIndex: Int?, showLayer: Bool) -> MenuBarSymbol {
        .splitKeyboard(layer: showLayer ? liveIndex : nil)
    }
}

/// Which layer the views show: the keyboard's live layer, unless the user
/// picked a tab after the last live change.
struct LayerSelection: Equatable {
    /// The layer shown in the menu and the HUD.
    private(set) var displayedIndex: Int = 0
    /// The keyboard's highest active layer, nil while no keyboard reports one.
    /// Can exceed the parsed layer count when the keymap file is out of date.
    var liveIndex: Int? { liveLayers.map { ActiveLayerResolver.highestLayer(activeLayers: $0, defaultLayers: 0) } }
    /// Every active layer (bit N = layer N), nil while no keyboard reports them
    private(set) var liveLayers: UInt32?

    /// The active layers when the shown layer is the live one, nil when it was picked by hand
    var displayedLiveLayers: UInt32? { displayedIndex == liveIndex ? liveLayers : nil }

    mutating func selectManually(_ index: Int) {
        displayedIndex = index
    }

    /// A manual selection stays until the keyboard reports the next change.
    /// Layers the keymap file does not know are tracked but not displayed.
    mutating func applyLive(layers: UInt32, layerCount: Int, follow: Bool) {
        liveLayers = layers
        if follow, let index = liveIndex, index < layerCount {
            displayedIndex = index
        }
    }

    mutating func clearLive() {
        liveLayers = nil
    }

    /// For a newly loaded keymap: start on the live layer if it exists.
    mutating func reset(layerCount: Int) {
        if let live = liveIndex, live < layerCount {
            displayedIndex = live
        } else {
            displayedIndex = 0
        }
    }

    /// For a reloaded keymap that may have lost layers.
    mutating func clamp(layerCount: Int) {
        if displayedIndex >= layerCount {
            displayedIndex = max(layerCount - 1, 0)
        }
    }
}

extension Keymap {
    /// The layers ZMK looks a key up on while `index` is shown, top first, ending with the base layer.
    /// `activeLayers`: what the keyboard reports. Without it, the layers you hold to get to `index`.
    func layerStack(showing index: Int, activeLayers: UInt32?) -> [Int] {
        guard index > 0 else { return [0] }
        if let activeLayers {
            return [index] + (1..<index).reversed().filter { $0 < UInt32.bitWidth && activeLayers >> $0 & 1 == 1 } + [0]
        }
        var stack = [index]
        while let top = stack.last, !leads(from: 0, to: top), let below = (1..<top).first(where: { leads(from: $0, to: top) }) {
            stack.append(below)
        }
        return stack + [0]
    }

    /// The layer in `stack` that decides what a key does: the first where it isn't transparent
    func layerDeciding(_ position: Int, in stack: [Int]) -> Int {
        stack.first { layers[$0].bindings[position].rawCode != "&trans" } ?? 0
    }

    /// &to turns the other layers off, so it leaves nothing beneath
    private func leads(from source: Int, to target: Int) -> Bool {
        layers[source].bindings.contains { $0.targetLayer == target && !$0.rawCode.hasPrefix("&to ") }
    }
}

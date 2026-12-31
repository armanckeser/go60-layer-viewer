import Foundation

/// Adds what holding each key does to a keymap read from a file, like
/// StudioKeymapConverter does for one read from the keyboard.
struct FileHolds {
    private let numbers: [String: Int]
    /// Hold-taps whose hold is &mo: their first parameter is a layer
    private let layerHoldTaps: Set<String>
    private let layerNames: [String]

    /// `source` without comments
    init(source: String, layerNames: [String]) {
        self.layerNames = layerNames
        numbers = KeyCombo.defines(in: source)
        let pattern = #"(\w+)\s*:\s*\w+\s*\{[^{}]*"zmk,behavior-hold-tap"[^{}]*\bbindings\s*=\s*<\s*&mo\s*>"#
        layerHoldTaps = Set(KeyCombo.matches(pattern, in: source).map { $0[1] })
    }

    /// MoErgo's editor names its layer nodes layer_<Name>
    static func layerName(_ node: String) -> String {
        let prefix = "layer_"
        return node.hasPrefix(prefix) && node.count > prefix.count ? String(node.dropFirst(prefix.count)) : node
    }

    func adding(to layer: KeymapLayer, at index: Int) -> KeymapLayer {
        KeymapLayer(
            name: layer.name,
            bindings: layer.bindings.map { adding(to: $0, on: index) },
            rowCount: layer.rowCount,
            columnCount: layer.columnCount
        )
    }

    private func adding(to key: KeyBinding, on layer: Int) -> KeyBinding {
        let parts = key.rawCode.dropFirst().split(separator: " ").map(String.init)
        guard let behavior = parts.first else { return key }
        var result = key
        var tap: String?

        if let target = StudioKeymapConverter.tapDanceLayer(behavior, layerNames: layerNames) {
            result.targetLayer = target
            result.hold = layerNames[target]
        } else if parts.count > 1, ["mo", "to", "tog", "sl", "lt"].contains(behavior) || layerHoldTaps.contains(behavior) {
            guard let target = Int(parts[1]) ?? numbers[parts[1]], layerNames.indices.contains(target) else { return key }
            let stays = behavior == "to" || behavior == "tog"
            result.targetLayer = target
            result.hold = target == layer ? "exit" : stays ? "→ \(layerNames[target])" : layerNames[target]
            // &magic LAYER_Magic 0: the 0 fills a parameter slot, it isn't a key
            tap = parts.count > 2 && parts[2] != "0" ? parts[2] : nil
        } else if parts.count > 2, let symbol = StudioKeymapConverter.modifierSymbols[parts[1]] {
            result.hold = symbol
            tap = parts[2]
        } else {
            return key
        }
        result.tap = tap.flatMap { KeymapParser.parseBindings(from: "&kp \($0)").first?.displayText } ?? ""
        return result
    }
}

import SwiftUI

/// The Go60 drawn like the TailorKey print PDF, in that page's coordinates.
enum Go60Geometry {
    struct Key { let center: CGPoint; let angle: Double }

    static let keyCount = 60
    static let keySize: CGFloat = 51
    static let size = CGSize(width: 1152, height: 500)
    /// Page position of the view's top left corner
    private static let origin = CGPoint(x: 90, y: 92)
    private static let mirrorWidth: CGFloat = 1332

    static func point(_ x: CGFloat, _ y: CGFloat, mirrored: Bool = false) -> CGPoint {
        CGPoint(x: (mirrored ? mirrorWidth - x : x) - origin.x, y: y - origin.y)
    }

    /// By ZMK key position
    static let keys: [Key] = {
        // Pinky to index: center x and first row y of each column
        let columns: [(x: CGFloat, y: CGFloat)] = [(140, 266), (194, 266), (251, 232), (310, 223), (368, 233), (422, 239)]
        let pitch: CGFloat = 52.7
        let thumbs: [(CGFloat, CGFloat, Double)] = [(426, 455, 15), (481, 477, 30), (528, 514, 45)]

        func key(_ column: Int, _ row: Int, _ mirrored: Bool) -> Key {
            Key(center: point(columns[column].x, columns[column].y + CGFloat(row) * pitch, mirrored: mirrored), angle: 0)
        }
        var keys: [Key] = []
        for row in 0..<4 {
            keys += (0..<6).map { key($0, row, false) } + (0..<6).reversed().map { key($0, row, true) }
        }
        keys += [2, 3, 4].map { key($0, 4, false) } + [4, 3, 2].map { key($0, 4, true) }
        keys += thumbs.map { Key(center: point($0.0, $0.1), angle: $0.2) }
        keys += thumbs.reversed().map { Key(center: point($0.0, $0.1, mirrored: true), angle: -$0.2) }
        return keys
    }()

    static func trackpad(mirrored: Bool) -> CGPoint { point(540, 364, mirrored: mirrored) }

    static func body(mirrored: Bool) -> Path {
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { point(x, y, mirrored: mirrored) }
        var path = Path()
        path.move(to: at(103, 226))
        for corner in [at(218, 226), at(218, 187), at(630, 187), at(630, 470), at(528, 577)] { path.addLine(to: corner) }
        path.addQuadCurve(to: at(345, 482), control: at(460, 500))
        for corner in [at(218, 482), at(218, 461), at(103, 461)] { path.addLine(to: corner) }
        path.closeSubpath()
        return path
    }
}

enum Go60Palette {
    static func hex(_ value: UInt32) -> Color {
        Color(.sRGB, red: Double(value >> 16 & 0xFF) / 255, green: Double(value >> 8 & 0xFF) / 255, blue: Double(value & 0xFF) / 255)
    }
    static let board = hex(0xF1F1ED), trackpad = hex(0x18202C), ink = hex(0x333333)
    static let white = hex(0xFFFFFF), unused = hex(0xDCDCDC)
    static let yellow = hex(0xFEFCC4), pink = hex(0xFCE4FD), green = hex(0xD0F9C6), cyan = hex(0xDFFCFF)
    static let blue = hex(0xDDE8F5), peach = hex(0xFBE4D6), lilac = hex(0xE3D3F2), gray = hex(0xF1F1F1)
}

/// What is printed on one key
struct Go60Legend: Equatable {
    var main = ""
    var shifted: String?
    var symbol: String?
    var caption: String?
    var fill = Go60Palette.white

    private static let words: [String: String] = [
        "ESC": "Esc", "TAB": "Tab", "BSPC": "Bksp", "DEL": "Delete", "RET": "Enter", "SPACE": "Space", "INS": "Insert",
        "HOME": "Home", "END": "End", "PG_UP": "Page up", "PG_DN": "Page down", "LEFT": "←", "RIGHT": "→", "UP": "↑", "DOWN": "↓",
        "CAPS": "Caps Lock", "PSCRN": "PrintScr", "SLCK": "ScrLk", "PAUSE_BREAK": "Pause", "K_APP": "Menu", "KP_NUM": "Num Lock",
        "KP_ENTER": "Enter", "KP_PLUS": "+", "KP_MINUS": "-", "KP_MULTIPLY": "*", "KP_SLASH": "/", "KP_DOT": ".", "KP_EQUAL": "=",
        "LS(TAB)": "Shift-Tab", "LG(Z)": "Undo", "LS(LG(Z))": "Redo", "LG(X)": "Cut", "LG(C)": "Copy", "LG(V)": "Paste",
        "LS(LG(V))": "Clean Paste", "LG(F)": "Find", "LG(G)": "Find next", "LS(LG(G))": "Find prev", "LG(L)": "URL bar", "LG(A)": "Select all",
        "C_BRI_UP": "Bright +", "C_BRI_DN": "Bright -", "C_PREV": "Prev track", "C_NEXT": "Next track", "C_PP": "Play",
        "C_MUTE": "Mute", "C_VOL_UP": "Vol +", "C_VOL_DN": "Vol -",
    ]
    private static let macros: [(String, String)] = [
        ("SELECT_LINE", "Select line"), ("SELECT_WORD", "Select word"), ("SELECT_NONE", "Select none"),
        ("EXTEND_LINE", "Extend line"), ("EXTEND_WORD", "Extend word"), ("DOTDOT", ".."), ("MSTR1", "Macro"),
    ]
    /// By ZMK's underglow command number
    private static let lights: [UInt32: String] = [
        0: "Lights on/off", 3: "Hue +", 4: "Hue -", 5: "Color +", 6: "Color -", 7: "Light +", 8: "Light -", 9: "Speed +", 10: "Speed -", 11: "Effect",
    ]
    /// The same commands as written in a keymap file
    private static let lightNames: [String: UInt32] = [
        "RGB_TOG": 0, "RGB_HUI": 3, "RGB_HUD": 4, "RGB_SAI": 5, "RGB_SAD": 6, "RGB_BRI": 7, "RGB_BRD": 8, "RGB_SPI": 9, "RGB_SPD": 10, "RGB_EFF": 11,
    ]
    private static let clickNames: [String: UInt32] = ["LCLK": 1, "MB1": 1, "RCLK": 2, "MB2": 2, "MCLK": 4, "MB3": 4, "MB4": 8, "MB5": 16]
    private static let arrows = ["LEFT": "←", "RIGHT": "→", "UP": "↑", "DOWN": "↓"]
    private static let clicks: [UInt32: String] = [1: "Left click", 2: "Right click", 4: "Middle click", 8: "Back", 16: "Forward"]
    private static let shiftedKeys: [String: String] = [
        "1": "!", "2": "@", "3": "#", "4": "$", "5": "%", "6": "^", "7": "&", "8": "*", "9": "(", "0": ")", "-": "_", "=": "+",
        "[": "{", "]": "}", "\\": "|", ";": ":", "'": "\"", ",": "<", ".": ">", "/": "?", "`": "~",
    ]
    private static let modifiers: [String: (symbol: String, name: String, fill: Color)] = [
        "CTRL": ("⌃", "Control", Go60Palette.green), "ALT": ("⌥", "Option", Go60Palette.cyan),
        "GUI": ("⌘", "Command", Go60Palette.pink), "SHFT": ("⇧", "Shift", Go60Palette.yellow),
    ]
    private static let groups: [(Color, Set<String>)] = [
        (Go60Palette.yellow, ["Cut", "Copy", "Paste", "Clean Paste"]),
        (Go60Palette.pink, ["Undo", "Redo", "Find", "Find next", "Find prev", "URL bar", "`", "!", "~", "'", "\""]),
        (Go60Palette.blue, ["Select all", "Select line", "Select word", "Select none", "Extend line", "Extend word", "(", ")", "[", "]", "{", "}",
                            "Bright +", "Bright -", "Prev track", "Next track", "Play", "Mute", "Vol +", "Vol -",
                            "BT 0", "BT 1", "BT 2", "BT 3", "Forget this BT", "Forget all BT"]),
        (Go60Palette.green, ["←", "→", "↑", "↓", "Home", "End", "Page up", "Page down", "=", "|", "<", ">", "-"]),
        (Go60Palette.peach, ["Esc", "Enter", "Delete", "Bksp", "Tab", "Shift-Tab", "Insert", "Space", "Num Lock", "_", "+"]),
        (Go60Palette.yellow, [",", ";", ".", "?", "#", "^", "$", "*", "/", "%", ":", "@", "\\", "&", ".."]),
    ]

    private static func modifier(_ name: String) -> (symbol: String, name: String, fill: Color)? {
        guard let side = name.first, side == "L" || side == "R" else { return nil }
        return modifiers[String(name.dropFirst())]
    }

    private static func text(_ keyName: String) -> String {
        if let word = words[keyName] { return word }
        // LS(N1) in a file is EXCL when read from the keyboard
        if keyName.hasPrefix("LS(") || keyName.hasPrefix("RS("), let shifted = shiftedKeys[text(String(keyName.dropFirst(3).dropLast()))] { return shifted }
        return KeymapParser.parseBindings(from: "&kp \(keyName)").first?.displayText ?? keyName
    }

    /// MOVE_UP, SCRL_LEFT
    private static func arrow(_ name: String) -> String {
        name.split(separator: "_").last.flatMap { arrows[String($0)] } ?? name
    }

    /// Pointer directions are packed as x << 16 | y, each a signed 16 bit number
    private static func direction(_ value: UInt32, upIsNegative: Bool) -> String {
        let x = Int16(truncatingIfNeeded: value >> 16), y = Int16(truncatingIfNeeded: value)
        if x != 0 { return x < 0 ? "←" : "→" }
        return (y < 0) == upIsNegative ? "↑" : "↓"
    }

    /// `isTyping`: a layer for typing, with plain white keys and both characters of a key
    init(_ key: KeyBinding, isTyping: Bool) {
        let parts = key.rawCode.split(separator: " ").map(String.init)
        let behavior = String(parts.first?.dropFirst() ?? "")
        let argument = parts.last ?? ""
        let value = key.param1 ?? 0

        if let name = key.name { main = name; return }
        switch behavior {
        case "none": fill = Go60Palette.unused; return
        case "trans": return
        case "sk": main = "Sticky " + (Self.modifier(argument)?.name ?? Self.text(argument)); fill = Go60Palette.gray; return
        case "Underglow": main = Self.lights[value] ?? "Lights"; fill = Go60Palette.lilac; return
        case "rgb_ug": main = Self.lightNames[argument].flatMap { Self.lights[$0] } ?? "Lights"; fill = Go60Palette.lilac; return
        case "mkp": main = Self.clickNames[argument].flatMap { Self.clicks[$0] } ?? "Click"; return
        case "mmv": main = Self.arrow(argument); return
        case "msc": main = "Scroll " + Self.arrow(argument); return
        case "Mouse_Key_Press": main = Self.clicks[value] ?? "Click"; return
        case "mouse_move": main = Self.direction(value, upIsNegative: true); return
        case "mouse_scroll": main = "Scroll " + Self.direction(value, upIsNegative: false); return
        case "bootloader": main = "Flash mode"; fill = Go60Palette.gray; return
        case "sys_reset": main = "Restart"; fill = Go60Palette.gray; return
        case "out": main = "Use USB"; return
        case "bt": main = argument == "BT_CLR_ALL" ? "Forget all BT" : "Forget this BT"
        case _ where behavior.uppercased().hasPrefix("BT_"): main = "BT " + behavior.dropFirst(3)
        case _ where behavior.hasPrefix("AS_"):
            // The keyboard reports a second, unused parameter
            main = (parts.count > 1 ? Self.text(parts[1]) : "").lowercased()
            shifted = Self.shiftedKeys[main] ?? main.uppercased()
            fill = Go60Palette.yellow
            return
        default:
            if let macro = Self.macros.first(where: { behavior.uppercased().contains($0.0) }) {
                main = macro.1
            } else if key.targetLayer != nil {
                main = key.tap ?? ""
                if parts.count > 2, key.tap?.isEmpty == false { main = Self.text(argument) }
                return
            } else if parts.count > 1 {
                if parts.count == 2, let held = Self.modifier(argument) {
                    main = held.name; symbol = held.symbol; fill = held.fill
                    return
                }
                main = Self.text(argument)
                if parts.count > 2, let held = Self.modifier(parts[1]) {
                    symbol = held.symbol; caption = held.name; fill = held.fill
                    return
                }
            } else {
                main = key.displayText
            }
        }
        if isTyping {
            shifted = Self.shiftedKeys[main]
        } else {
            fill = Self.groups.first { $0.1.contains(main) }?.0 ?? Go60Palette.white
        }
    }
}

extension KeyCombo {
    /// What pressing the keys together does, in words
    var outcome: String {
        let parts = binding.split(separator: " ").map(String.init)
        if binding.contains("mod_tab_chord") { return "Switch app" }
        if parts.count == 2, parts[0] == "&tog" {
            return parts[1].replacingOccurrences(of: "LAYER_", with: "") + " on/off"
        }
        if parts.count == 2, parts[0] == "&sk", parts[1].contains("(") {
            let symbols = [("LC", "⌃"), ("LA", "⌥"), ("SHFT", "⇧"), ("LG", "⌘")]
            return "Sticky " + symbols.filter { parts[1].contains($0.0) }.map(\.1).joined()
        }
        return KeymapParser.parseBindings(from: binding).first.map { Go60Legend($0, isTyping: false).main } ?? binding
    }
}

struct Go60KeyboardView: View {
    let keymap: Keymap
    let layerIndex: Int
    /// Every active layer while the shown one is live
    let activeLayers: UInt32?
    let pressedPositions: Set<Int>
    let selectLayer: (Int) -> Void

    private static let layerColors: [Color] = [0x2F6FDE, 0x178A4C, 0xC25A00, 0x7A3FC4, 0xC62F55, 0x4A5568].map(Go60Palette.hex)
    private static let fingerModifiers = ["Pinky": "Control", "Ringy": "Option", "Middy": "Command", "Index": "Shift"]

    private var base: [KeyBinding] { keymap.layers[0].bindings }
    private var layer: KeymapLayer { keymap.layers[layerIndex] }
    private var stack: [Int] { keymap.layerStack(showing: layerIndex, activeLayers: activeLayers) }

    /// The base layer, then every layer its keys lead to
    private var linkedLayers: [Int] { [0] + Set(base.compactMap(\.targetLayer)).sorted() }

    /// Set on the hidden layers that TailorKey turns on while a home-row modifier is held
    private var heldModifier: String? { Self.heldModifier(on: layer) }

    private static func heldModifier(on layer: KeymapLayer) -> String? {
        ["Left", "Right"].first(where: layer.name.hasPrefix).flatMap { fingerModifiers[String(layer.name.dropFirst($0.count))] }
    }

    private var isTyping: Bool { isTyping(layerIndex) }

    private func isTyping(_ index: Int) -> Bool {
        let layer = keymap.layers[index]
        return index == 0 || Self.heldModifier(on: layer) != nil || ["Typing", "Autoshift"].contains(layer.name)
    }

    private func color(of layer: Int) -> Color {
        linkedLayers.firstIndex(of: layer).map { Self.layerColors[$0 % Self.layerColors.count] } ?? Self.layerColors.last!
    }

    static func shortName(_ name: String) -> String { name.hasPrefix("HRM") ? "Base" : name.replacingOccurrences(of: "Mouse", with: name == "Mouse" ? "Mouse" : "") }

    var body: some View {
        ZStack {
            ForEach([false, true], id: \.self) { mirrored in
                Go60Geometry.body(mirrored: mirrored).fill(Go60Palette.board)
                    .shadow(color: .black.opacity(0.35), radius: 2, y: 3)
                trackpad(mirrored: mirrored)
            }
            title.position(x: Go60Geometry.size.width / 2, y: 42)
            ForEach(0..<Go60Geometry.keyCount, id: \.self) { position in
                let place = Go60Geometry.keys[position]
                keyView(position).rotationEffect(.degrees(place.angle)).position(place.center)
            }
            if isTyping || isGaming {
                ForEach(tagCombos, id: \.positions) { combo in
                    comboTag(combo.outcome).position(tagCenter(combo))
                }
                comboList(mirrored: false).position(Go60Geometry.point(540, 246))
                comboList(mirrored: true).position(Go60Geometry.point(540, 246, mirrored: true))
            }
            // Gaming stays on and has other keys there, so the base layer's holds don't work
            if !isGaming {
                guide(positions: [54, 55, 36]).position(x: 118, y: 446)
                guide(positions: [59, 58, 47]).position(x: Go60Geometry.size.width - 118, y: 446)
            }
        }
        .frame(width: Go60Geometry.size.width, height: Go60Geometry.size.height)
        .foregroundColor(Go60Palette.ink)
        .environment(\.colorScheme, .light)
    }

    private var title: some View {
        Button { selectLayer(0) } label: {
            VStack(spacing: 0) {
                Text(layer.name.hasPrefix("HRM") || heldModifier != nil ? "Home-row mods" : Self.shortName(layer.name)).font(.system(size: 27))
                Text(heldModifier.map { "\($0) held" } ?? (layerIndex == 0 ? "Base layer" : "Layer"))
                    .font(.system(size: 18)).foregroundColor(.gray)
            }
        }
        .buttonStyle(.plain)
    }

    private func trackpad(mirrored: Bool) -> some View {
        VStack(spacing: 9) {
            Text(mirrored ? "MOVE" : "SCROLL").font(.system(size: 11))
            Image(systemName: "computermouse").font(.system(size: 19))
            Text("Mouse\nLayer").font(.system(size: 12)).foregroundColor(.gray).multilineTextAlignment(.center)
        }
        .foregroundColor(.white)
        .frame(width: 130, height: 130)
        .background(Circle().fill(Go60Palette.trackpad))
        .position(Go60Geometry.trackpad(mirrored: mirrored))
    }

    // MARK: - Keys

    @ViewBuilder
    private func keyView(_ position: Int) -> some View {
        let own = layer.bindings[position]
        let isPressed = pressedPositions.contains(position)
        let isEmpty = own.rawCode == "&none" || own.rawCode == "&trans"
        let stack = self.stack
        // Two keys can lead to one layer: while it is live, only the held one is marked
        let leadsHere = (isPressed || isEmpty && activeLayers == nil) && stack.dropFirst().contains { source in
            guard let target = keymap.layers[source].bindings[position].targetLayer else { return false }
            return target != 0 && target != source && stack.contains(target)
        }
        // A transparent key does what it does on the next active layer below. The held
        // home-row key is empty on its own hidden layer, so it keeps its base legend.
        let source = heldModifier != nil && own.rawCode == "&none" ? 0 : keymap.layerDeciding(position, in: stack)
        let key = keymap.layers[source].bindings[position]
        let legend = Go60Legend(key, isTyping: isTyping(source))

        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(leadsHere ? Color.black : legend.fill)
                .shadow(color: .black.opacity(0.35), radius: 1.5, y: 1)
            if leadsHere {
                Image(systemName: "touchid").font(.system(size: 32)).foregroundColor(.white)
            } else {
                face(legend, key: key)
            }
            if isPressed {
                RoundedRectangle(cornerRadius: 4).fill(Color.blue.opacity(leadsHere ? 0 : 0.25))
                RoundedRectangle(cornerRadius: 4).strokeBorder(Color.blue, lineWidth: 3)
            }
        }
        .frame(width: Go60Geometry.keySize, height: Go60Geometry.keySize)
        .contentShape(Rectangle())
        .onTapGesture { if let target = key.targetLayer { selectLayer(target) } }
    }

    private func face(_ legend: Go60Legend, key: KeyBinding) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            if let shifted = legend.shifted { Text(shifted).font(.system(size: 14)) }
            if !legend.main.isEmpty {
                Text(legend.main)
                    .font(.system(size: legend.main.count == 1 ? 18 : 12.5))
                    .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                    .padding(.horizontal, 2)
            }
            if let caption = legend.caption { Text(caption).font(.system(size: 10)) }
            Spacer(minLength: 0)
            if let target = key.targetLayer {
                Text(key.hold == "exit" ? "Exit" : Self.shortName(keymap.layers[safe: target]?.name ?? "\(target)"))
                    .font(.system(size: 11.5, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, 2)
                    .frame(maxWidth: .infinity).frame(height: legend.main.isEmpty ? Go60Geometry.keySize : 19)
                    .background(color(of: target))
            }
        }
        .frame(width: Go60Geometry.keySize, height: Go60Geometry.keySize)
        .overlay(alignment: .topTrailing) {
            if let symbol = legend.symbol { Text(symbol).font(.system(size: 14)).padding(.trailing, 4).padding(.top, 1) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    // MARK: - Keys pressed together

    private var isGaming: Bool { layer.name == "Gaming" }

    private static let longestTag = 3

    /// F1 to F12: short enough for a tag between their two keys
    private var tagCombos: [KeyCombo] {
        keymap.combos.filter { $0.outcome.count <= Self.longestTag && $0.works(on: layerIndex) && $0.positions.allSatisfy(Go60Geometry.keys.indices.contains) }
    }

    private func tagCenter(_ combo: KeyCombo) -> CGPoint {
        let centers = combo.positions.map { Go60Geometry.keys[$0].center }
        let x = centers.map(\.x).reduce(0, +) / CGFloat(centers.count)
        let y = centers.map(\.y).reduce(0, +) / CGFloat(centers.count)
        let areSideBySide = abs(centers[0].x - centers[1].x) > Go60Geometry.keySize / 2
        // Between the legends of the two keys, not over them
        return areSideBySide ? CGPoint(x: x, y: y - 15) : CGPoint(x: x, y: y + 3)
    }

    private func comboTag(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: .semibold)).foregroundColor(.white).lineLimit(1).fixedSize()
            .padding(.horizontal, 5).frame(height: 14)
            .background(RoundedRectangle(cornerRadius: 3).fill(Go60Palette.hex(0x222222)))
    }

    /// The other combos, on the half that has all their keys; right when they span both
    private func listCombos(mirrored: Bool) -> [KeyCombo] {
        keymap.combos.filter { combo in
            guard combo.outcome.count > Self.longestTag, combo.positions.allSatisfy(Go60Geometry.keys.indices.contains) else { return false }
            let isLeft = combo.positions.allSatisfy { Go60Geometry.keys[$0].center.x < Go60Geometry.size.width / 2 }
            return isLeft != mirrored && (!isGaming || combo.works(on: layerIndex))
        }
    }

    @ViewBuilder
    private func comboList(mirrored: Bool) -> some View {
        let combos = listCombos(mirrored: mirrored)
        if !combos.isEmpty {
            VStack(spacing: 4) {
                Text("Press together").font(.system(size: 10.5)).foregroundColor(.gray)
                ForEach(combos, id: \.positions) { combo in
                    HStack(spacing: 5) {
                        Text(combo.positions.sorted().map(comboKeyName).joined(separator: " + ")).font(.system(size: 11.5)).lineLimit(1).fixedSize()
                        comboTag(combo.outcome)
                    }
                    // Dimmed instead of hidden, so the list doesn't jump while a modifier is held
                    .opacity(combo.works(on: layerIndex) ? 1 : 0.3)
                    .contentShape(Rectangle())
                    .onTapGesture { showLayer(of: combo) }
                }
            }
        }
    }

    /// The Gaming layer has other letters on the same keys
    private func comboKeyName(_ position: Int) -> String {
        isGaming ? Go60Legend(layer.bindings[position], isTyping: true).main : keyName(position)
    }

    private func showLayer(of combo: KeyCombo) {
        guard let index = keymap.layers.firstIndex(where: { combo.binding == "&tog LAYER_\($0.name)" }) else { return }
        selectLayer(index == layerIndex ? 0 : index)
    }

    // MARK: - How to reach each layer

    private func guide(positions: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(positions, id: \.self) { position in
                if let target = base[position].targetLayer {
                    let isShown = target == layerIndex
                    Button { selectLayer(target) } label: {
                        HStack(spacing: 6) {
                            Text("Hold \(keyName(position))").lineLimit(1).fixedSize().frame(width: 112, alignment: .trailing)
                            Text(Self.shortName(keymap.layers[safe: target]?.name ?? "\(target)"))
                                .fontWeight(.bold)
                                .foregroundColor(isShown ? .white : color(of: target))
                                .padding(.horizontal, 7).padding(.vertical, 2)
                                .background(RoundedRectangle(cornerRadius: 5).fill(color(of: target).opacity(isShown ? 1 : 0.12)))
                                .frame(width: 80, alignment: .leading)
                        }
                        .font(.system(size: 13))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func keyName(_ position: Int) -> String {
        let main = Go60Legend(base[position], isTyping: true).main
        guard main.isEmpty else { return main }
        return position == 36 ? "bottom left" : "bottom right"
    }
}

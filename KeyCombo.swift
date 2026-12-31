import Foundation

/// Two or more keys pressed together. Only the keymap file has these: the
/// keyboard doesn't send its combos over ZMK Studio.
struct KeyCombo: Equatable {
    let positions: [Int]
    /// The binding as written in the keymap (&kp F1)
    let binding: String
    /// Layers it works on; empty means all
    let layers: [Int]

    func works(on layer: Int) -> Bool { layers.isEmpty || layers.contains(layer) }

    /// `source` without comments. Combos with a position or layer that has no
    /// known number are left out, so none is drawn on the wrong key.
    static func parse(from source: String) -> [KeyCombo] {
        guard let section = source.range(of: #"compatible\s*=\s*"zmk,combos""#, options: .regularExpression) else { return [] }
        let numbers = defines(in: source)

        func resolve(_ list: String) -> [Int]? {
            let names = list.split(whereSeparator: \.isWhitespace).map(String.init)
            let values = names.compactMap { Int($0) ?? numbers[$0] }
            return values.count == names.count ? values : nil
        }
        func property(_ name: String, in body: String) -> String? {
            matches("(?<![\\w-])\(name)\\s*=\\s*<([^>]*)>", in: body).first?[1].trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Combo nodes hold no further nodes; the section ends at the first brace closing itself
        var depth = 1
        let rest = source[section.upperBound...]
        let end = rest.firstIndex { character in
            if character == "{" { depth += 1 } else if character == "}" { depth -= 1 }
            return depth == 0
        } ?? rest.endIndex
        return matches(#"[\w-]+\s*\{([^{}]*)\}"#, in: String(rest[..<end])).compactMap { node in
            guard let positions = property("key-positions", in: node[1]).flatMap(resolve), positions.count > 1,
                  let binding = property("bindings", in: node[1]),
                  let layers = resolve(property("layers", in: node[1]) ?? "") else { return nil }
            return KeyCombo(positions: positions, binding: binding, layers: layers)
        }
    }

    /// The numbers behind names like LAYER_Symbol
    static func defines(in source: String) -> [String: Int] {
        var numbers: [String: Int] = [:]
        for define in matches(#"(?m)^\s*#define\s+(\w+)\s+(\d+)\s*$"#, in: source) { numbers[define[1]] = Int(define[2]) }
        return numbers
    }

    static func matches(_ pattern: String, in text: String) -> [[String]] {
        guard let expression = try? NSRegularExpression(pattern: pattern) else { return [] }
        return expression.matches(in: text, range: NSRange(text.startIndex..., in: text)).map { match in
            (0..<match.numberOfRanges).map { Range(match.range(at: $0), in: text).map { String(text[$0]) } ?? "" }
        }
    }
}

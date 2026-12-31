//! What a key leads to when held, and keys pressed together. Port of
//! `FileHolds` and `KeyCombo` from the macOS app in this repo.

use std::collections::{HashMap, HashSet};
use std::sync::LazyLock;

use regex::Regex;
use serde::Serialize;

use crate::parser::{format_key, parse_display_text, KeyBinding, KeymapLayer};

/// Two or more keys pressed together
#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct KeyCombo {
    pub positions: Vec<usize>,
    /// The binding as written in the keymap (&kp F1)
    pub binding: String,
    /// Its label, like a key's
    pub display_text: String,
    /// Layers it works on; empty means all
    pub layers: Vec<usize>,
}

static DEFINE: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"(?m)^\s*#define\s+(\w+)\s+(\d+)\s*$").unwrap());
static LAYER_HOLD_TAP: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(
        r#"(\w+)\s*:\s*\w+\s*\{[^{}]*"zmk,behavior-hold-tap"[^{}]*\bbindings\s*=\s*<\s*&mo\s*>"#,
    )
    .unwrap()
});
static COMBOS: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r#"compatible\s*=\s*"zmk,combos""#).unwrap());
static NODE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"[\w-]+\s*\{([^{}]*)\}").unwrap());
static PROPERTY: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"([\w-]+)\s*=\s*<([^>]*)>").unwrap());

const TAP_DANCE_PREFIX: &str = "td_LAYER_";

/// MoErgo's editor names its layer nodes layer_<Name>
pub(crate) fn layer_name(node: &str) -> &str {
    match node.strip_prefix("layer_") {
        Some(name) if !name.is_empty() => name,
        _ => node,
    }
}

/// The numbers behind names like LAYER_Symbol
fn defines(source: &str) -> HashMap<String, usize> {
    DEFINE
        .captures_iter(source)
        .filter_map(|c| Some((c[1].to_string(), c[2].parse().ok()?)))
        .collect()
}

/// Fills in the layer each key leads to. `source` without comments.
pub(crate) fn add_targets(layers: &mut [KeymapLayer], source: &str) {
    let numbers = defines(source);
    let hold_taps: HashSet<String> = LAYER_HOLD_TAP
        .captures_iter(source)
        .map(|c| c[1].to_string())
        .collect();
    let names: Vec<String> = layers.iter().map(|l| l.name.clone()).collect();
    for binding in layers.iter_mut().flat_map(|l| l.bindings.iter_mut()) {
        add_target(binding, &numbers, &hold_taps, &names);
    }
}

fn add_target(
    key: &mut KeyBinding,
    numbers: &HashMap<String, usize>,
    hold_taps: &HashSet<String>,
    names: &[String],
) {
    let code = key.raw_code.trim_start_matches('&').to_string();
    let parts: Vec<&str> = code.split_whitespace().collect();
    let Some(&behavior) = parts.first() else {
        return;
    };
    if let Some(name) = behavior.strip_prefix(TAP_DANCE_PREFIX) {
        key.target_layer = names.iter().position(|n| n == name);
        return;
    }
    let is_switch = ["mo", "to", "tog", "sl", "lt"].contains(&behavior);
    if parts.len() < 2 || !(is_switch || hold_taps.contains(behavior)) {
        return;
    }
    key.target_layer = parts[1]
        .parse()
        .ok()
        .or_else(|| numbers.get(parts[1]).copied())
        .filter(|target| *target < names.len());
    // &magic LAYER_Magic 0: the 0 fills a parameter slot, it isn't a key
    if key.target_layer.is_some() && parts.len() > 2 && parts[2] != "0" {
        key.tap = Some(format_key(parts[2]));
    }
}

/// `source` without comments. Combos with a position or layer that has no
/// known number are left out, so none is drawn on the wrong key.
pub(crate) fn parse_combos(source: &str) -> Vec<KeyCombo> {
    let Some(start) = COMBOS.find(source) else {
        return Vec::new();
    };
    let numbers = defines(source);
    let resolve = |list: &str| -> Option<Vec<usize>> {
        list.split_whitespace()
            .map(|n| n.parse().ok().or_else(|| numbers.get(n).copied()))
            .collect()
    };

    // The section ends at the first brace that closes itself
    let rest = &source[start.end()..];
    let mut depth = 1;
    let end = rest
        .char_indices()
        .find(|(_, c)| {
            match c {
                '{' => depth += 1,
                '}' => depth -= 1,
                _ => {}
            }
            depth == 0
        })
        .map_or(rest.len(), |(i, _)| i);

    NODE.captures_iter(&rest[..end])
        .filter_map(|node| {
            let properties: HashMap<String, String> = PROPERTY
                .captures_iter(node.get(1)?.as_str())
                .map(|p| (p[1].to_string(), p[2].trim().to_string()))
                .collect();
            let positions = resolve(properties.get("key-positions")?)?;
            if positions.len() < 2 {
                return None;
            }
            let binding = properties.get("bindings")?.clone();
            Some(KeyCombo {
                positions,
                display_text: parse_display_text(&binding),
                binding,
                layers: resolve(properties.get("layers").map_or("", String::as_str))?,
            })
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use crate::parse;

    const KEYMAP: &str = r#"
#define LAYER_Base 0
#define LAYER_Symbol 1
#define POS_A 0
#define POS_B 4
/ { behaviors {
    thumb: thumb { compatible = "zmk,behavior-hold-tap"; #binding-cells = <2>; bindings = <&mo>, <&kp>; };
    home: home { compatible = "zmk,behavior-hold-tap"; #binding-cells = <2>; bindings = <&home_hold>, <&kp>; };
    magic: magic { compatible = "zmk,behavior-hold-tap"; #binding-cells = <2>; bindings = <&mo>, <&status>; };
}; };
/ { combos { compatible = "zmk,combos";
    combo_F1 { timeout-ms = <50>; key-positions = <POS_A POS_B>; bindings = <&kp F1>; layers = <LAYER_Base>; };
    everywhere { key-positions = <1 2>; bindings = <&kp F2>; };
    unknown { key-positions = <POS_A POS_GONE>; bindings = <&kp F3>; };
}; };
/ { keymap { compatible = "zmk,keymap";
    layer_Base { bindings = <&thumb LAYER_Symbol SPACE &home LSHFT F &magic LAYER_Symbol 0 &td_LAYER_Symbol &kp Q &lt 1 TAB &mo 9>; };
    default_layer { bindings = <&to LAYER_Base &tog LAYER_Symbol &none &none &none &none &none>; };
}; };
"#;

    /// Guards: a held key must lead to its own layer, or to none
    #[test]
    fn keys_know_the_layer_they_lead_to() {
        let mut source = KEYMAP.replace("default_layer {", "layer_Symbol {");
        let targets = |s: &str, layer: usize| -> Vec<Option<usize>> {
            parse(s, None).unwrap().layers[layer]
                .bindings
                .iter()
                .map(|b| b.target_layer)
                .collect()
        };
        assert_eq!(
            targets(&source, 0),
            [Some(1), None, Some(1), Some(1), None, Some(1), None]
        );
        assert_eq!(targets(&source, 1)[..3], [Some(0), Some(1), None]);

        source = source.replace("#define LAYER_Symbol 1", "");
        assert_eq!(targets(&source, 0)[0], None, "unknown layer name");
    }

    #[test]
    fn only_keys_that_type_have_a_tap() {
        let keymap = parse(KEYMAP, None).unwrap();
        let taps: Vec<bool> = keymap.layers[0]
            .bindings
            .iter()
            .map(|b| b.tap.is_some())
            .collect();
        assert_eq!(taps, [true, false, false, false, false, true, false]);
    }

    #[test]
    fn editor_prefix_is_dropped_from_layer_names() {
        let keymap = parse(KEYMAP, None).unwrap();
        assert_eq!(keymap.layers[0].name, "Base");
        assert_eq!(keymap.layers[1].name, "default_layer");
    }

    #[test]
    fn combos_with_an_unknown_position_are_left_out() {
        let combos = parse(KEYMAP, None).unwrap().combos;
        assert_eq!(combos.len(), 2);
        assert_eq!(combos[0].positions, [0, 4]);
        assert_eq!(combos[0].binding, "&kp F1");
        assert_eq!(combos[0].layers, [0]);
        assert!(combos[1].layers.is_empty(), "no list: works on every layer");
    }
}

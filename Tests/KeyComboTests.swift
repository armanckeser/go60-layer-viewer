import XCTest
@testable import ZMKKeymapViewerApp

/// Guards: combos must be read with the right keys and layers, or not at all.
final class KeyComboTests: XCTestCase {
    private func combos(_ nodes: String) -> [KeyCombo] {
        KeyCombo.parse(from: """
        #define POS_A 1
        #define POS_B 13
        #define LAYER_Base 0
        #define LAYER_Typing 1
        / { combos { compatible = "zmk,combos"; \(nodes) }; };
        / { keymap { compatible = "zmk,keymap"; layer_Base { bindings = <&kp A &kp B>; key-positions = <1 2>; }; }; };
        """)
    }

    func testReadsNamedPositionsAndLayers() {
        let result = combos("combo_F1 { timeout-ms = <50>; key-positions = <POS_A POS_B>; bindings = <&kp F1>; layers = <LAYER_Base LAYER_Typing>; };")
        XCTAssertEqual(result, [KeyCombo(positions: [1, 13], binding: "&kp F1", layers: [0, 1])])
        XCTAssertTrue(result[0].works(on: 1))
        XCTAssertFalse(result[0].works(on: 2))
    }

    func testWorksOnEveryLayerWithoutLayerList() {
        let result = combos("c { key-positions = <3 4>; bindings = <&kp F2>; };")
        XCTAssertEqual(result.map(\.positions), [[3, 4]])
        XCTAssertTrue(result[0].works(on: 18))
    }

    func testLeavesOutComboWithUnknownPosition() {
        XCTAssertEqual(combos("c { key-positions = <POS_A POS_GONE>; bindings = <&kp F1>; };"), [])
    }

    func testNoCombosWithoutSection() {
        XCTAssertEqual(KeyCombo.parse(from: "/ { keymap { compatible = \"zmk,keymap\"; }; };"), [])
    }

    func testOutcomesReadAsWords() {
        for (binding, expected) in [("&kp F12", "F12"), ("&kp CAPS", "Caps Lock"), ("&tog LAYER_Gaming", "Gaming on/off"),
                                    ("&sk LG(LA(LC(LSHFT)))", "Sticky ⌃⌥⇧⌘"), ("&sk LA(LC(LSHFT))", "Sticky ⌃⌥⇧"),
                                    ("&mod_tab_chord_v2_TKZ LGUI LAYER_Cursor", "Switch app")] {
            XCTAssertEqual(KeyCombo(positions: [1, 2], binding: binding, layers: []).outcome, expected)
        }
    }
}

import XCTest
@testable import ZMKKeymapViewerApp

/// Guards: a keymap opened from a file must show its holds, like one read from the keyboard.
final class FileHoldsTests: XCTestCase {
    private func layers() throws -> [KeymapLayer] {
        let source = """
        #define LAYER_Base 0
        #define LAYER_Symbol 1
        / { behaviors {
            thumb: thumb { compatible = "zmk,behavior-hold-tap"; #binding-cells = <2>; bindings = <&mo>, <&kp>; };
            home: home { compatible = "zmk,behavior-hold-tap"; #binding-cells = <2>; bindings = <&home_hold>, <&kp>; };
            magic: magic { compatible = "zmk,behavior-hold-tap"; #binding-cells = <2>; bindings = <&mo>, <&status>; };
        }; };
        / { keymap { compatible = "zmk,keymap";
            layer_Base { bindings = <&thumb LAYER_Symbol SPACE &home LSHFT F &magic LAYER_Symbol 0 &td_LAYER_Symbol &kp Q &lt 1 TAB &mo 9>; };
            layer_Symbol { bindings = <&to LAYER_Base &tog LAYER_Symbol &kp LS(N1) &none &none &none &none>; };
        }; };
        """
        return try XCTUnwrap(KeymapParser.parse(from: source)).layers
    }

    func testLayerNamesLoseTheEditorPrefix() throws {
        XCTAssertEqual(try layers().map(\.name), ["Base", "Symbol"])
        XCTAssertEqual(FileHolds.layerName("default_layer"), "default_layer")
    }

    func testHoldsNameTheirLayerOrModifier() throws {
        let base = try layers()[0].bindings
        XCTAssertEqual(base.map(\.hold), ["Symbol", "⇧", "Symbol", "Symbol", nil, "Symbol", nil])
        XCTAssertEqual(base.map(\.tap), ["␣", "F", "", "", nil, "⇥", nil])
        XCTAssertEqual(base.map(\.targetLayer), [1, nil, 1, 1, nil, 1, nil])
    }

    func testSwitchesThatStayAreMarked() throws {
        XCTAssertEqual(try layers()[1].bindings.prefix(3).map(\.hold), ["→ Base", "exit", nil])
    }

    func testFileLegendsReadLikeTheOnesFromTheKeyboard() {
        for (code, expected) in [("&kp LS(N1)", "!"), ("&kp LS(SINGLE_QUOTE)", "\""), ("&mmv MOVE_UP", "↑"), ("&msc SCRL_LEFT", "Scroll ←"),
                                 ("&mkp MB4", "Back"), ("&rgb_ug RGB_HUI", "Hue +"), ("&bt_2", "BT 2"), ("&symb_dotdot_v1_TKZ", "..")] {
            XCTAssertEqual(Go60Legend(KeymapParser.parseBindings(from: code)[0], isTyping: false).main, expected)
        }
    }
}

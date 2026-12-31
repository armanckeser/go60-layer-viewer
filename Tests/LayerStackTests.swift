import XCTest
@testable import ZMKKeymapViewerApp

/// Guards: a transparent key must show what it really does, from the next active layer below and not
/// always from the base layer. In TailorKey, F on MouseFast moves the pointer; it doesn't type F.
final class LayerStackTests: XCTestCase {
    private let mouse = 1, fast = 2, other = 3, typing = 4

    /// Keys: F, thumb, J, G
    private func keymap() throws -> Keymap {
        let source = """
        / { keymap { compatible = "zmk,keymap";
            layer_Base { bindings = <&kp F &lt 1 RET &kp J &kp G>; };
            layer_Mouse { bindings = <&mmv MOVE_RIGHT &none &mo 2 &trans>; };
            layer_Fast { bindings = <&trans &trans &trans &trans>; };
            layer_Other { bindings = <&kp X &to 4 &none &none>; };
            layer_Typing { bindings = <&trans &trans &trans &trans>; };
        }; };
        """
        return try XCTUnwrap(KeymapParser.parse(from: source))
    }

    private func code(_ keymap: Keymap, _ position: Int, _ stack: [Int]) -> String {
        keymap.layers[keymap.layerDeciding(position, in: stack)].bindings[position].rawCode
    }

    func testTransparentKeyTakesTheActiveLayerBelow() throws {
        let keymap = try keymap()
        let stack = keymap.layerStack(showing: fast, activeLayers: 0b00111)
        XCTAssertEqual(stack, [2, 1, 0])
        XCTAssertEqual(code(keymap, 0, stack), "&mmv MOVE_RIGHT")
        XCTAssertEqual(code(keymap, 1, stack), "&none", "a key turned off below stays off")
        XCTAssertEqual(code(keymap, 3, stack), "&kp G", "transparent on both layers")
    }

    func testInactiveLayersInBetweenAreSkipped() throws {
        let keymap = try keymap()
        let stack = keymap.layerStack(showing: typing, activeLayers: 0b10001)
        XCTAssertEqual(stack, [4, 0])
        XCTAssertEqual(code(keymap, 0, stack), "&kp F")
    }

    func testClickedLayerSitsOnTheLayersThatLeadToIt() throws {
        let keymap = try keymap()
        XCTAssertEqual(keymap.layerStack(showing: fast, activeLayers: nil), [2, 1, 0])
        XCTAssertEqual(keymap.layerStack(showing: mouse, activeLayers: nil), [1, 0])
        XCTAssertEqual(keymap.layerStack(showing: typing, activeLayers: nil), [4, 0], "&to turns Other off")
        XCTAssertEqual(keymap.layerStack(showing: 0, activeLayers: 0b00001), [0])
    }

    func testActiveLayersOnlyCountWhileTheLiveLayerIsShown() {
        var selection = LayerSelection()
        selection.applyLive(layers: 0b00111, layerCount: 5, follow: true)
        XCTAssertEqual(selection.displayedLiveLayers, 0b00111)
        selection.selectManually(other)
        XCTAssertNil(selection.displayedLiveLayers)
    }
}

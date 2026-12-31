import XCTest
@testable import ZMKKeymapViewerApp

/// Guards: a key that is held for a layer or modifier must say so, instead of showing only its tap.
final class HoldLabelTests: XCTestCase {
    private let behaviors: [UInt32: StudioBehavior] = [
        1: StudioBehavior(id: 1, displayName: "Key Press", param1: .hidUsage, param2: .none),
        2: StudioBehavior(id: 2, displayName: "space_v3_TKZ", param1: .layer, param2: .hidUsage),
        3: StudioBehavior(id: 3, displayName: "HRM_left_index_v1B_TKZ", param1: .hidUsage, param2: .hidUsage),
        4: StudioBehavior(id: 4, displayName: "MAGIC_HOLD_TAP", param1: .layer, param2: .none),
        5: StudioBehavior(id: 5, displayName: "td_LAYER_Symbol", param1: .none, param2: .none),
        6: StudioBehavior(id: 6, displayName: "&AS_V1_TKZ", param1: .hidUsage, param2: .hidUsage),
        7: StudioBehavior(id: 7, displayName: "td_LAYER_Missing", param1: .none, param2: .none),
    ]

    private func key(_ behavior: Int32, _ param1: UInt32 = 0, _ param2: UInt32 = 0) throws -> KeyBinding {
        let bindings = [StudioBinding(behaviorID: behavior, param1: param1, param2: param2)]
        let snapshot = StudioSnapshot(
            deviceName: "Go60 Left",
            layers: [StudioLayer(id: 0, name: "Base", bindings: bindings), StudioLayer(id: 1, name: "Symbol", bindings: bindings)],
            layout: nil,
            behaviors: behaviors
        )
        return try XCTUnwrap(StudioKeymapConverter.keymap(from: snapshot)?.layers.first?.bindings.first)
    }

    func testLayerHoldShowsTapAndLayerName() throws {
        let space = try key(2, 1, 0x07_002C)
        XCTAssertEqual(space.tap, "␣")
        XCTAssertEqual(space.hold, "Symbol")
        XCTAssertEqual(space.targetLayer, 1)
    }

    func testModifierHoldShowsTapAndSymbol() throws {
        let f = try key(3, 0x07_00E1, 0x07_0009)
        XCTAssertEqual(f.tap, "F")
        XCTAssertEqual(f.hold, "⇧")
        XCTAssertNil(f.targetLayer)
    }

    func testLayerKeyWithoutTapShowsOnlyLayerName() throws {
        for behavior: (Int32, UInt32) in [(4, 1), (5, 0)] {
            let magic = try key(behavior.0, behavior.1)
            XCTAssertEqual(magic.tap, "")
            XCTAssertEqual(magic.hold, "Symbol")
            XCTAssertEqual(magic.targetLayer, 1)
        }
    }

    func testKeysWithoutHoldAreUnchanged() throws {
        XCTAssertEqual(try key(1, 0x07_0014).displayText, "Q")
        for behavior: (Int32, UInt32, UInt32) in [(1, 0x07_0014, 0), (6, 0x07_0014, 0x07_0014), (7, 0, 0), (2, 99, 0x07_002C)] {
            let plain = try key(behavior.0, behavior.1, behavior.2)
            XCTAssertNil(plain.hold)
            XCTAssertNil(plain.targetLayer)
        }
    }

    func testMacroNamedWithAmpersandStaysOneKey() throws {
        let bindings = [StudioBinding(behaviorID: 8, param1: 0, param2: 0), StudioBinding(behaviorID: 1, param1: 0x07_0014, param2: 0)]
        let macro = StudioBehavior(id: 8, displayName: "&SYMB_DOTDOT_V1_TKZ", param1: .none, param2: .none)
        let snapshot = StudioSnapshot(
            deviceName: "Go60 Left",
            layers: [StudioLayer(id: 0, name: "Symbol", bindings: bindings)],
            layout: nil,
            behaviors: behaviors.merging([8: macro]) { first, _ in first }
        )
        let keys = try XCTUnwrap(StudioKeymapConverter.keymap(from: snapshot)?.layers.first?.bindings)
        XCTAssertEqual(keys.count, 2)
        XCTAssertEqual(keys[1].displayText, "Q")
    }

    func testToLayerKeyShowsThatItStays() throws {
        let to = StudioBehavior(id: 9, displayName: "To Layer", param1: .layer, param2: .none)
        let bindings = [StudioBinding(behaviorID: 9, param1: 1, param2: 0)]
        let snapshot = StudioSnapshot(
            deviceName: "Go60 Left",
            layers: [StudioLayer(id: 0, name: "Base", bindings: bindings), StudioLayer(id: 1, name: "Typing", bindings: bindings)],
            layout: nil,
            behaviors: [9: to]
        )
        let layers = try XCTUnwrap(StudioKeymapConverter.keymap(from: snapshot)?.layers)
        XCTAssertEqual(layers[0].bindings[0].hold, "→ Typing")
        XCTAssertEqual(layers[1].bindings[0].hold, "exit")
    }
}

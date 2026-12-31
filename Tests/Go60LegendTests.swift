import XCTest
@testable import ZMKKeymapViewerApp

/// Guards: legends on the Go60 drawing must say what the key does, in words.
final class Go60LegendTests: XCTestCase {
    private func legend(_ code: String, param1: UInt32? = nil, isTyping: Bool = false) -> Go60Legend {
        var key = KeymapParser.parseBindings(from: code)[0]
        key.param1 = param1
        return Go60Legend(key, isTyping: isTyping)
    }

    func testShortcutsReadAsActions() {
        for (code, expected) in [("&kp LG(C)", "Copy"), ("&kp LS(LG(Z))", "Redo"), ("&CUR_SELECT_WORD_MACOS_V1_TKZ", "Select word"), ("&SYMB_DOTDOT_V1_TKZ", ".."), ("&sk LGUI", "Sticky Command"), ("&bt BT_CLR_ALL", "Forget all BT")] {
            XCTAssertEqual(legend(code).main, expected)
        }
    }

    func testHomeRowModifierShowsLetterAndModifier() {
        let d = legend("&HRM_left_middy_v1B_TKZ LGUI D", isTyping: true)
        XCTAssertEqual([d.main, d.symbol, d.caption], ["D", "⌘", "Command"])
    }

    func testNumbersShowShiftedCharacterOnlyWhenTyping() {
        XCTAssertEqual(legend("&kp N2", isTyping: true).shifted, "@")
        XCTAssertNil(legend("&kp N2").shifted)
    }

    func testPointerDirectionsUnpackBothAxes() {
        XCTAssertEqual(legend("&mouse_move", param1: 0x0000_FDA8).main, "↑")
        XCTAssertEqual(legend("&mouse_move", param1: 0x0258_0000).main, "→")
        XCTAssertEqual(legend("&mouse_scroll", param1: 0x0000_000A).main, "Scroll ↑")
        XCTAssertEqual(legend("&mouse_scroll", param1: 0xFFF6_0000).main, "Scroll ←")
    }

    func testAutoshiftKeyIgnoresTheUnusedSecondParameter() {
        let key = legend("&AS_V1_TKZ N2 0x000000")
        XCTAssertEqual([key.main, key.shifted], ["2", "@"])
    }

    func testUnusedKeyHasNoLegend() {
        XCTAssertEqual(legend("&none").main, "")
    }

    func testEveryPositionIsDrawnOnceAndMirrored() {
        let keys = Go60Geometry.keys
        XCTAssertEqual(keys.count, 60)
        XCTAssertEqual(Set(keys.map { "\($0.center)" }).count, 60)
        for (left, right) in [(0, 11), (36, 47), (54, 59), (56, 57)] {
            XCTAssertEqual(keys[left].center.x + keys[right].center.x, Go60Geometry.size.width, accuracy: 0.01)
        }
    }
}

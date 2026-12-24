import CoreGraphics
import Testing
@testable import CatchMouse

/// Made-up arrangement: display 7 left of the main display 1, and displays 4
/// and 9 stacked to its right.
private let arrangement: [UInt32: CGRect] = [
    1: CGRect(x: 0, y: 0, width: 1440, height: 900),
    7: CGRect(x: -1920, y: -200, width: 1920, height: 1080),
    4: CGRect(x: 1440, y: 0, width: 1280, height: 720),
    9: CGRect(x: 1440, y: -1024, width: 1280, height: 1024),
]
private func bounds(_ id: UInt32) -> CGRect { arrangement[id] ?? .zero }
private let leftToRight: [UInt32] = [7, 1, 9, 4]

@Suite struct DisplayLayoutTests {

    @Test func ordersLeftToRightThenTopToBottom() {
        #expect(DisplayLayout.ordered([1, 4, 7, 9], bounds: bounds) == leftToRight)
        #expect(DisplayLayout.ordered([9, 7, 4, 1], bounds: bounds) == leftToRight)
    }

    @Test func orderingHandlesNoneAndOne() {
        #expect(DisplayLayout.ordered([], bounds: bounds).isEmpty)
        #expect(DisplayLayout.ordered([4], bounds: bounds) == [4])
    }

    @Test func findsTheDisplayUnderThePoint() {
        func hit(_ x: CGFloat, _ y: CGFloat) -> UInt32? {
            DisplayLayout.display(containing: CGPoint(x: x, y: y), in: leftToRight, bounds: bounds)
        }
        #expect(hit(-1, 0) == 7)
        #expect(hit(0, 0) == 1)
        #expect(hit(1439, 899) == 1)
        #expect(hit(1440, 0) == 4)      // a shared edge belongs to the display on its right
        #expect(hit(1500, -1) == 9)
        #expect(hit(0, 5000) == nil)
    }

    @Test func nextAndPreviousWrapAround() {
        func walk(forward: Bool) -> [UInt32] {
            var seen: [UInt32] = [7]
            for _ in 0..<4 {
                seen.append(DisplayLayout.neighbour(of: seen.last!, in: leftToRight, forward: forward)!)
            }
            return seen
        }
        #expect(walk(forward: true) == [7, 1, 9, 4, 7])
        #expect(walk(forward: false) == [7, 4, 9, 1, 7])
    }

    @Test func cyclingWithFewerThanTwoDisplays() {
        #expect(DisplayLayout.neighbour(of: UInt32(1), in: [], forward: true) == nil)
        #expect(DisplayLayout.neighbour(of: UInt32(1), in: [1], forward: true) == 1)
        #expect(DisplayLayout.neighbour(of: UInt32(99), in: [1], forward: false) == 1)
    }

    @Test func cyclingFromAnUnknownDisplayStartsAtTheFirst() {
        #expect(DisplayLayout.neighbour(of: 99, in: leftToRight, forward: true) == 1)
        #expect(DisplayLayout.neighbour(of: 99, in: leftToRight, forward: false) == 4)
    }

    @Test func stableKeyFindsTheMonitorAfterItsNumberChanges() {
        // Same two monitors before and after a reconnect: new ids, new order.
        let before: [UInt32: String] = [1: "MONITOR-A", 2: "MONITOR-B"]
        let after: [UInt32: String] = [5: "MONITOR-B", 6: "MONITOR-A"]
        func find(_ key: String, _ ids: [UInt32], _ keys: [UInt32: String]) -> UInt32? {
            DisplayLayout.display(forStableKey: key, in: ids) { keys[$0]! }
        }
        #expect(find("MONITOR-A", [1, 2], before) == 1)
        #expect(find("MONITOR-A", [5, 6], after) == 6)
        #expect(find("MONITOR-C", [5, 6], after) == nil)
    }

    @Test func fallbackKeyFormatIsUnchanged() {
        // Saved in users' preferences by 2.1.0, so the format must not drift.
        #expect(DisplayLayout.fallbackKey(vendor: 1, model: 22, serial: 333) == "v1-m22-s333")
    }
}

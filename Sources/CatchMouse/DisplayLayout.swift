import CoreGraphics

/// Display ordering, cycling and matching, kept free of system calls so it can
/// be unit-tested with made-up displays. `DisplayManager` supplies the real ones.
enum DisplayLayout {

    /// Orders displays left → right, then top → bottom for equal left edges.
    static func ordered<ID>(_ ids: [ID], bounds: (ID) -> CGRect) -> [ID] {
        ids.sorted {
            let a = bounds($0), b = bounds($1)
            return a.minX != b.minX ? a.minX < b.minX : a.minY < b.minY
        }
    }

    /// The first display whose bounds contain `point`.
    static func display<ID>(containing point: CGPoint, in ids: [ID], bounds: (ID) -> CGRect) -> ID? {
        ids.first { bounds($0).contains(point) }
    }

    /// The next (or previous) display after `current`, wrapping around. An
    /// unknown `current` counts as the first display; `nil` if there are none.
    static func neighbour<ID: Equatable>(of current: ID, in ids: [ID], forward: Bool) -> ID? {
        guard ids.count > 1 else { return ids.first }
        let index = ids.firstIndex(of: current) ?? 0
        let step = forward ? 1 : -1
        return ids[((index + step) % ids.count + ids.count) % ids.count]
    }

    /// The display whose stable key equals `key`, if it is attached.
    static func display<ID>(forStableKey key: String, in ids: [ID], stableKey: (ID) -> String) -> ID? {
        ids.first { stableKey($0) == key }
    }

    /// Key for a display that has no UUID.
    static func fallbackKey(vendor: UInt32, model: UInt32, serial: UInt32) -> String {
        "v\(vendor)-m\(model)-s\(serial)"
    }
}

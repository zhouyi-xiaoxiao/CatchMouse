import AppKit
import Carbon.HIToolbox
import Foundation
import Testing
@testable import CatchMouse

/// Preferences kept in memory, so the tests never touch the real CatchMouse
/// preferences and leave no files in ~/Library/Preferences.
private final class MemoryDefaults: UserDefaults, @unchecked Sendable {
    private var values: [String: Any] = [:]
    override func data(forKey key: String) -> Data? { values[key] as? Data }
    override func set(_ value: Any?, forKey key: String) { values[key] = value }
    override func removeObject(forKey key: String) { values[key] = nil }
}

private let f5 = KeyCombo(keyCode: kVK_F5, carbonModifiers: controlKey | shiftKey)
private let k = KeyCombo(keyCode: kVK_ANSI_K, carbonModifiers: cmdKey | optionKey)

@Suite struct KeyComboTests {

    @Test func displayStrings() {
        #expect(Shortcuts.defaultJump.map(\.displayString) == ["⌃⌘,", "⌃⌘.", "⌃⌘/"])
        #expect(Shortcuts.defaultNext.displayString == "⌃⌥→")
        #expect(Shortcuts.defaultPrev.displayString == "⌃⌥←")
        #expect(f5.displayString == "⌃⇧F5")
        #expect(KeyCombo(keyCode: 999, carbonModifiers: controlKey | optionKey | shiftKey | cmdKey)
            .displayString == "⌃⌥⇧⌘key999")
    }

    @Test func modifierFlagsTranslateToCarbon() {
        #expect(carbonModifiers(from: []) == 0)
        #expect(carbonModifiers(from: [.command]) == cmdKey)
        #expect(carbonModifiers(from: [.option]) == optionKey)
        #expect(carbonModifiers(from: [.control]) == controlKey)
        #expect(carbonModifiers(from: [.shift]) == shiftKey)
        #expect(carbonModifiers(from: [.control, .command, .capsLock, .function]) == controlKey | cmdKey)
    }

    @Test func encodingRoundTrips() throws {
        #expect(try JSONDecoder().decode(KeyCombo.self, from: JSONEncoder().encode(k)) == k)
    }
}

@Suite struct HotKeyStoreTests {
    private let defaults: UserDefaults
    private let store: HotKeyStore

    init() {
        defaults = MemoryDefaults()
        store = HotKeyStore(defaults: defaults)
    }

    @Test func startsEmptyAndFallsBackToDefaults() {
        #expect(store.binding(forDisplay: "A") == nil)
        #expect(Shortcuts.jumpCombo(index: 0, displayKey: "A", store: store) == Shortcuts.defaultJump[0])
        #expect(Shortcuts.jumpCombo(index: 2, displayKey: "A", store: store) == Shortcuts.defaultJump[2])
        #expect(Shortcuts.jumpCombo(index: 3, displayKey: "A", store: store) == nil)
        #expect(Shortcuts.nextCombo(store) == Shortcuts.defaultNext)
        #expect(Shortcuts.prevCombo(store) == Shortcuts.defaultPrev)
    }

    @Test func bindingFollowsTheMonitorNotItsPosition() {
        store.setBinding(f5, forDisplay: "A")
        #expect(Shortcuts.jumpCombo(index: 0, displayKey: "A", store: store) == f5)
        #expect(Shortcuts.jumpCombo(index: 3, displayKey: "A", store: store) == f5)
        #expect(Shortcuts.jumpCombo(index: 0, displayKey: "B", store: store) == Shortcuts.defaultJump[0])
    }

    @Test func bindingsSurviveANewStore() {
        store.setBinding(f5, forDisplay: "A")
        store.setBinding(k, forDisplay: "B")
        store.setNext(k)
        store.setPrev(f5)
        let reopened = HotKeyStore(defaults: defaults)
        #expect(reopened.binding(forDisplay: "A") == f5)
        #expect(reopened.binding(forDisplay: "B") == k)
        #expect(Shortcuts.nextCombo(reopened) == k)
        #expect(Shortcuts.prevCombo(reopened) == f5)
    }

    @Test func clearingRevertsToTheDefault() {
        store.setBinding(f5, forDisplay: "A")
        store.setBinding(k, forDisplay: "B")
        store.setBinding(nil, forDisplay: "A")
        store.setNext(k)
        store.setNext(nil)
        #expect(store.binding(forDisplay: "A") == nil)
        #expect(store.binding(forDisplay: "B") == k)
        #expect(Shortcuts.nextCombo(store) == Shortcuts.defaultNext)
    }

    @Test func resetRemovesEverything() {
        store.setBinding(f5, forDisplay: "A")
        store.setNext(k)
        store.setPrev(k)
        store.resetAll()
        #expect(store.binding(forDisplay: "A") == nil)
        #expect(store.nextBinding() == nil)
        #expect(store.prevBinding() == nil)
    }

    @Test func readsPreferencesWrittenBy210() {
        defaults.set(Data(#"{"A":{"keyCode":96,"carbonModifiers":4608}}"#.utf8), forKey: "perDisplayBindings.v1")
        defaults.set(Data(#"{"keyCode":40,"carbonModifiers":2304}"#.utf8), forKey: "nextBinding.v1")
        defaults.set(Data(#"{"keyCode":96,"carbonModifiers":4608}"#.utf8), forKey: "prevBinding.v1")
        #expect(store.binding(forDisplay: "A") == f5)
        #expect(store.nextBinding() == k)
        #expect(store.prevBinding() == f5)
    }

    @Test func unreadablePreferencesFallBackToDefaults() {
        defaults.set(Data("not json".utf8), forKey: "perDisplayBindings.v1")
        defaults.set(Data("not json".utf8), forKey: "nextBinding.v1")
        #expect(store.binding(forDisplay: "A") == nil)
        #expect(Shortcuts.nextCombo(store) == Shortcuts.defaultNext)
    }
}

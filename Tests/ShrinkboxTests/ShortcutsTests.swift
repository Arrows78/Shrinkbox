import Carbon.HIToolbox
import Testing
@testable import Shrinkbox

@Suite("Shortcuts and result keys")
@MainActor
struct ShortcutsTests {
    @Test func defaultsAreDistinctAndNeedAModifier() {
        #expect(Set(HotkeyAction.allCases.map { $0.defaultCombo.display }).count == HotkeyAction.allCases.count)
        #expect(Set(HotkeyAction.allCases.map { $0.defaultCombo.keyCode }).count == HotkeyAction.allCases.count)
        #expect(HotkeyAction.allCases.allSatisfy { $0.defaultCombo.modifiers != 0 })
    }

    @Test func defaultsUseControlOptionShift() {
        let expected = UInt32(controlKey | optionKey | shiftKey)
        #expect(HotkeyAction.allCases.allSatisfy { $0.defaultCombo.modifiers == expected })
    }

    @Test func comboDisplayOrdersModifiers() {
        let all = KeyCombo(keyCode: 0, modifiers: UInt32(controlKey | optionKey | shiftKey | cmdKey), label: "o")
        #expect(all.display == "⌃⌥⇧⌘O")
        #expect(KeyCombo(keyCode: 0, modifiers: UInt32(cmdKey), label: "x").display == "⌘X")
    }

    @Test func comboRoundTripsThroughJSON() throws {
        let combo = HotkeyAction.optimiseClipboard.defaultCombo
        let back = try JSONDecoder().decode(KeyCombo.self, from: JSONEncoder().encode(combo))
        #expect(back == combo)
    }

    @Test func everyActionHasATitle() {
        #expect(HotkeyAction.allCases.allSatisfy { !$0.title.isEmpty })
    }

    @Test func resultKeysDoNotCollide() {
        let codes = ResultKeys.Key.allCases.map(\.code)
        #expect(Set(codes).count == codes.count)
        #expect(Set(ResultKeys.digitCodes).isDisjoint(with: codes))
        #expect(Set(ResultKeys.Key.allCases.map(\.letter)).count == codes.count)
        #expect(ResultKeys.Key.allCases.allSatisfy { !$0.title.isEmpty })
    }
}

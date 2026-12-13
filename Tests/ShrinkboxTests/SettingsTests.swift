import Foundation
import Testing
@testable import Shrinkbox

/// Everything that reads or writes the settings store runs in this one serial suite, on a throwaway store.
@Suite("Settings", .serialized)
@MainActor
struct SettingsTests {
    init() { Prefs.use(UserDefaults(suiteName: "dev.labs.shrinkbox.tests.\(UUID().uuidString)")!) }

    @Test func keysAreUnique() {
        #expect(Set(Prefs.all.map(\.key)).count == Prefs.all.count)
    }

    @Test func everyDefaultIsAcceptedByItsOwnKind() {
        for p in Prefs.all {
            switch p.kind {
            case .bool: #expect(["true", "false"].contains(p.defaultValue), "\(p.key)")
            case .int(let r): #expect(Int(p.defaultValue).map(r.contains) == true, "\(p.key)")
            case .double(let r): #expect(Double(p.defaultValue).map(r.contains) == true, "\(p.key)")
            case .choice(let o): #expect(o.contains(p.defaultValue), "\(p.key)")
            case .multi(let o): #expect(p.defaultValue.split(separator: ",").allSatisfy { o.contains(String($0)) }, "\(p.key)")
            case .text, .paths: break
            }
        }
    }

    @Test func defaultsComeFromTheCatalogue() {
        #expect(Prefs.bool("stripMetadata"))
        #expect(Prefs.int("batchModeFileCountThreshold") == 30)
        #expect(Prefs.string("floatingResultsCorner") == "bottomRight")
    }

    @Test func updatesAreCheckedAutomaticallyByDefault() {
        #expect(Prefs.bool(UpdateCheck.autoKey))
        #expect(Prefs.set(UpdateCheck.autoKey, "false") == nil)
        #expect(!Prefs.bool(UpdateCheck.autoKey))
    }

    @Test func validValuesAreStoredAndBadOnesRefused() {
        #expect(Prefs.set("batchModeFileCountThreshold", "40") == nil)
        #expect(Prefs.int("batchModeFileCountThreshold") == 40)
        #expect(Prefs.set("batchModeFileCountThreshold", "1") != nil)
        #expect(Prefs.int("batchModeFileCountThreshold") == 40)
        #expect(Prefs.set("floatingResultsCorner", "middle") != nil)
        #expect(Prefs.set("floatingResultsCorner", "topLeft") == nil)
        #expect(Prefs.set("nope", "1") != nil)
        #expect(Prefs.set("stripMetadata", "maybe") != nil)
    }

    @Test func listsAreCheckedItemByItem() {
        #expect(Prefs.set("formatsToConvertToJPEG", "heic, webp") == nil)
        #expect(Prefs.list("formatsToConvertToJPEG") == ["heic", "webp"])
        #expect(Prefs.set("formatsToConvertToJPEG", "heic, nonsense") != nil)
    }

    @Test func compressionTextIsValidated() {
        #expect(Prefs.set("imageCompression", "adaptive") == nil)
        #expect(Prefs.imageLevel == .adaptive)
        #expect(Prefs.set("imageCompression", "tiny") != nil)
        Prefs.reset("imageCompression")
        #expect(Prefs.imageLevel == .value(30))
    }

    @Test func schemaListsEverySetting() {
        let schema = Prefs.schema()
        for p in Prefs.all { #expect(schema.contains(p.key)) }
    }

    @Test func backupExportsOnlyWhatDiffersAndNeverTheScriptSwitch() throws {
        Prefs.set("stripMetadata", "false"); Prefs.set("mcpAllowScriptSteps", "true")
        let data = try #require(SettingsBackup.export())
        let root = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let settings = try #require(root["settings"] as? [String: String])
        #expect(settings["stripMetadata"] == "false")
        #expect(settings["preserveDates"] == nil)
        #expect(settings["mcpAllowScriptSteps"] == nil)
        #expect(root["app"] as? String == "Shrinkbox")
    }

    @Test func aFileThatIsNotABackupIsRefused() {
        #expect(SettingsBackup.restore(Data("{}".utf8)) == nil)
        #expect(SettingsBackup.restore(Data("nope".utf8)) == nil)
    }

    @Test func everyTriggerSettingGivesModifiers() {
        for name in ["controlCommand", "controlOption", "controlShift", "optionCommand", "controlOptionCommand"] {
            #expect(Prefs.set("triggerKeys", name) == nil)
            #expect(ResultKeys.trigger.modifiers != 0)
        }
    }
}

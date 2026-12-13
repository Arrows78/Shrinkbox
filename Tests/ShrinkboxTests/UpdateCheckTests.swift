import Foundation
import Testing
@testable import Shrinkbox

@Suite("Update check")
struct UpdateCheckTests {
    @Test(arguments: [("v0.10.0", "0.9.1"), ("1.0", "0.9.9"), ("0.5.2", "0.5.1"), ("2", "1.9.9")])
    func newerVersions(latest: String, current: String) {
        #expect(UpdateCheck.isNewer(latest, than: current))
    }

    @Test(arguments: [("0.2.0", "v0.2"), ("0.1.9", "0.2.0"), ("1.0.0", "1.0.0"), ("0.5.1", "0.5.1")])
    func notNewerVersions(latest: String, current: String) {
        #expect(!UpdateCheck.isNewer(latest, than: current))
    }

    @Test func dueOnceADayAndOnlyWhenSwitchedOn() {
        let now = Date()
        #expect(UpdateCheck.due(enabled: true, last: nil, now: now))
        #expect(UpdateCheck.due(enabled: true, last: now.addingTimeInterval(-86_400), now: now))
        #expect(!UpdateCheck.due(enabled: true, last: now.addingTimeInterval(-3_600), now: now))
        #expect(!UpdateCheck.due(enabled: false, last: nil, now: now))
        #expect(!UpdateCheck.due(enabled: false, last: now.addingTimeInterval(-200_000), now: now))
    }

    @Test func readsTheTagAndPageOfAReleaseAnswer() throws {
        let json: [String: Any] = ["tag_name": "v0.6.0", "html_url": "https://github.com/Arrows78/Shrinkbox/releases/tag/v0.6.0"]
        let latest = try #require(UpdateCheck.latest(from: json))
        #expect(latest.tag == "v0.6.0")
        #expect(latest.page?.host == "github.com")
        #expect(UpdateCheck.latest(from: ["message": "Not Found"]) == nil)
    }

    @Test func onlyGitHubIsAsked() throws {
        #expect(URL(string: UpdateCheck.api)?.host == "api.github.com")
        #expect(UpdateCheck.releasesPage.hasPrefix("https://github.com/"))
    }
}

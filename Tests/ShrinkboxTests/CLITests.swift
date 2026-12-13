import Testing
@testable import Shrinkbox

@Suite("Command line")
struct CLITests {
    @Test func valuedOptionsLongShortAndInline() {
        let a = Args(["--compression", "50", "-o", "%f-small", "--size=1200x630", "-r", "a.png", "b.png"],
                     valued: ["compression", "output", "size"], aliases: ["o": "output"])
        #expect(a.value("compression") == "50")
        #expect(a.value("output") == "%f-small")
        #expect(a.value("size") == "1200x630")
        #expect(a.has("r"))
        #expect(a.positional == ["a.png", "b.png"])
    }

    @Test func doubleDashEndsOptions() {
        let a = Args(["-r", "--", "-weird.png"], valued: [])
        #expect(a.has("r"))
        #expect(a.positional == ["-weird.png"])
    }

    @Test func negativeNumbersArePositional() {
        #expect(Args(["-5"], valued: []).positional == ["-5"])
    }

    @Test func aValuedOptionWithoutValueIsIgnored() {
        let a = Args(["--output"], valued: ["output"])
        #expect(a.value("output") == nil)
    }

    @Test func recognisesCommands() {
        #expect(CLI.isCommand(["shrinkbox", "optimise"]))
        #expect(CLI.isCommand(["shrinkbox", "mcp"]))
        #expect(!CLI.isCommand(["shrinkbox"]))
        #expect(!CLI.isCommand(["shrinkbox", "--selftest"]))
        #expect(!CLI.isCommand(["shrinkbox", "dance"]))
    }

    @Test func usageNamesEveryCommand() {
        for c in ["optimise", "crop", "downscale", "convert", "crop-pdf", "strip-exif", "pipeline", "settings", "mcp", "logs"] {
            #expect(CLI.usage.contains(c))
        }
    }
}

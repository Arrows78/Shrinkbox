import Testing
@testable import Shrinkbox

@Suite("Pipelines")
struct PipelineTests {
    @Test func parsesSteps() throws {
        let p = try PipelineParser.parse("crop(longEdge: 1600) -> convert(to: webp)")
        #expect(p.steps.count == 2)
    }

    @Test func describeThenParseRoundTrips() throws {
        let p = try PipelineParser.parse("crop(longEdge: 1600) -> convert(to: webp) -> optimise")
        #expect(try PipelineParser.parse(PipelineParser.describe(p)).steps == p.steps)
    }

    @Test func arrowsInsideQuotesAreNotSeparators() throws {
        #expect(try PipelineParser.parse("runScript(code: \"echo a -> b\") -> removeAudio").steps.count == 2)
    }

    @Test func bareSteps() throws {
        #expect(try PipelineParser.parse("removeAudio -> stripExif").steps == [.removeAudio, .stripExif])
    }

    @Test func filters() throws {
        let step = try PipelineParser.parse("ifNot(regex: \"^IMG\", types: jpeg png)").steps.first
        guard case .filter(let condition, let inverted)? = step else { Issue.record("not a filter"); return }
        #expect(condition.regex == "^IMG")
        #expect(condition.types == ["jpeg", "png"])
        #expect(inverted)
    }

    @Test func targetSize() throws {
        guard case .targetSize(let bytes, _)? = try PipelineParser.parse("targetSize(size: 10MB)").steps.first else { Issue.record("not a target size"); return }
        #expect(bytes == 10_000_000)
    }

    @Test(arguments: ["explode(now: yes)", "convert", "downscale(factor: 3)", "if(regex: \"(\")"])
    func refusesBadPipelines(_ text: String) {
        #expect(throws: (any Error).self) { try PipelineParser.parse(text) }
    }

    @Test(arguments: [
        "optimise -> convert(to: webp)", "targetSize(size: 10MB)", "crop(width: 1920) -> optimise(encoder: slowHighQuality)",
        "changeSpeed(factor: 2.0, frames: drop) -> removeAudio -> optimise(encoder: fast)", "convert(to: mp3) -> lowerBitrate(kbps: 128)",
        "if(regex: \"^screen ?shot\") -> optimise -> move(to: \"~/Pictures/Screenshots/%y/%m/\")", "watermark(image: \"%P/logo.png\", position: bottomRight) -> optimise",
    ])
    func documentedExamplesParse(_ text: String) throws {
        _ = try PipelineParser.parse(text)
    }

    @Test func everyReadyMadePipelineParsesAndCoversEveryKind() throws {
        for b in Builtins.all { _ = try PipelineParser.parse(b.steps) }
        #expect(Set(Builtins.all.map(\.id)).count == Builtins.all.count)
        #expect(Set(Builtins.all.map(\.kind)) == Set(MediaKind.allCases))
    }

    @Test func scriptStepsAreSpotted() throws {
        #expect(MCPServer.scriptStep(in: try PipelineParser.parse("optimise -> runScript(code: \"true\")")) != nil)
        #expect(MCPServer.scriptStep(in: try PipelineParser.parse("optimise")) == nil)
    }

    @Test func theGuideNamesEveryStep() {
        for step in ["optimise", "downscale", "convert", "crop", "targetSize", "stripExif", "watermark", "changeSpeed", "normalize", "runScript", "fork"] {
            #expect(Reference.pipelineGuide.contains(step))
        }
    }
}

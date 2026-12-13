import CoreGraphics
import Foundation
import Testing
@testable import Shrinkbox

@Suite("Levels, sizes, names and crops")
struct ValueTests {
    @Test func levelNamesAndNumbers() {
        #expect(Level("fast") == .fast)
        #expect(Level("smaller") == .smaller)
        #expect(Level("custom:30") == .value(30))
        #expect(Level("75") == .value(75))
        #expect(Level("adaptive") == .adaptive)
        #expect(Level("lossless") == .lossless)
    }

    @Test(arguments: ["heavy", "101", "-5", ""])
    func levelRefusesNonsense(_ text: String) {
        #expect(Level(text) == nil)
    }

    @Test func imageQualityFallsAsCompressionRises() {
        #expect(Level.value(10).imageQuality > Level.value(90).imageQuality)
        #expect(Level.lossless.imageQuality == 1)
    }

    @Test func cropSpecs() {
        #expect(CropSpec.parse("1200x630")?.width == 1200)
        #expect(CropSpec.parse("16:9")?.aspect == 16.0 / 9)
        #expect(CropSpec.parse("1920", longEdge: true)?.longEdge == 1920)
        #expect(CropSpec.parse("x630")?.height == 630)
        #expect(CropSpec.parse("abc") == nil)
        #expect(CropSpec.parse("0:5") == nil)
    }

    @Test func cropPlans() {
        let landscape = ImageEngine.plan(CropSpec.parse("1:1")!, for: (400, 200))
        #expect(landscape?.output.0 == 200 && landscape?.output.1 == 200)
        let wide = ImageEngine.plan(CropSpec.parse("16:9")!, for: (400, 400))
        #expect(wide?.output.0 == 400 && wide?.output.1 == 225)
        #expect(ImageEngine.plan(CropSpec.parse("5000", longEdge: true)!, for: (400, 200)) == nil)
        #expect(ImageEngine.plan(CropSpec.parse("100x100")!, for: (400, 200))?.output.0 == 100)
    }

    @Test func sizeUnits() {
        #expect(Files.parseSize("500KB") == 500_000)
        #expect(Files.parseSize("10MB") == 10_000_000)
        #expect(Files.parseSize("1.5gb") == 1_500_000_000)
        #expect(Files.parseSize("2MiB") == 2_097_152)
        #expect(Files.parseSize("123") == 123)
    }

    @Test func formatsAndKinds() {
        #expect(Media.sameFormat("jpg", "JPEG"))
        #expect(Media.sameFormat("tif", "tiff"))
        #expect(!Media.sameFormat("png", "jpeg"))
        #expect(Media.kind(ofExtension: "HEIC") == .image)
        #expect(Media.kind(ofExtension: "mov") == .video)
        #expect(Media.kind(ofExtension: "flac") == .audio)
        #expect(Media.kind(ofExtension: "pdf") == .pdf)
        #expect(Media.kind(ofExtension: "txt") == nil)
    }

    private let source = URL(fileURLWithPath: "/tmp/shots/Screen Shot.png")

    @Test func nameTemplates() {
        #expect(NameTemplate.expand("%P/optimised/%f.%e", source: source) == "/tmp/shots/optimised/Screen Shot.png")
        #expect(NameTemplate.expand("%f-%i-%z", source: source, size: "1200x630", counter: 7) == "Screen Shot-7-1200x630")
        #expect(NameTemplate.expand("%y-%m-%d", source: source, date: Date(timeIntervalSince1970: 0)).count == 10)
    }

    @Test func placements() {
        #expect(Placement("inPlace") == .inPlace)
        #expect(Placement("same-folder") == .sameFolder)
        #expect(Placement("temporary") == .temporary)
        #expect(Placement("~/Out/") == .folder("~/Out/"))
        let same = Output.resolve(source: source, ext: "webp", placement: .sameFolder, template: "%f-small")
        #expect(same.lastPathComponent == "Screen Shot-small.webp")
        #expect(same.deletingLastPathComponent().path == "/tmp/shots")
    }

    @Test func outcomeLabels() {
        var o = Outcome(original: source, output: source, kind: .image, originalSize: 100, newSize: 250)
        #expect(o.changeLabel == "+150%")
        o.newSize = 25
        #expect(o.changeLabel == "-75%")
        #expect(o.percent == 75)
    }

    @Test func engineScales() {
        #expect(AudioEngine.bitrate(for: .value(100), source: 64, factor: nil, explicit: nil) <= 64)
        #expect(AudioEngine.bitrates.contains(AudioEngine.bitrate(for: .value(40), source: 320, factor: nil, explicit: nil)))
        #expect(PDFEngine.dpi(for: .value(5), aggressive: false) > PDFEngine.dpi(for: .value(95), aggressive: false))
        #expect(PDFEngine.dpi(for: .lossless, aggressive: false) == 300)
        #expect(VideoEngine.atempoChain(4).contains("atempo=2.0,atempo=2.0"))
        #expect(VideoEngine.atempoChain(0.25).contains("atempo=0.5"))
    }
}

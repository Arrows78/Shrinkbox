import AppIntents
import Foundation
import UniformTypeIdentifiers

// Shrinkbox's actions for the Shortcuts app. Each one builds a pipeline and runs it with the same runner as the
// command line, so a shortcut and a terminal give the same file. Results go to the working folder and the files a
// shortcut passes in are never changed.

struct ShortcutError: Error, CustomLocalizedStringResourceConvertible {
    var message: String
    var localizedStringResource: LocalizedStringResource { "\(message)" }
}

enum ShortcutRunner {
    /// The file on disk behind what a shortcut gave: its own file when it has one, a copy of its data otherwise.
    static func resolve(_ file: IntentFile) throws -> URL {
        if let url = file.fileURL, FileManager.default.fileExists(atPath: url.path) { return url }
        var ext = (file.filename as NSString).pathExtension
        if ext.isEmpty { ext = file.type?.preferredFilenameExtension ?? "" }
        let base = (file.filename as NSString).deletingPathExtension
        let url = Workspace.temp(ext: ext, name: base.isEmpty ? "file" : base)
        do { try file.data.write(to: url) } catch { throw ShortcutError(message: L("Cannot write %@", url.lastPathComponent)) }
        return url
    }

    /// Runs the steps on every file, a few at a time, and returns the results in the order of the files.
    static func run(_ files: [IntentFile], steps: [Step]) async throws -> [IntentFile] {
        guard !files.isEmpty else { throw ShortcutError(message: L("No supported file found")) }
        return try await run(urls: try files.map(resolve), steps: steps)
    }

    static func run(urls: [URL], steps: [Step]) async throws -> [IntentFile] {
        guard !urls.isEmpty else { throw ShortcutError(message: L("No supported file found")) }
        let pipeline = Pipeline(steps: steps)
        let limit = max(1, min(4, ProcessInfo.processInfo.activeProcessorCount / 2))
        var outputs = [URL?](repeating: nil, count: urls.count)
        try await withThrowingTaskGroup(of: (Int, URL).self) { group in
            var next = 0
            func add() {
                let i = next, url = urls[i]; next += 1
                group.addTask {
                    var ctx = RunContext(source: .manual); ctx.forceTemporary = true; ctx.counter = i + 1
                    do { return (i, try await Runner.run(url, pipeline, context: ctx).output) }
                    catch { throw ShortcutError(message: "\(url.lastPathComponent): \(error.localizedDescription)") }
                }
            }
            while next < min(limit, urls.count) { add() }
            while let (i, out) = try await group.next() {
                outputs[i] = out
                if next < urls.count { add() }
            }
        }
        return outputs.compactMap { $0 }.map { IntentFile(fileURL: $0, filename: $0.lastPathComponent) }
    }

    static func optimise(compression: Int?, aggressive: Bool) -> Step {
        .optimise(encoder: aggressive ? "aggressive" : nil, compression: compression.map(String.init), adaptive: nil, dpi: nil, location: "temporary")
    }
}

// MARK: Intents

struct OptimiseFilesIntent: AppIntent {
    static let title: LocalizedStringResource = "Optimise files"
    static let description = IntentDescription("Makes images, videos, audio files and PDFs smaller.")
    static var parameterSummary: some ParameterSummary { Summary("Optimise \(\.$files)") }

    @Parameter(title: "Files") var files: [IntentFile]
    @Parameter(title: "Compression", description: "5 keeps the quality, 100 gives the smallest file. Empty: the level of the settings.") var compression: Int?
    @Parameter(title: "Aggressive", default: false) var aggressive: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        if let c = compression, !(5...100).contains(c) { throw ShortcutError(message: L("Compression must be between 5 and 100")) }
        return .result(value: try await ShortcutRunner.run(files, steps: [ShortcutRunner.optimise(compression: compression, aggressive: aggressive)]))
    }
}

struct OptimiseLinkIntent: AppIntent {
    static let title: LocalizedStringResource = "Optimise a link"
    static let description = IntentDescription("Downloads the file behind a link and makes it smaller.")
    static var parameterSummary: some ParameterSummary { Summary("Optimise the file at \(\.$url)") }

    @Parameter(title: "Link") var url: URL

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" else { throw ShortcutError(message: L("Give a web link")) }
        let file = try await Fetch.download(url)
        return .result(value: try await ShortcutRunner.run(urls: [file], steps: [ShortcutRunner.optimise(compression: nil, aggressive: false)]))
    }
}

enum ImageFormat: String, AppEnum {
    case jpeg, png, webp, heic, avif, tiff, gif
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Image format"
    static let caseDisplayRepresentations: [ImageFormat: DisplayRepresentation] = [
        .jpeg: "JPEG", .png: "PNG", .webp: "WebP", .heic: "HEIC", .avif: "AVIF", .tiff: "TIFF", .gif: "GIF"]
}

struct ConvertImagesIntent: AppIntent {
    static let title: LocalizedStringResource = "Convert images"
    static let description = IntentDescription("Changes the format of images.")
    static var parameterSummary: some ParameterSummary { Summary("Convert \(\.$files) to \(\.$format)") }

    @Parameter(title: "Images") var files: [IntentFile]
    @Parameter(title: "Format", default: .jpeg) var format: ImageFormat
    @Parameter(title: "Lossless", default: false) var lossless: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        guard ImageEngine.canWrite(format.rawValue) else { throw ShortcutError(message: L("Shrinkbox cannot write %@ images on this Mac", format.rawValue.uppercased())) }
        return .result(value: try await ShortcutRunner.run(files, steps: [.convert(to: format.rawValue, location: "temporary"), .optimise(encoder: nil, compression: lossless ? "lossless" : nil, adaptive: nil, dpi: nil, location: "temporary")]))
    }
}

enum VideoFormat: String, AppEnum {
    case mp4, hevc, gif, mov, webm
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Video format"
    static let caseDisplayRepresentations: [VideoFormat: DisplayRepresentation] = [
        .mp4: "MP4 (H.264)", .hevc: "MP4 (HEVC)", .gif: "Animated GIF", .mov: "MOV", .webm: "WebM"]
}

struct ConvertVideosIntent: AppIntent {
    static let title: LocalizedStringResource = "Convert videos"
    static let description = IntentDescription("Changes the format of videos.")
    static var parameterSummary: some ParameterSummary { Summary("Convert \(\.$files) to \(\.$format)") }

    @Parameter(title: "Videos") var files: [IntentFile]
    @Parameter(title: "Format", default: .mp4) var format: VideoFormat

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        if format == .webm, !Tool.ffmpeg.available { throw ShortcutError(message: L("WebM needs ffmpeg: brew install ffmpeg")) }
        return .result(value: try await ShortcutRunner.run(files, steps: [.convert(to: format.rawValue, location: "temporary")]))
    }
}

enum AudioFormat: String, AppEnum {
    case m4a, mp3, flac, wav
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Audio format"
    static let caseDisplayRepresentations: [AudioFormat: DisplayRepresentation] = [
        .m4a: "AAC (M4A)", .mp3: "MP3", .flac: "FLAC", .wav: "WAV"]
}

struct ConvertAudioIntent: AppIntent {
    static let title: LocalizedStringResource = "Convert audio"
    static let description = IntentDescription("Changes the format of audio files.")
    static var parameterSummary: some ParameterSummary { Summary("Convert \(\.$files) to \(\.$format)") }

    @Parameter(title: "Audio files") var files: [IntentFile]
    @Parameter(title: "Format", default: .m4a) var format: AudioFormat

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        if format == .mp3, !Tool.ffmpeg.available { throw ShortcutError(message: L("MP3 needs ffmpeg: brew install ffmpeg")) }
        return .result(value: try await ShortcutRunner.run(files, steps: [.convert(to: format.rawValue, location: "temporary")]))
    }
}

struct CropFilesIntent: AppIntent {
    static let title: LocalizedStringResource = "Crop and resize"
    static let description = IntentDescription("Crops images, videos and PDFs to a size, a long edge or a shape such as 16:9.")
    static var parameterSummary: some ParameterSummary { Summary("Crop \(\.$files) to \(\.$size)") }

    @Parameter(title: "Files") var files: [IntentFile]
    @Parameter(title: "Size", description: "1200x630, 1920, x630 or 16:9", default: "1920x1080") var size: String
    @Parameter(title: "Use the size as the long edge", default: false) var longEdge: Bool
    @Parameter(title: "Smart crop", default: false) var smartCrop: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        guard CropSpec.parse(size, longEdge: longEdge) != nil else { throw ShortcutError(message: L("Invalid crop size “%@”", size)) }
        return .result(value: try await ShortcutRunner.run(files, steps: [.crop(spec: size, longEdge: longEdge, smart: smartCrop, location: "temporary")]))
    }
}

struct DownscaleFilesIntent: AppIntent {
    static let title: LocalizedStringResource = "Downscale"
    static let description = IntentDescription("Reduces the resolution of images and videos by a factor.")
    static var parameterSummary: some ParameterSummary { Summary("Downscale \(\.$files) to \(\.$factor)") }

    @Parameter(title: "Files") var files: [IntentFile]
    @Parameter(title: "Factor", description: "0.5 halves the width and the height.", default: 0.5, controlStyle: .field, inclusiveRange: (0.05, 1.0)) var factor: Double

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        guard factor > 0, factor <= 1 else { throw ShortcutError(message: L("downscale needs a factor between 0 and 1")) }
        return .result(value: try await ShortcutRunner.run(files, steps: [.downscale(factor: factor, location: "temporary")]))
    }
}

struct ChangeSpeedIntent: AppIntent {
    static let title: LocalizedStringResource = "Change the playback speed"
    static let description = IntentDescription("Speeds up or slows down videos and audio files.")
    static var parameterSummary: some ParameterSummary { Summary("Play \(\.$files) at \(\.$factor)× speed") }

    @Parameter(title: "Files") var files: [IntentFile]
    @Parameter(title: "Speed", description: "2 plays twice as fast, 0.5 half as fast.", default: 2.0, controlStyle: .field, inclusiveRange: (0.1, 10.0)) var factor: Double

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        guard factor >= 0.1, factor <= 10 else { throw ShortcutError(message: L("changeSpeed needs a factor")) }
        return .result(value: try await ShortcutRunner.run(files, steps: [.changeSpeed(factor: factor, frames: nil), .optimise(encoder: nil, compression: nil, adaptive: nil, dpi: nil, location: "temporary")]))
    }
}

struct StripMetadataIntent: AppIntent {
    static let title: LocalizedStringResource = "Strip metadata"
    static let description = IntentDescription("Removes the location, the camera and the other metadata of images and videos.")
    static var parameterSummary: some ParameterSummary { Summary("Strip the metadata of \(\.$files)") }

    @Parameter(title: "Files") var files: [IntentFile]

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        .result(value: try await ShortcutRunner.run(files, steps: [.stripExif]))
    }
}

struct RunPipelineIntent: AppIntent {
    static let title: LocalizedStringResource = "Run a pipeline"
    static let description = IntentDescription("Runs a saved pipeline, or steps such as crop(longEdge: 1600) -> convert(to: webp), on files.")
    static var parameterSummary: some ParameterSummary { Summary("Run \(\.$pipeline) on \(\.$files)") }

    @Parameter(title: "Files") var files: [IntentFile]
    @Parameter(title: "Pipeline", description: "The name of a saved pipeline, or its steps") var pipeline: String

    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> {
        let resolved: (pipeline: Pipeline, saved: SavedPipeline?)
        do { resolved = try Library.resolve(pipeline) } catch { throw ShortcutError(message: error.localizedDescription) }
        // A script runs arbitrary code, and a shortcut can come from anyone: the switch that guards agents guards this too.
        if let bad = MCPServer.scriptStep(in: resolved.pipeline), !Prefs.bool("mcpAllowScriptSteps") {
            throw ShortcutError(message: L("The pipeline has a script step (%@). Turn on “Allow agents to write script steps” in Settings › Agents to run it.", bad))
        }
        var steps = resolved.pipeline.steps
        if let s = resolved.saved, !s.skipOptimisation { steps.insert(.optimise(encoder: nil, compression: nil, adaptive: nil, dpi: nil, location: nil), at: 0) }
        return .result(value: try await ShortcutRunner.run(files, steps: steps))
    }
}

import SwiftUI
import AppKit
import QuickLookUI

extension MediaKind {
    /// The colour of a kind of file: its thumbnail ring, its progress bar, its dot in the compact list.
    var tint: Color {
        switch self {
        case .image: Color(red: 0.36, green: 0.55, blue: 1.0)
        case .video: Color(red: 1.0, green: 0.42, blue: 0.40)
        case .audio: Color(red: 1.0, green: 0.68, blue: 0.20)
        case .pdf: Color(red: 0.93, green: 0.36, blue: 0.55)
        }
    }
}

enum CardStyle {
    static let radius: CGFloat = 20
    static let dim = Color.white.opacity(0.74)
    /// Text that carries a value (the sizes, the dimensions): nearly white.
    static let secondary = Color.white.opacity(0.86)
    static let good = Color(red: 0.42, green: 0.90, blue: 0.55)
    static let warn = Color(red: 1.0, green: 0.72, blue: 0.35)

    /// Dark glass: readable over any wallpaper.
    static func glass<S: InsettableShape>(_ shape: S) -> some View {
        ZStack {
            shape.fill(.ultraThinMaterial)
            shape.fill(Color.black.opacity(0.76))
            shape.fill(LinearGradient(colors: [Color.white.opacity(0.07), Color.white.opacity(0)], startPoint: .top, endPoint: .center))
            shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(0.30), Color.white.opacity(0.10)], startPoint: .top, endPoint: .bottom), lineWidth: 0.7)
        }
    }
}

/// The floating stack of results: full cards, or one line each when there are many.
struct ResultsView: View {
    @ObservedObject var model = ResultsModel.shared

    var body: some View {
        VStack(alignment: .trailing, spacing: Design.Space.snug) {
            if model.items.count > 1 { StackHeader(count: model.items.count) }
            ForEach(model.items.suffix(8)) { item in
                row(item).transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity.combined(with: .scale(scale: 0.92))))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.82), value: model.items.map(\.id))
        .padding(Design.Space.m)
        .frame(width: model.compact ? 320 : 388, alignment: .trailing)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private func row(_ item: ResultItem) -> some View {
        if model.compact { CompactRow(item: item) } else { ResultCard(item: item) }
    }
}

/// "3 files · saved 12 MB" with Copy all and Clear all.
private struct StackHeader: View {
    let count: Int
    @ObservedObject var model = ResultsModel.shared

    private var saved: Int64 { model.items.compactMap { $0.outcome?.saved }.reduce(0, +) }

    var body: some View {
        HStack(spacing: Design.Space.s) {
            Text(verbatim: saved > 0 ? L("%d files · saved %@", count, Files.human(saved)) : L("%d files", count))
                .font(Design.labelStrong).foregroundStyle(CardStyle.dim)
                .padding(.horizontal, Design.Space.snug).padding(.vertical, Design.Space.tight)
                .background(CardStyle.glass(Capsule()))
            Spacer(minLength: 0)
            HeaderButton(symbol: "doc.on.doc", title: "Copy all") { model.copyAll() }
            HeaderButton(symbol: "xmark", title: "Clear all") { model.clearAll() }
        }
    }
}

private struct HeaderButton: View {
    let symbol: String
    let title: LocalizedStringKey
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol).font(Design.labelStrong).padding(.horizontal, Design.Space.snug).padding(.vertical, Design.Space.tight)
                .background(CardStyle.glass(Capsule()))
                .overlay(Capsule().fill(Color.white.opacity(hover ? 0.12 : 0)))
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .animation(.easeOut(duration: 0.12), value: hover)
    }
}

/// A thumbnail with a ring in the colour of its kind and a check when it is done.
struct Thumb: View {
    @ObservedObject var item: ResultItem
    var size: CGFloat

    private var done: Bool { if case .done = item.state { true } else { false } }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
        ZStack {
            if let t = item.thumbnail {
                Image(nsImage: t).resizable().scaledToFill().frame(width: size, height: size).clipShape(shape)
            } else {
                shape.fill(LinearGradient(colors: [item.kind.tint.opacity(0.55), item.kind.tint.opacity(0.22)], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: item.kind.symbol).font(.system(size: size * 0.4, weight: .semibold)).foregroundStyle(.white.opacity(0.9))
            }
            shape.strokeBorder(item.kind.tint.opacity(0.55), lineWidth: 1.2)
            if done {
                Image(systemName: "checkmark.circle.fill").font(.system(size: size * 0.3)).symbolRenderingMode(.palette).foregroundStyle(.white, Color.green)
                    .frame(width: size, height: size, alignment: .bottomTrailing).offset(x: 4, y: 4)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
    }
}

/// "-75%" in a coloured capsule, then the sizes.
struct SizeLine: View {
    @ObservedObject var item: ResultItem

    var body: some View {
        switch item.state {
        case .waiting: Text("Waiting").foregroundStyle(CardStyle.dim)
        case .running(let p): RunningLine(item: item, progress: p)
        case .done: if let o = item.outcome { DoneLine(item: item, outcome: o) }
        case .skipped(let m): Label(m, systemImage: "checkmark").font(Design.label).foregroundStyle(CardStyle.dim)
        case .failed(let m): Label(m, systemImage: "exclamationmark.triangle.fill").font(Design.label).foregroundStyle(.orange).lineLimit(2)
        case .restored: Label("Original restored", systemImage: "arrow.uturn.backward").font(Design.label).foregroundStyle(CardStyle.dim)
        }
    }
}

private struct DoneLine: View {
    @ObservedObject var item: ResultItem
    let outcome: Outcome
    @State private var now: MediaInfo?

    private var tint: Color {
        if outcome.percent > 0 { return CardStyle.good }
        return outcome.newSize > outcome.originalSize ? CardStyle.warn : CardStyle.dim
    }

    var body: some View {
        let fraction: Double = outcome.originalSize > 0 ? Double(outcome.newSize) / Double(outcome.originalSize) : 1
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: Design.Space.s) {
                Text(verbatim: outcome.changeLabel).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(tint)
                    .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.hairline).background(tint.opacity(0.18), in: Capsule())
                Text(verbatim: "\(Files.human(outcome.originalSize)) → \(Files.human(outcome.newSize))").font(.system(size: 12, design: .rounded)).monospacedDigit().foregroundStyle(CardStyle.secondary)
            }
            SavingBar(fraction: fraction, tint: tint)
            HStack(spacing: Design.Space.tight) {
                if let line = MediaInfo.line(before: item.originalInfo, after: now) {
                    Text(verbatim: line).font(Design.labelRounded).monospacedDigit().foregroundStyle(CardStyle.dim).lineLimit(1)
                }
                if item.isClipboard {
                    Label("In the clipboard", systemImage: "doc.on.clipboard.fill").font(.system(size: 10, weight: .semibold)).labelStyle(.titleAndIcon)
                        .foregroundStyle(item.kind.tint).padding(.horizontal, Design.Space.tight).padding(.vertical, 1.5).background(item.kind.tint.opacity(0.16), in: Capsule())
                }
            }
        }
        // The file after the work, read again each time it changes (a downscale, a crop, a conversion).
        .task(id: "\(outcome.output.path)|\(outcome.newSize)") { now = await MediaInfoReader.read(outcome.output, kind: item.kind) }
    }
}

/// How much of the original is left, as a thin bar.
private struct SavingBar: View {
    let fraction: Double
    let tint: Color

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.18))
                Capsule().fill(tint).frame(width: max(4, g.size.width * min(1, fraction)))
            }
        }.frame(height: 3)
    }
}

private struct RunningLine: View {
    @ObservedObject var item: ResultItem
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(verbatim: item.label ?? L("Optimising…")).font(Design.label).foregroundStyle(CardStyle.dim)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.2))
                    if progress > 0 { Capsule().fill(item.kind.tint).frame(width: max(6, g.size.width * progress)) }
                    else { IndeterminateBar(tint: item.kind.tint, width: g.size.width) }
                }
            }.frame(height: 4)
        }
    }
}

private struct IndeterminateBar: View {
    let tint: Color
    let width: CGFloat
    @State private var run = false

    var body: some View {
        Capsule().fill(tint).frame(width: width * 0.3)
            .offset(x: run ? width * 0.7 : 0)
            .onAppear { withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { run = true } }
    }
}

struct ResultCard: View {
    @ObservedObject var item: ResultItem
    @ObservedObject var model = ResultsModel.shared
    @State private var hovering = false

    var body: some View {
        HStack(alignment: .top, spacing: Design.Space.m) {
            Thumb(item: item, size: 64).onDrag { model.dragProvider(item) }
                .onTapGesture { if !item.isBusy { QuickLook.show(item.current) } }.tip(L("Quick Look")).pointer()
            VStack(alignment: .leading, spacing: Design.Space.tight) {
                HStack(alignment: .firstTextBaseline, spacing: Design.Space.tight) {
                    Text(verbatim: item.current.lastPathComponent).font(Design.titleStrong).lineLimit(1).truncationMode(.middle)
                    Spacer(minLength: 0)
                    CloseButton(item: item, visible: hovering)
                }
                SizeLine(item: item)
                if !item.isBusy { ActionRow(item: item) }
            }
        }
        .padding(Design.Space.m)
        .background(CardStyle.glass(RoundedRectangle(cornerRadius: CardStyle.radius, style: .continuous)))
        .shadow(color: .black.opacity(hovering ? 0.45 : 0.32), radius: hovering ? 16 : 10, y: hovering ? 8 : 5)
        .scaleEffect(hovering ? 1.012 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: hovering)
        .onHover { hovering = $0; if $0 { model.hovered = item.id; model.holdOpen(item) } else { if model.hovered == item.id { model.hovered = nil }; if !item.isBusy { model.scheduleHide(item) } } }
        .contextMenu { ActionMenu(item: item) }
    }
}

private struct CloseButton: View {
    @ObservedObject var item: ResultItem
    let visible: Bool
    @ObservedObject var model = ResultsModel.shared

    var body: some View {
        Button { if item.isBusy { model.stop(item) } else { model.dismiss(item) } } label: {
            Image(systemName: item.isBusy ? "stop.fill" : "xmark").font(Design.microStrong).frame(width: 18, height: 18)
                .background(Color.white.opacity(0.16), in: Circle())
        }
        .buttonStyle(.plain).foregroundStyle(CardStyle.secondary)
        .opacity(visible || item.isBusy ? 1 : 0.6)
        .tip(item.isBusy ? L("Stop") : L("Dismiss")).pointer()
    }
}

struct CompactRow: View {
    @ObservedObject var item: ResultItem
    @ObservedObject var model = ResultsModel.shared
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 9) {
            if Prefs.bool("showCompactImages") { Thumb(item: item, size: 24) }
            else { Circle().fill(item.kind.tint).frame(width: 8, height: 8).padding(.leading, Design.Space.hairline) }
            Text(verbatim: item.current.lastPathComponent).font(.system(size: 11, weight: .medium)).lineLimit(1).truncationMode(.middle)
            Spacer(minLength: 4)
            trailing
            Menu { ActionMenu(item: item) } label: {
                Image(systemName: "ellipsis").font(.system(size: 11, weight: .bold)).frame(width: 20, height: 20).background(Color.white.opacity(hovering ? 0.14 : 0), in: Circle())
            }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().tip(L("More")).pointer()
        }
        .padding(.horizontal, Design.Space.m).padding(.vertical, 7)
        .background(CardStyle.glass(Capsule()))
        .onHover { hovering = $0 }
        .onDrag { model.dragProvider(item) }
    }

    @ViewBuilder private var trailing: some View {
        if let p = item.progress {
            ProgressView(value: p > 0 ? p : nil).progressViewStyle(.circular).controlSize(.small)
        } else if let o = item.outcome, case .done = item.state {
            Text(verbatim: o.changeLabel).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(changeTint(o))
        } else if case .failed = item.state {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
        }
    }

    private func changeTint(_ o: Outcome) -> Color {
        if o.percent > 0 { return CardStyle.good }
        return o.newSize > o.originalSize ? CardStyle.warn : CardStyle.dim
    }
}

/// The look of a round icon button.
struct RoundFace: View {
    let symbol: String
    let hover: Bool

    var body: some View {
        Image(systemName: symbol).font(Design.labelStrong).foregroundStyle(Color.white.opacity(hover ? 1 : 0.92))
            .frame(width: 26, height: 26)
            .background(Circle().fill(Color.white.opacity(hover ? 0.28 : 0.15)))
            .overlay(Circle().strokeBorder(Color.white.opacity(hover ? 0.35 : 0.14), lineWidth: 0.6))
            .scaleEffect(hover ? 1.08 : 1)
            .animation(.easeOut(duration: 0.12), value: hover)
    }
}

/// A round icon button that lights up under the pointer, with its tooltip and the pointing hand.
struct RoundIcon: View {
    let symbol: String
    let tip: String

    @State private var hover = false

    var body: some View {
        RoundFace(symbol: symbol, hover: hover).onHover { hover = $0 }.tip(tip).pointer()
    }
}

/// A round icon button that opens a menu. A menu draws its label itself and sends it no hover events, so the
/// highlight, the tooltip and the pointing hand are set on the menu.
struct RoundMenu<Items: View>: View {
    let symbol: String
    let tip: String
    @ViewBuilder var items: () -> Items

    @State private var hover = false

    var body: some View {
        Menu { items() } label: { RoundFace(symbol: symbol, hover: hover) }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
            .onHover { hover = $0 }.tip(tip).pointer()
    }
}

struct ActionRow: View {
    @ObservedObject var item: ResultItem
    @ObservedObject var model = ResultsModel.shared

    var body: some View {
        let ids = Prefs.list("floatingResultActions")
        HStack(spacing: 5) {
            ForEach(ids, id: \.self) { id in ActionButton(item: item, id: id) }
            Spacer(minLength: 0)
            RoundMenu(symbol: "ellipsis", tip: L("More")) { ActionMenu(item: item) }
            if item.kind != .audio { FormatMenu(item: item) }
        }
    }
}

/// The format of the file, to change by clicking.
struct FormatMenu: View {
    @ObservedObject var item: ResultItem
    @ObservedObject var model = ResultsModel.shared

    static func targets(for kind: MediaKind) -> [String] {
        switch kind {
        case .image: ["jpeg", "png", "webp", "avif", "heic", "gif"].filter { ImageEngine.canWrite($0) }
        case .video: ["mp4", "hevc", "gif", "webm"].filter { $0 != "webm" || Tool.ffmpeg.available }
        case .audio: ["m4a", "mp3", "flac", "wav"].filter { $0 != "mp3" || Tool.ffmpeg.available }
        case .pdf: []
        }
    }

    var body: some View {
        let ext = item.current.pathExtension.uppercased()
        let options = Self.targets(for: item.kind).filter { !Media.sameFormat($0, item.current.pathExtension) }
        if options.isEmpty { chip(ext, tint: Color.white.opacity(0.5)) }
        else {
            Menu {
                ForEach(options, id: \.self) { o in Button(o.uppercased()) { model.convert(item, to: o) } }
            } label: { chip(ext, tint: item.kind.tint) }
                .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().tip(L("Change the format")).pointer()
        }
    }

    private func chip(_ text: String, tint: Color) -> some View {
        Text(verbatim: text).font(.system(size: 10, weight: .heavy, design: .rounded)).foregroundStyle(tint)
            .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs).background(tint.opacity(0.16), in: Capsule())
    }
}

struct ActionButton: View {
    @ObservedObject var item: ResultItem
    let id: String
    @ObservedObject var model = ResultsModel.shared

    var body: some View {
        switch id {
        case "downscale" where item.kind != .pdf:
            RoundMenu(symbol: "arrow.down.right.and.arrow.up.left", tip: L("Downscale")) {
                ForEach([0.75, 0.5, 0.33, 0.25], id: \.self) { f in Button(L("Downscale to %d%%", Int(f * 100))) { model.downscale(item, factor: f) } }
            }
        case "compression":
            Button { model.compress(item, aggressive: false) } label: { RoundIcon(symbol: "wand.and.stars", tip: L("Optimise again")) }.buttonStyle(.plain)
        case "aggressiveOptimisation":
            Button { model.compress(item, aggressive: true) } label: { RoundIcon(symbol: "bolt.fill", tip: L("Aggressive optimisation")) }.buttonStyle(.plain)
        case "crop" where item.kind != .audio:
            RoundMenu(symbol: "crop", tip: L("Crop")) { CropMenuItems(item: item) }
        case "targetSize":
            RoundMenu(symbol: "scalemass", tip: L("Target size")) {
                ForEach([("500 KB", 500_000), ("1 MB", 1_000_000), ("10 MB", 10_000_000), ("16 MB", 16_000_000), ("25 MB", 25_000_000)], id: \.0) { l, b in Button(L("Fit under %@", l)) { model.fit(item, bytes: Int64(b)) } }
            }
        case "share":
            ShareLink(item: item.current) { RoundIcon(symbol: "square.and.arrow.up", tip: L("Share")) }.buttonStyle(.plain)
        case "restoreOptimise":
            if item.outcome?.backup != nil || item.state == .restored {
                Button { if item.state == .restored { model.optimiseAgain(item) } else { model.restore(item) } } label: {
                    RoundIcon(symbol: item.state == .restored ? "wand.and.stars" : "arrow.uturn.backward", tip: L(item.state == .restored ? "Optimise" : "Restore the original"))
                }.buttonStyle(.plain)
            }
        case "copyToClipboard": Button { model.copy(item) } label: { RoundIcon(symbol: "doc.on.doc", tip: L("Copy")) }.buttonStyle(.plain)
        case "showInFinder": Button { model.showInFinder(item) } label: { RoundIcon(symbol: "folder", tip: L("Show in Finder")) }.buttonStyle(.plain)
        case "quickLook": Button { QuickLook.show(item.current) } label: { RoundIcon(symbol: "eye", tip: L("Quick Look")) }.buttonStyle(.plain)
        case "saveAs": Button { model.saveAs(item) } label: { RoundIcon(symbol: "square.and.arrow.down", tip: L("Save as…")) }.buttonStyle(.plain)
        case "airDrop": Button { AirDrop.send([item.current]) } label: { RoundIcon(symbol: "airplayaudio", tip: L("Send with AirDrop")) }.buttonStyle(.plain)
        case "addToShelf":
            if let app = ShelfApps.current { Button { ShelfApps.shelve([item.current]); model.sentAway(item) } label: { RoundIcon(symbol: "tray.and.arrow.down", tip: L("Add to %@", app)) }.buttonStyle(.plain) }
        case "uploadWithDropshare":
            if ShelfApps.dropshare != nil { Button { ShelfApps.upload([item.current]); model.sentAway(item) } label: { RoundIcon(symbol: "icloud.and.arrow.up", tip: L("Upload with Dropshare")) }.buttonStyle(.plain) }
        case "compare":
            if item.outcome?.backup != nil { Button { CompareWindow.show(item) } label: { RoundIcon(symbol: "square.split.2x1", tip: L("Compare before and after")) }.buttonStyle(.plain) }
        default:
            if let (kind, name) = Builtins.parseAction(id), kind == item.kind {
                Button { model.runPipeline(item, name) } label: { RoundIcon(symbol: Builtins.find(name)?.symbol ?? "wand.and.stars", tip: Builtins.find(name)?.title ?? name) }.buttonStyle(.plain)
            }
        }
    }
}

struct ActionMenu: View {
    @ObservedObject var item: ResultItem
    @ObservedObject var model = ResultsModel.shared

    var body: some View {
        Button(L("Optimise again")) { model.optimiseAgain(item) }
        Button(L("Aggressive optimisation")) { model.compress(item, aggressive: true) }
        if item.outcome?.backup != nil { Button(L("Restore the original")) { model.restore(item) } }
        Divider()
        Menu(L("Downscale")) { ForEach([0.75, 0.5, 0.33, 0.25], id: \.self) { f in Button("\(Int(f * 100))%") { model.downscale(item, factor: f) } } }
        if item.kind != .audio { Menu(L("Crop")) { CropMenuItems(item: item) } }
        if item.kind == .video || item.kind == .audio { Menu(L("Playback speed")) { ForEach([0.5, 1, 1.5, 2, 3, 4, 10], id: \.self) { f in Button(f == 1 ? L("Normal speed (1×)") : String(format: "%g×", f)) { model.changeSpeed(item, factor: f) } } } }
        if item.kind == .audio { Button(L("Extract cover art")) { model.extractCover(item) } }
        Menu(L("Convert to…")) { ForEach(FormatMenu.targets(for: item.kind), id: \.self) { o in Button(o.uppercased()) { model.convert(item, to: o) } } }
        Menu(L("Fit under…")) { ForEach([("500 KB", 500_000), ("1 MB", 1_000_000), ("10 MB", 10_000_000), ("25 MB", 25_000_000)], id: \.0) { l, b in Button(l) { model.fit(item, bytes: Int64(b)) } } }
        pipelinesMenu
        Divider()
        Button(L("Send with AirDrop")) { AirDrop.send([item.current]) }
        if let app = ShelfApps.current { Button(L("Add to %@", app)) { ShelfApps.shelve([item.current]); model.sentAway(item) } }
        if ShelfApps.dropshare != nil { Button(L("Upload with Dropshare")) { ShelfApps.upload([item.current]); model.sentAway(item) } }
        if item.outcome?.backup != nil { Button(L("Compare before and after")) { CompareWindow.show(item) } }
        Divider()
        Button(L("Show in Finder")) { model.showInFinder(item) }
        Button(L("Quick Look")) { QuickLook.show(item.current) }
        Button(L("Save as…")) { model.saveAs(item) }
        Button(L("Copy")) { model.copy(item) }
        let app = Prefs.string("editorApp" + Prefs.kindName(item.kind))
        if !app.isEmpty {
            Button(L("Edit with %@", app)) { NSWorkspace.shared.open([item.current], withApplicationAt: URL(fileURLWithPath: app), configuration: NSWorkspace.OpenConfiguration()) }
        }
        Divider()
        Button(L("Dismiss")) { model.dismiss(item) }
    }
}

/// The saved sizes, then the window with every option.
struct CropMenuItems: View {
    @ObservedObject var item: ResultItem
    @ObservedObject var model = ResultsModel.shared

    var body: some View {
        ForEach(CropPresets.load()) { p in Button(L(p.name) + "  " + p.spec) { model.crop(item, spec: p.spec, longEdge: !p.spec.contains(":") && !p.spec.contains("x")) } }
        Divider()
        Button(L("Crop and resize…")) { CropWindow.show(item) }
    }
}

extension ActionMenu {
    /// Built-in and saved pipelines that apply to this kind of file.
    @ViewBuilder var pipelinesMenu: some View {
        let saved = Library.load().pipelines.filter { $0.fileType == nil || $0.fileType == item.kind }
        Menu(L("Pipelines")) {
            ForEach(Builtins.pipelines(for: item.kind)) { b in Button { model.runPipeline(item, b.id) } label: { Label(b.title, systemImage: b.symbol) } }
            if !saved.isEmpty { Divider() }
            ForEach(saved) { p in Button(p.name) { model.runPipeline(item, p.name) } }
        }
    }
}

@MainActor
enum QuickLook {
    private static let source = QLSource()
    static func show(_ url: URL) {
        source.url = url
        guard let panel = QLPreviewPanel.shared() else { return }
        panel.dataSource = source
        panel.reloadData()
        panel.makeKeyAndOrderFront(nil)
    }

    final class QLSource: NSObject, QLPreviewPanelDataSource {
        var url: URL?
        func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int { url == nil ? 0 : 1 }
        func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem! { url as NSURL? }
    }
}

import SwiftUI
import AppKit

/// The system tooltips of `.help` do not appear on the result cards: they live in a panel that never takes focus,
/// in an app that is rarely the active one. This draws its own, in a small window of its own, so it can also reach
/// past the edge of the card.
@MainActor
enum TipWindow {
    private static var panel: FloatingPanel?
    private static var label: NSTextField?
    private static var hideTask: Task<Void, Never>?

    static func show(_ text: String) {
        guard !text.isEmpty else { return }
        let panel = self.panel ?? make()
        guard let label else { return }
        label.stringValue = text
        let size = NSSize(width: ceil(label.fittingSize.width) + 20, height: ceil(label.fittingSize.height) + 10)
        label.frame = NSRect(x: 10, y: 5, width: size.width - 20, height: size.height - 10)
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        let area = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        // Above the pointer, below it when there is no room, and never past the sides of the screen.
        var y = mouse.y + 22
        if y + size.height > area.maxY { y = mouse.y - size.height - 14 }
        let x = min(max(mouse.x - size.width / 2, area.minX + 4), area.maxX - size.width - 4)
        panel.setFrame(NSRect(x: x, y: y, width: size.width, height: size.height), display: true)
        panel.contentView?.frame = NSRect(origin: .zero, size: size)
        panel.orderFrontRegardless()
        hideOnClick()
        // A tip must not stay when the pointer leaves without a hover event, after a click for instance.
        hideTask?.cancel()
        hideTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            if !Task.isCancelled { hide() }
        }
    }

    static func hide() {
        hideTask?.cancel()
        panel?.orderOut(nil)
    }

    /// A click opens a menu or runs an action: the tip is in the way by then.
    private static var clickMonitor: Any?
    static func hideOnClick() {
        guard clickMonitor == nil else { return }
        clickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { e in
            MainActor.assumeIsolated { hide() }
            return e
        }
    }

    private static func make() -> FloatingPanel {
        let p = FloatingPanel(size: NSSize(width: 100, height: 24))
        p.level = .popUpMenu
        p.ignoresMouseEvents = true
        p.hasShadow = true
        let box = NSVisualEffectView(frame: p.contentRect(forFrameRect: p.frame))
        box.material = .hudWindow; box.blendingMode = .behindWindow; box.state = .active
        box.wantsLayer = true; box.layer?.cornerRadius = 7; box.layer?.masksToBounds = true
        let l = NSTextField(labelWithString: "")
        l.font = .systemFont(ofSize: 11.5, weight: .medium); l.textColor = .white
        l.lineBreakMode = .byTruncatingTail; l.maximumNumberOfLines = 1
        box.addSubview(l)
        p.contentView = box
        panel = p; label = l
        return p
    }
}

private struct TipModifier: ViewModifier {
    let text: String
    @State private var task: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .onHover { inside in
                task?.cancel()
                guard inside, !text.isEmpty, !Prefs.bool("hideFloatingResultTooltips") else { TipWindow.hide(); return }
                task = Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    if !Task.isCancelled { TipWindow.show(text) }
                }
            }
            .onDisappear { task?.cancel(); TipWindow.hide() }
    }
}

extension View {
    /// A tooltip that works on the result cards. Hidden by the "Hide button tooltips" setting.
    func tip(_ text: String) -> some View { modifier(TipModifier(text: text)) }
}

/// The pointing hand over what can be clicked. An app that is not in front is not allowed to set the cursor, and
/// the cards live in such an app: the connection is told that it may, through a symbol that is looked up at run
/// time, so a system without it simply keeps the arrow.
enum PointerCursor {
    static func allowInBackground() {
        typealias MainConnection = @convention(c) () -> Int32
        typealias SetProperty = @convention(c) (Int32, Int32, CFString, CFTypeRef) -> Int32
        guard let h = dlopen(nil, RTLD_NOW),
              let a = dlsym(h, "CGSMainConnectionID"), let b = dlsym(h, "CGSSetConnectionProperty") else { return }
        let connection = unsafeBitCast(a, to: MainConnection.self)()
        _ = unsafeBitCast(b, to: SetProperty.self)(connection, connection, "SetsCursorInBackground" as CFString, kCFBooleanTrue)
    }
}

private struct PointerModifier: ViewModifier {
    func body(content: Content) -> some View {
        // Continuous, so the hand is set again on every move: the system resets it when nothing in the window asks for it.
        content.onContinuousHover { phase in
            switch phase {
            case .active: NSCursor.pointingHand.set()
            case .ended: NSCursor.arrow.set()
            }
        }
    }
}

extension View {
    /// The pointing hand while the pointer is over this view.
    func pointer() -> some View { modifier(PointerModifier()) }
}

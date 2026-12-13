import AppKit
import os

MainActor.assumeIsolated {
    let argv = CommandLine.arguments
    if argv.contains("--selftest") { exit(SelfTest.run()) }
    if CLI.isCommand(argv) {
        let code = OSAllocatedUnfairLock<Int32?>(initialState: nil)
        Task.detached { let c = await CLI.run(argv); code.withLock { $0 = c } }
        while code.withLock({ $0 }) == nil { RunLoop.current.run(until: Date().addingTimeInterval(0.01)) }
        exit(code.withLock { $0 } ?? 1)
    }
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}

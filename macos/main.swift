import AppKit

final class Indicator: NSObject, NSMenuDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let state = ClipboardState(board: .general)
    private let preview = NSMenuItem()
    private var timer: Timer?

    func start() {
        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(preview)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Clip Watch", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu
        item.button?.imagePosition = .imageLeading
        item.button?.toolTip = "Clip Watch"
        tick()
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func menuWillOpen(_ menu: NSMenu) {
        tick()
        preview.title = state.preview
    }

    private func tick() {
        state.refresh()
        let seconds = state.readyAt.map { Int(ProcessInfo.processInfo.systemUptime - $0) }
        let title = seconds.map { " \(formatAge($0))" } ?? ""
        if item.button?.title != title || item.button?.image == nil {
            item.button?.title = title
            let symbol = seconds.map { $0 < 2 } == true ? "checkmark.circle" : "doc.on.clipboard"
            item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Clip Watch")
        }
        if preview.title != state.preview { preview.title = state.preview }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let indicator = Indicator()
indicator.start()
app.run()

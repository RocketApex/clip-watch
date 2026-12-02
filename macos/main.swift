import AppKit

final class Indicator: NSObject, NSMenuDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: 76)
    private let state = ClipboardState(board: .general)
    private let preview = NSMenuItem()
    private var timer: Timer?
    private var displayedAge: String?
    private let ageFont = NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .regular)

    func start() {
        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(preview)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Clip Watch", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu
        item.button?.imagePosition = .imageOnly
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
        let age = seconds.map(formatAge) ?? ""
        if age != displayedAge {
            displayedAge = age
            let symbol = seconds.map { $0 < 2 } == true ? "checkmark.circle" : "doc.on.clipboard"
            item.button?.image = menuBarImage(symbol: symbol, age: age)
            item.button?.setAccessibilityLabel(age.isEmpty ? "Clip Watch" : "Clip Watch, \(age)")
        }
        if preview.title != state.preview { preview.title = state.preview }
    }

    // Keep both drawing origins fixed when the symbol or digit count changes.
    private func menuBarImage(symbol: String, age: String) -> NSImage {
        let icon = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        let text = NSAttributedString(string: age, attributes: [.font: ageFont])
        let image = NSImage(size: NSSize(width: 64, height: 18), flipped: false) { bounds in
            if let icon {
                let scale = min(16 / icon.size.width, 16 / icon.size.height)
                let size = NSSize(width: icon.size.width * scale, height: icon.size.height * scale)
                icon.draw(in: NSRect(x: (16 - size.width) / 2, y: (bounds.height - size.height) / 2,
                                     width: size.width, height: size.height))
            }
            text.draw(at: NSPoint(x: 20, y: floor((bounds.height - text.size().height) / 2)))
            return true
        }
        image.isTemplate = true
        return image
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let indicator = Indicator()
indicator.start()
app.run()

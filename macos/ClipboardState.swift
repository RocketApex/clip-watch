import AppKit

final class ClipboardState {
    private let board: NSPasteboard
    private var revision: Int
    private(set) var readyAt: TimeInterval?
    private(set) var preview = "Waiting for a clipboard change"

    init(board: NSPasteboard) {
        self.board = board
        revision = board.changeCount
    }

    func refresh() {
        let current = board.changeCount
        guard current != revision else { return }
        readyAt = nil
        preview = "Reading clipboard…"
        let text = board.string(forType: .string)
        guard board.changeCount == current else { return }
        revision = current
        guard let text, !text.isEmpty else {
            preview = "No readable text"
            return
        }
        let prefix = text.prefix(80)
        preview = prefix.map { $0.isWhitespace ? " " : String($0) }.joined()
        if prefix.endIndex != text.endIndex { preview += "…" }
        readyAt = ProcessInfo.processInfo.systemUptime
    }
}

func formatAge(_ seconds: Int) -> String {
    switch seconds {
    case ..<60: return "\(seconds)s"
    case ..<3600: return "\(seconds / 60)m"
    case ..<86400: return "\(seconds / 3600)h"
    default: return "\(seconds / 86400)d"
    }
}

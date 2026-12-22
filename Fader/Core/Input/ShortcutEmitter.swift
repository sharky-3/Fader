import AppKit

enum Shortcut {
    case zoomIn
    case zoomOut
    case actualSize
    case nextTab
    case previousTab
    case undo
    case redo
    case lockScreen

    var keyCode: CGKeyCode {
        switch self {
        case .zoomIn: 0x45
        case .zoomOut: 0x4E
        case .actualSize: 0x52
        case .nextTab, .previousTab: 0x30
        case .undo, .redo: KeyboardLayout.keyCode(for: "z") ?? 0x06
        case .lockScreen: KeyboardLayout.keyCode(for: "q") ?? 0x0C
        }
    }

    var flags: CGEventFlags {
        switch self {
        case .zoomIn, .zoomOut, .actualSize: [.maskCommand, .maskNumericPad]
        case .nextTab: .maskControl
        case .previousTab: [.maskControl, .maskShift]
        case .undo: .maskCommand
        case .redo: [.maskCommand, .maskShift]
        case .lockScreen: [.maskCommand, .maskControl]
        }
    }

    var isSystemWide: Bool {
        self == .lockScreen
    }
}

enum ShortcutEmitter {
    static func post(_ shortcut: Shortcut, count: Int = 1) {
        guard count > 0 else { return }
        let source = CGEventSource(stateID: .privateState)
        let keyCode = shortcut.keyCode
        let target = shortcut.isSystemWide ? nil : NSWorkspace.shared.frontmostApplication?.processIdentifier
        for _ in 0..<count {
            for isDown in [true, false] {
                guard let event = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: isDown) else { continue }
                event.flags = shortcut.flags
                if let target {
                    event.postToPid(target)
                } else {
                    event.post(tap: .cghidEventTap)
                }
            }
        }
    }
}

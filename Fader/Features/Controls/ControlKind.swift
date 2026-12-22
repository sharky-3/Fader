import Foundation

enum ControlKind: Equatable {
    case zoom
    case scroll
    case tabs
    case history

    var stepsPerTravel: Double {
        switch self {
        case .zoom: 10
        case .scroll: 16
        case .tabs: 9
        case .history: 14
        }
    }

    func title(for offset: Double) -> String {
        switch self {
        case .zoom: "Zoom"
        case .scroll: "Scroll"
        case .tabs: "Tabs"
        case .history: offset < 0 ? "Undo" : "Redo"
        }
    }

    func symbol(for offset: Double) -> String {
        switch self {
        case .zoom: offset < 0 ? "minus.magnifyingglass" : "plus.magnifyingglass"
        case .scroll: "scroll.fill"
        case .tabs: "square.on.square"
        case .history: offset < 0 ? "arrow.uturn.backward" : "arrow.uturn.forward"
        }
    }

    func shortcut(isForward: Bool) -> Shortcut? {
        switch self {
        case .zoom: isForward ? .zoomIn : .zoomOut
        case .tabs: isForward ? .nextTab : .previousTab
        case .history: isForward ? .redo : .undo
        case .scroll: nil
        }
    }
}

enum ZoomStyle: String, CaseIterable, Identifiable {
    case smooth
    case steps

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    static var current: ZoomStyle {
        ZoomStyle(rawValue: UserDefaults.standard.string(forKey: PreferenceKey.zoomStyle) ?? "") ?? .smooth
    }
}

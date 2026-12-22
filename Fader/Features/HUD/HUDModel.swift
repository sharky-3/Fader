import Combine

enum HUDPlacement: Equatable {
    case left
    case right
    case top
    case bottom

    init(_ zone: EdgeZone) {
        switch zone {
        case .left: self = .left
        case .right: self = .right
        case .top: self = .top
        case .bottom, .corner: self = .bottom
        }
    }

    var isHorizontal: Bool { self == .top || self == .bottom }
}

enum LevelKind: Equatable {
    case brightness
    case volume
}

struct LevelState: Equatable {
    var kind: LevelKind
    var value: Double
    var isMuted = false
    var isAvailable = true
    var placement: HUDPlacement
}

struct ScrubState: Equatable {
    var title: String?
    var startElapsed: Double
    var duration: Double?
    var offset: Double
    var needsPermission = false

    var isTimeline: Bool { (duration ?? 0) > 0 }
    var target: Double { startElapsed + offset }
}

enum MediaGlyph: Hashable {
    case play
    case pause
    case next
    case previous
}

struct ControlState: Equatable {
    var kind: ControlKind
    var offset: Double
    var label: String
    var needsPermission = false
    var placement: HUDPlacement

    var title: String { kind.title(for: offset) }
    var symbol: String { kind.symbol(for: offset) }
}

struct NoticeState: Equatable {
    var symbol: String
    var title: String
}

enum HUDContent: Equatable {
    case level(LevelState)
    case scrub(ScrubState)
    case media(MediaGlyph)
    case control(ControlState)
    case notice(NoticeState)

    var placement: HUDPlacement {
        switch self {
        case .level(let state): state.placement
        case .control(let state): state.placement
        case .scrub, .media, .notice: .bottom
        }
    }
}

final class HUDModel: ObservableObject {
    @Published var content: HUDContent?
    @Published var isVisible = false
}

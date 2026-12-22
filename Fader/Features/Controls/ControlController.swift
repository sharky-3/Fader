import AppKit

@MainActor
final class ControlController {
    private struct Session {
        let kind: ControlKind
        let placement: HUDPlacement
        let deviceID: UInt64
        let isAllowed: Bool
        let isPinch: Bool
        var offset = 0.0
        var sentSteps = 0
        var scale = 1.0
        var pendingPoints = 0.0
    }

    private let hud: HUDPresenter
    private let haptics: HapticEngine
    private var session: Session?

    init(hud: HUDPresenter, haptics: HapticEngine) {
        self.hud = hud
        self.haptics = haptics
    }

    func begin(_ kind: ControlKind, placement: HUDPlacement, deviceID: UInt64) -> GestureActivity {
        end()
        let isAllowed = AXIsProcessTrusted()
        let session = Session(kind: kind, placement: placement, deviceID: deviceID, isAllowed: isAllowed, isPinch: kind == .zoom && ZoomStyle.current == .smooth)
        if session.isPinch, isAllowed {
            PinchEmitter.post(magnification: 0, phase: .began)
        }
        self.session = session
        return present(session)
    }

    func move(delta: Double, gain: Double) -> GestureActivity? {
        guard var session, session.isAllowed else { return nil }
        let previous = session.offset
        session.offset += delta * gain * session.kind.stepsPerTravel
        if session.isPinch {
            pinch(&session, by: delta * gain * ControlTuning.pinchGain)
        } else if session.kind == .scroll {
            scroll(&session, by: delta * gain * ControlTuning.scrollPointsPerTravel)
        } else {
            step(&session)
        }
        if previous.rounded(.towardZero) != session.offset.rounded(.towardZero) {
            haptics.tick(deviceID: session.deviceID)
        }
        self.session = session
        return present(session)
    }

    func end() {
        guard let session else { return }
        if session.isPinch, session.isAllowed {
            PinchEmitter.post(magnification: 0, phase: .ended)
        }
        self.session = nil
    }

    private func pinch(_ session: inout Session, by amount: Double) {
        let magnification = amount.clamped(to: -0.5...0.5)
        PinchEmitter.post(magnification: magnification, phase: .changed)
        session.scale *= 1 + magnification
    }

    private func scroll(_ session: inout Session, by amount: Double) {
        let isHorizontal = session.placement.isHorizontal
        let direction: Double = isHorizontal == ScrollEmitter.isNatural ? 1 : -1
        let total = session.pendingPoints + amount * direction
        let points = total.rounded(.towardZero)
        session.pendingPoints = total - points
        ScrollEmitter.post(points: Int32(points), isHorizontal: isHorizontal)
    }

    private func step(_ session: inout Session) {
        let target = Int(session.offset.rounded(.towardZero))
        let difference = target - session.sentSteps
        guard difference != 0, let shortcut = session.kind.shortcut(isForward: difference > 0) else { return }
        ShortcutEmitter.post(shortcut, count: abs(difference))
        session.sentSteps = target
    }

    private func label(for session: Session) -> String {
        guard session.isAllowed else { return "—" }
        if session.isPinch {
            return String(format: "%.1f×", session.scale)
        }
        if session.kind == .scroll {
            return ""
        }
        guard session.sentSteps != 0 else { return "0" }
        return "\(session.sentSteps < 0 ? "−" : "+")\(abs(session.sentSteps))"
    }

    private func present(_ session: Session) -> GestureActivity {
        let state = ControlState(kind: session.kind, offset: session.offset, label: label(for: session), needsPermission: !session.isAllowed, placement: session.placement)
        hud.show(.control(state))
        let title = session.isAllowed ? "\(state.title) \(state.label)".trimmingCharacters(in: .whitespaces) : "\(state.title) needs Accessibility"
        return GestureActivity(symbol: state.symbol, title: title)
    }
}

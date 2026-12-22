import CoreGraphics

enum PinchPhase: Int64 {
    case began = 1
    case changed = 2
    case ended = 4
}

enum PinchEmitter {
    private static let gestureType: Int64 = 29
    private static let zoomSubtype: Int64 = 8

    private static let typeField = CGEventField(rawValue: 55)
    private static let subtypeField = CGEventField(rawValue: 110)
    private static let magnificationField = CGEventField(rawValue: 113)
    private static let phaseField = CGEventField(rawValue: 132)

    static func post(magnification: Double, phase: PinchPhase) {
        guard let event = CGEvent(source: nil), let typeField, let subtypeField, let magnificationField, let phaseField else { return }
        event.setIntegerValueField(typeField, value: gestureType)
        event.setIntegerValueField(subtypeField, value: zoomSubtype)
        event.setIntegerValueField(phaseField, value: phase.rawValue)
        event.setDoubleValueField(magnificationField, value: magnification)
        event.flags = []
        event.post(tap: .cghidEventTap)
    }
}

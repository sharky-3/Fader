import CoreGraphics
import Foundation

enum ScrollEmitter {
    static var isNatural: Bool {
        UserDefaults.standard.object(forKey: "com.apple.swipescrolldirection") as? Bool ?? true
    }

    static func post(points: Int32, isHorizontal: Bool) {
        guard points != 0 else { return }
        let event = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 2, wheel1: isHorizontal ? 0 : points, wheel2: isHorizontal ? points : 0, wheel3: 0)
        event?.flags = []
        event?.post(tap: .cghidEventTap)
    }
}

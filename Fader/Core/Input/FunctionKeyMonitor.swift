import CoreGraphics
import Foundation

final class FunctionKeyMonitor {
    private static let functionKeyCode: CGKeyCode = 63

    private static var isTracked = false
    private static var tap: CFMachPort?
    private static var source: CFRunLoopSource?

    static var isHeld: Bool {
        if tap != nil {
            return isTracked
        }
        return CGEventSource.flagsState(.hidSystemState).contains(.maskSecondaryFn) && CGEventSource.keyState(.hidSystemState, key: functionKeyCode)
    }

    static func install() {
        guard tap == nil else { return }
        let mask = CGEventMask(1) << CGEventMask(CGEventType.flagsChanged.rawValue)
        let callback: CGEventTapCallBack = { _, type, event, _ in
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                FunctionKeyMonitor.reenable()
            } else if event.getIntegerValueField(.keyboardEventKeycode) == Int64(FunctionKeyMonitor.functionKeyCode) {
                FunctionKeyMonitor.isTracked = event.flags.contains(.maskSecondaryFn)
            }
            return Unmanaged.passUnretained(event)
        }
        guard let port = CGEvent.tapCreate(tap: .cghidEventTap, place: .headInsertEventTap, options: .defaultTap, eventsOfInterest: mask, callback: callback, userInfo: nil) else { return }
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        tap = port
        source = runLoopSource
    }

    private static func reenable() {
        guard let tap else { return }
        isTracked = false
        CGEvent.tapEnable(tap: tap, enable: true)
    }
}

import Foundation
import IOKit.pwr_mgt

final class KeepAwakeController {
    private var assertion: IOPMAssertionID?

    var isActive: Bool { assertion != nil }

    @discardableResult
    func toggle() -> Bool {
        if let assertion {
            IOPMAssertionRelease(assertion)
            self.assertion = nil
            return true
        }
        var identifier = IOPMAssertionID(0)
        let result = IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString, IOPMAssertionLevel(kIOPMAssertionLevelOn), "Fader Keep Awake" as CFString, &identifier)
        guard result == kIOReturnSuccess else { return false }
        assertion = identifier
        return true
    }
}

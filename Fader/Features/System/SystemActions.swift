import AppKit

enum SystemActions {
    private static let missionControl = URL(fileURLWithPath: "/System/Applications/Mission Control.app")
    private static let screenshot = URL(fileURLWithPath: "/System/Applications/Utilities/Screenshot.app")

    static func showMissionControl() {
        open(missionControl)
    }

    static func showDesktop() {
        open(missionControl, arguments: ["1"])
    }

    static func takeScreenshot() {
        open(screenshot)
    }

    static func lockScreen() {
        ShortcutEmitter.post(.lockScreen)
    }

    private static func open(_ url: URL, arguments: [String] = []) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.arguments = arguments
        configuration.createsNewApplicationInstance = !arguments.isEmpty
        NSWorkspace.shared.openApplication(at: url, configuration: configuration, completionHandler: nil)
    }
}

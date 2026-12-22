import SwiftUI

struct HUDMediaPill: View {
    let glyph: MediaGlyph

    var body: some View {
        HUDNoticePill(symbol: symbol, title: title)
            .id(glyph)
    }

    private var symbol: String {
        switch glyph {
        case .play: "play.fill"
        case .pause: "pause.fill"
        case .next: "forward.fill"
        case .previous: "backward.fill"
        }
    }

    private var title: String {
        switch glyph {
        case .play: "Playing"
        case .pause: "Paused"
        case .next: "Next Track"
        case .previous: "Previous Track"
        }
    }
}

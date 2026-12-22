import SwiftUI

struct HUDNoticePill: View {
    let symbol: String
    let title: String

    private var size: CGSize { HUDLayout.mediaSize }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 24)
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
        }
        .frame(width: size.width, height: size.height)
        .background(GlassSurface(cornerRadius: size.height / 2))
    }
}

import SwiftUI

struct HUDControlPill: View {
    let state: ControlState

    var body: some View {
        if state.placement.isHorizontal {
            horizontal
        } else {
            vertical
        }
    }

    private var vertical: some View {
        VStack(spacing: 14) {
            label
                .frame(height: 16)
            TickScale(offset: state.offset, isHorizontal: false)
                .frame(width: 34)
                .opacity(state.needsPermission ? 0.35 : 1)
            icon
                .frame(width: 30, height: 24)
        }
        .padding(.vertical, 22)
        .frame(width: HUDLayout.levelSize.width, height: HUDLayout.levelSize.height)
        .background(GlassSurface(cornerRadius: HUDLayout.levelSize.width / 2))
    }

    private var horizontal: some View {
        HStack(spacing: 14) {
            icon
                .frame(width: 26)
            Text(state.title)
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 44, alignment: .leading)
            if state.needsPermission {
                Text("Allow Accessibility in Settings")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            } else {
                TickScale(offset: state.offset, isHorizontal: true)
                    .frame(height: 30)
                label
                    .frame(width: 38, alignment: .trailing)
            }
        }
        .padding(.horizontal, 22)
        .frame(width: HUDLayout.controlSize.width, height: HUDLayout.controlSize.height)
        .background(GlassSurface(cornerRadius: HUDLayout.controlSize.height / 2))
    }

    private var icon: some View {
        Image(systemName: state.needsPermission ? "hand.raised.fill" : state.symbol)
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(.primary)
    }

    private var label: some View {
        Text(state.label)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.secondary)
            .contentTransition(.numericText())
    }
}

private struct TickScale: View {
    let offset: Double
    let isHorizontal: Bool

    private let spacing = 9.0
    private let thickness = 3.0

    var body: some View {
        Canvas { context, size in
            let length = Double(isHorizontal ? size.width : size.height)
            let breadth = Double(isHorizontal ? size.height : size.width)
            let shift = offset - offset.rounded(.down)
            let reach = Int(length / 2 / spacing) + 1
            for index in -reach...reach {
                let position = Double(index) + shift
                let distance = position * spacing
                let fade = 1 - abs(distance) / (length / 2)
                guard fade > 0 else { continue }
                let swell = exp(-pow(position / 1.9, 2))
                let extent = breadth * (0.28 + 0.72 * swell)
                let inset = (breadth - extent) / 2
                let rect: CGRect
                if isHorizontal {
                    rect = CGRect(x: length / 2 + distance - thickness / 2, y: inset, width: thickness, height: extent)
                } else {
                    rect = CGRect(x: inset, y: length / 2 - distance - thickness / 2, width: extent, height: thickness)
                }
                let opacity = min(1, fade * 2) * (0.25 + 0.75 * swell)
                context.fill(Path(roundedRect: rect, cornerRadius: thickness / 2), with: .color(.primary.opacity(opacity)))
            }
        }
    }
}

import SwiftUI

enum DesignSystem {
    static let cornerRadiusXL: CGFloat = 28
    static let cornerRadiusL: CGFloat = 20
    static let cornerRadiusM: CGFloat = 14

    static let glassBackground: AnyShapeStyle = AnyShapeStyle(.ultraThinMaterial)

    static var accentGradient: LinearGradient {
        LinearGradient(colors: [Color.red.opacity(0.9), Color.purple.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var subtleShadow: some View {
        Color.black.opacity(0.35)
            .shadow(color: .black.opacity(0.25), radius: 18, x: 0, y: 12)
            .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 2)
    }

    static func glassCard() -> some View {
        RoundedRectangle(cornerRadius: cornerRadiusXL, style: .continuous)
            .fill(glassBackground)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadiusXL, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [Color.white.opacity(0.35), Color.white.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadiusXL, style: .continuous)
                    .fill(LinearGradient(colors: [Color.white.opacity(0.06), Color.white.opacity(0.02)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .blur(radius: 20)
            )
    }
}
import SwiftUI

struct GlassCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            DesignSystem.glassCard()
            content
                .padding(16)
        }
        .overlay(
            RoundedRectangle(cornerRadius: DesignSystem.cornerRadiusXL)
                .strokeBorder(DesignSystem.accentGradient.opacity(0.35), lineWidth: 1)
        )
    }
}
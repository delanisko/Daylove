import SwiftUI

struct AuthFlowView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 24) {
            Text("Daylove").font(.largeTitle).bold().foregroundStyle(DesignSystem.accentGradient)
            Text("Create account to start").foregroundStyle(.secondary)
            Button(action: signIn) {
                Text(isLoading ? "Signing in..." : "Continue")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(DesignSystem.accentGradient)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(isLoading)
            .padding(.horizontal, 24)
        }
    }

    private func signIn() {
        isLoading = true
        Task {
            try? await env.authService.signInAnonymously()
            isLoading = false
        }
    }
}
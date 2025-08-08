import SwiftUI
import AuthenticationServices

struct SettingsView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var notificationsEnabled = false

    var body: some View {
        Form {
            Section(header: Text("Notifications")) {
                Toggle("Enable push", isOn: $notificationsEnabled)
                    .onChange(of: notificationsEnabled) { _, newValue in
                        if newValue { Task { _ = await env.pushService.requestAuthorization() } }
                    }
            }
            Section(header: Text("Account")) {
                SignInWithAppleButton(.continue) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { _ in
                    Task { try? await env.authService.upgradeToAppleID() }
                }
                .signInWithAppleButtonStyle(.whiteOutline)
                .frame(height: 44)
            }
        }
        .navigationTitle("Settings")
    }
}
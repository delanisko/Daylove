import SwiftUI
import Combine
import FirebaseCore

@main
struct DayloveApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    @StateObject private var environment = AppEnvironment.live()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(environment)
                .environment(\._appEnvironment, environment)
        }
    }
}

private struct AppEnvironmentKey: EnvironmentKey {
    static var defaultValue: AppEnvironment = AppEnvironment.mock()
}

extension EnvironmentValues {
    var _appEnvironment: AppEnvironment {
        get { self[AppEnvironmentKey.self] }
        set { self[AppEnvironmentKey.self] = newValue }
    }
}

struct RootView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var authState: AuthState = .signedOut

    var body: some View {
        Group {
            switch authState {
            case .signedOut:
                AuthFlowView()
            case .needsPairing:
                PairingView()
            case .paired:
                HomeView()
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            env.appLifecycleService.onAppLaunched()
            authState = env.authService.authState
        }
        .onReceive(env.authService.authStatePublisher) { newState in
            authState = newState
        }
    }
}
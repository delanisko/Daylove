import Foundation
import Combine
import SwiftUI
import UserNotifications
import CoreHaptics

final class FirebaseServiceLive: FirebaseService {}

final class AuthServiceLive: AuthService, ObservableObject {
    @Published private(set) var state: AuthState = .signedOut
    var authState: AuthState { state }
    let authStatePublisher = CurrentValueSubject<AuthState, Never>(.signedOut)
    private(set) var userId: String? = nil

    init(firebase: FirebaseService) {}

    func signInAnonymously() async throws {
        try await Task.sleep(nanoseconds: 100_000_000)
        self.userId = UUID().uuidString
        self.state = .needsPairing
        self.authStatePublisher.send(self.state)
    }

    func upgradeToAppleID() async throws {
        self.state = .paired
        self.authStatePublisher.send(self.state)
    }
}

final class PairingServiceLive: PairingService {
    private(set) var pairId: String? = nil
    init(firebase: FirebaseService) {}

    func generatePairCode() async throws -> String { String(UUID().uuidString.prefix(6)).uppercased() }
    func joinPair(with code: String) async throws { self.pairId = "PAIR_" + code }
    func confirmPairing() async throws {}
}

final class MoodServiceLive: MoodService {
    let myMood = CurrentValueSubject<MoodType?, Never>(nil)
    let partnerMood = CurrentValueSubject<MoodType?, Never>(nil)
    init(firebase: FirebaseService) {}
    func setMood(_ mood: MoodType) async throws { myMood.send(mood) }
}

final class KissServiceLive: KissService {
    private let push: PushNotificationService
    private let haptics: HapticsService
    init(firebase: FirebaseService, push: PushNotificationService, haptics: HapticsService) {
        self.push = push
        self.haptics = haptics
    }
    func sendKiss() async throws {
        haptics.kissImpact()
        // Firestore write + Cloud Function would go here in production
    }
}

final class PlansServiceLive: PlansService {
    private let subject = CurrentValueSubject<[Plan], Never>([])
    init(firebase: FirebaseService) {}
    func create(plan: Plan) async throws { var plans = subject.value; plans.append(plan); subject.send(plans) }
    func observePlans() -> AnyPublisher<[Plan], Never> { subject.eraseToAnyPublisher() }
}

final class ProfileServiceLive: ProfileService {
    let profilePublisher = CurrentValueSubject<UserProfile?, Never>(nil)
    init(firebase: FirebaseService) {}
    func update(profile: UserProfile) async throws { profilePublisher.send(profile) }
}

final class PushNotificationServiceLive: PushNotificationService {
    init(firebase: FirebaseService) {
        NotificationCenter.default.addObserver(forName: .didRefreshFCMToken, object: nil, queue: .main) { [weak self] note in
            self?.updateDeviceToken(note.object as? String)
        }
    }
    func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }
    func updateDeviceToken(_ token: String?) {}
}

final class HapticsServiceLive: HapticsService {
    private let generator = UINotificationFeedbackGenerator()
    private var engine: CHHapticEngine?

    init() {
        prepareEngine()
        NotificationCenter.default.addObserver(forName: .didOpenKissPush, object: nil, queue: .main) { [weak self] _ in
            self?.playKissPattern()
        }
    }

    func kissImpact() { generator.notificationOccurred(.success) }
    func gentleSuccess() { generator.notificationOccurred(.success) }

    private func prepareEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
        } catch {
            engine = nil
        }
    }

    private func playKissPattern() {
        guard let engine else { kissImpact(); return }
        let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.7)
        let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4)
        let event1 = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: 0)
        let event2 = CHHapticEvent(eventType: .hapticContinuous, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
        ], relativeTime: 0.05, duration: 0.15)
        do {
            let pattern = try CHHapticPattern(events: [event1, event2], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try engine.start()
            try player.start(atTime: 0)
        } catch {
            kissImpact()
        }
    }
}

final class DateServiceLive: DateService {
    private let formatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f
    }()
    func timeAgo(from date: Date) -> String { formatter.localizedString(for: date, relativeTo: Date()) }
}

final class AppLifecycleServiceLive: AppLifecycleService {
    private let authService: AuthService
    private let pushService: PushNotificationService
    init(authService: AuthService, pushService: PushNotificationService) {
        self.authService = authService
        self.pushService = pushService
    }
    func onAppLaunched() {
        Task { _ = await pushService.requestAuthorization() }
        Task { try? await authService.signInAnonymously() }
    }
}

// MARK: - Mocks

final class AuthServiceMock: AuthService {
    var authState: AuthState = .signedOut
    let authStatePublisher = CurrentValueSubject<AuthState, Never>(.signedOut)
    var userId: String? = nil
    func signInAnonymously() async throws { authState = .needsPairing; userId = "UID"; authStatePublisher.send(authState) }
    func upgradeToAppleID() async throws { authState = .paired; authStatePublisher.send(authState) }
}

final class PairingServiceMock: PairingService {
    var pairId: String? = nil
    func generatePairCode() async throws -> String { "ABC123" }
    func joinPair(with code: String) async throws { pairId = "PAIR_\(code)" }
    func confirmPairing() async throws {}
}

final class MoodServiceMock: MoodService {
    let myMood = CurrentValueSubject<MoodType?, Never>(.happy)
    let partnerMood = CurrentValueSubject<MoodType?, Never>(.love)
    func setMood(_ mood: MoodType) async throws { myMood.send(mood) }
}

final class KissServiceMock: KissService { func sendKiss() async throws {} }

final class PlansServiceMock: PlansService {
    private let subject = CurrentValueSubject<[Plan], Never>([])
    func create(plan: Plan) async throws { subject.send(subject.value + [plan]) }
    func observePlans() -> AnyPublisher<[Plan], Never> { subject.eraseToAnyPublisher() }
}

final class ProfileServiceMock: ProfileService {
    let profilePublisher = CurrentValueSubject<UserProfile?, Never>(nil)
    func update(profile: UserProfile) async throws { profilePublisher.send(profile) }
}

final class PushNotificationServiceMock: PushNotificationService {
    func requestAuthorization() async -> Bool { true }
    func updateDeviceToken(_ token: String?) {}
}

final class HapticsServiceMock: HapticsService {
    func kissImpact() {}
    func gentleSuccess() {}
}

final class AppLifecycleServiceMock: AppLifecycleService {
    func onAppLaunched() {}
}
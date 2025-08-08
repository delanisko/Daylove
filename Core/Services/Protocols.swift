import Foundation
import Combine

enum AuthState {
    case signedOut
    case needsPairing
    case paired
}

protocol AuthService: AnyObject {
    var authState: AuthState { get }
    var authStatePublisher: CurrentValueSubject<AuthState, Never> { get }
    var userId: String? { get }
    func signInAnonymously() async throws
    func upgradeToAppleID() async throws
}

protocol PairingService: AnyObject {
    func generatePairCode() async throws -> String
    func joinPair(with code: String) async throws
    func confirmPairing() async throws
    var pairId: String? { get }
}

enum MoodType: String, Codable, CaseIterable { case love, happy, neutral, angry }

protocol MoodService: AnyObject {
    var myMood: CurrentValueSubject<MoodType?, Never> { get }
    var partnerMood: CurrentValueSubject<MoodType?, Never> { get }
    func setMood(_ mood: MoodType) async throws
}

protocol KissService: AnyObject {
    func sendKiss() async throws
}

struct Plan: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var detail: String
    var startAt: Date
    var location: String?
    var tags: [String]
}

protocol PlansService: AnyObject {
    func create(plan: Plan) async throws
    func observePlans() -> AnyPublisher<[Plan], Never>
}

struct UserProfile: Codable, Equatable {
    var uid: String
    var nickname: String
    var accentColorHex: String
    var favoriteFoods: [String]
    var avatarURL: URL?
    var anniversaryDate: Date?
    var dateMet: Date?
    var birthday: Date?
}

protocol ProfileService: AnyObject {
    var profilePublisher: CurrentValueSubject<UserProfile?, Never> { get }
    func update(profile: UserProfile) async throws
}

protocol PushNotificationService: AnyObject {
    func requestAuthorization() async -> Bool
    func updateDeviceToken(_ token: String?)
}

protocol HapticsService: AnyObject {
    func kissImpact()
    func gentleSuccess()
}

protocol DateService: AnyObject {
    func timeAgo(from date: Date) -> String
}

protocol AppLifecycleService: AnyObject {
    func onAppLaunched()
}

protocol FirebaseService: AnyObject {}
import Foundation
import Combine

final class AppEnvironment: ObservableObject {
    let authService: AuthService
    let pairingService: PairingService
    let moodService: MoodService
    let kissService: KissService
    let plansService: PlansService
    let profileService: ProfileService
    let pushService: PushNotificationService
    let hapticsService: HapticsService
    let dateService: DateService
    let appLifecycleService: AppLifecycleService

    init(
        authService: AuthService,
        pairingService: PairingService,
        moodService: MoodService,
        kissService: KissService,
        plansService: PlansService,
        profileService: ProfileService,
        pushService: PushNotificationService,
        hapticsService: HapticsService,
        dateService: DateService,
        appLifecycleService: AppLifecycleService
    ) {
        self.authService = authService
        self.pairingService = pairingService
        self.moodService = moodService
        self.kissService = kissService
        self.plansService = plansService
        self.profileService = profileService
        self.pushService = pushService
        self.hapticsService = hapticsService
        self.dateService = dateService
        self.appLifecycleService = appLifecycleService
    }
}

extension AppEnvironment {
    static func live() -> AppEnvironment {
        let firebase = FirebaseServiceLive()
        let push = PushNotificationServiceLive(firebase: firebase)
        let haptics = HapticsServiceLive()
        let auth = AuthServiceLive(firebase: firebase)
        let pairing = PairingServiceLive(firebase: firebase)
        let mood = MoodServiceLive(firebase: firebase)
        let kiss = KissServiceLive(firebase: firebase, push: push, haptics: haptics)
        let plans = PlansServiceLive(firebase: firebase)
        let profile = ProfileServiceLive(firebase: firebase)
        let date = DateServiceLive()
        let lifecycle = AppLifecycleServiceLive(authService: auth, pushService: push)
        return AppEnvironment(
            authService: auth,
            pairingService: pairing,
            moodService: mood,
            kissService: kiss,
            plansService: plans,
            profileService: profile,
            pushService: push,
            hapticsService: haptics,
            dateService: date,
            appLifecycleService: lifecycle
        )
    }

    static func mock() -> AppEnvironment {
        let auth = AuthServiceMock()
        return AppEnvironment(
            authService: auth,
            pairingService: PairingServiceMock(),
            moodService: MoodServiceMock(),
            kissService: KissServiceMock(),
            plansService: PlansServiceMock(),
            profileService: ProfileServiceMock(),
            pushService: PushNotificationServiceMock(),
            hapticsService: HapticsServiceMock(),
            dateService: DateServiceLive(),
            appLifecycleService: AppLifecycleServiceMock()
        )
    }
}
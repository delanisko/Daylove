# Daylove (iOS, SwiftUI)

Modern couple app in glass/bento style with realtime sync.

## Tech
- iOS 17+, Swift 5.9, SwiftUI, Combine, MVVM
- Firebase: Auth (Anonymous + Sign in with Apple upgrade), Firestore, Functions, Messaging (FCM)
- Local cache: Firestore Persistence + AppStorage
- Push & Haptics: APNs/FCM, UINotificationFeedbackGenerator, CoreHaptics
- Localization: EN, CS
- Tests: Unit (ViewModels) + Snapshot (key screens)

## Features
- Pairing via 6-char code, opt-in confirmation by both partners
- Home Bento (glass UI) with cards: Kiss, Mood, Planner, Milestones, Favorites, Profile, Settings
- Mood updates with realtime presence and time-ago
- Shared Planner: plans with title, description, date/time, location, tags with reminders
- Milestones: anniversary, birthdays, date we met with counters
- Profile: avatar, nickname, accent color, three favorite foods
- Notifications: Kiss, mood (silent), upcoming events

## Project structure
```
Daylove/
  App/
  Core/
  Modules/
  Resources/
  Tests/
functions/ (Firebase Cloud Functions - TypeScript)
project.yml (XcodeGen)
```

### App
- `DayloveApp.swift`: SwiftUI app entry, DI setup
- `AppDelegate.swift`: Firebase config, APNs/FCM setup
- Theme & Components: `DesignSystem.swift`, `GlassCard.swift`, `BentoGrid.swift`

### Core
- Models: `UserProfile`, `Pair`, `Mood`, `Plan`
- Services: `AuthService`, `PairingService`, `MoodService`, `KissService`, `PlansService`, `ProfileService`, `PushNotificationService`, `HapticsService`, `DateService`, `FirebaseService`
- Utilities: `TimeAgoFormatter`, `Localization`

### Modules
- Auth, Pairing, Home, Mood, Planner, Profile, Settings (SwiftUI Views + ViewModels)

### Resources
- Localization: `en.lproj`, `cs.lproj`
- Add `GoogleService-Info.plist` (not in repo)

## Requirements
- Xcode 15+
- CocoaPods is NOT required. Use Swift Package Manager to add Firebase.
- Firebase project set up with iOS app bundle id.

## Setup
1) Install XcodeGen
```
brew install xcodegen
```

2) Generate Xcode project
```
cd <repo>
xcodegen generate
```

3) Open project
```
open Daylove.xcodeproj
```

4) Add SwiftPM dependencies in Xcode (File > Add Packages...)
- `https://github.com/firebase/firebase-ios-sdk`
  - FirebaseAuth
  - FirebaseFirestore
  - FirebaseFunctions
  - FirebaseMessaging
  - FirebaseAnalytics (optional)
- `https://github.com/pointfreeco/swift-snapshot-testing` (test target only)

5) Add `GoogleService-Info.plist` to `Daylove` target root.

6) Capabilities
- Background Modes: Remote notifications
- Push Notifications
- Sign in with Apple

7) Firebase
- Enable: Authentication (Anonymous + Apple), Firestore, Cloud Messaging
- Deploy Cloud Functions (see `functions/`)
- Set Firestore Rules (see `firestore.rules`)

8) Schemes
- `Daylove` (Debug/Release)
- `DayloveTests`

## Running
- Select `Daylove` scheme and a simulator or device, Build & Run.

## Testing
- Unit tests: `⌘U`
- Snapshot tests: ensure `Record` flag disabled before CI. To record new snapshots, set `isRecording = true` in tests.

## Environment & DI
- `AppEnvironment` holds service instances. Default uses Firebase; Previews/tests use mocks.

## Data model (Firestore)
- `users/{uid}`: profile, pairId, tokens[]
- `pairs/{pairId}`: members[2], status (pending|active), createdAt
- `pairCodes/{code}`: inviterUid, createdAt, expiresAt
- `moods/{pairId}/entries/{uid}`: mood, updatedAt
- `plans/{pairId}/items/{planId}`: title, description, startAt, location, tags[], reminders[]

## Security Rules
See `firestore.rules` for pair-based access control.

## Cloud Functions
- `notifyKiss` – sends push to partner upon kiss
- `notifyMoodUpdate` – silent push to refresh UI
- `scheduleReminders` – schedules upcoming plan reminders

## Haptics
- `HapticsService` uses UINotificationFeedbackGenerator for lightweight events and CoreHaptics for custom kiss pattern.

## Accessibility & Localization
- Dynamic Type compliant; VoiceOver labels; Localizable strings in EN and CS.

## Design
- Glassmorphism cards, frosted blur, red↔purple gradient accent.

## License
Proprietary. All rights reserved.

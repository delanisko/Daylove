import XCTest
@testable import Daylove

final class DayloveTests: XCTestCase {
    func testRelativeTime() {
        let service = DateServiceLive()
        let now = Date()
        let oneHourAgo = now.addingTimeInterval(-3600)
        let text = service.timeAgo(from: oneHourAgo)
        XCTAssertFalse(text.isEmpty)
    }

    func testAuthFlow() async throws {
        let auth = AuthServiceMock()
        XCTAssertEqual(auth.authState, .signedOut)
        try await auth.signInAnonymously()
        XCTAssertEqual(auth.authState, .needsPairing)
        try await auth.upgradeToAppleID()
        XCTAssertEqual(auth.authState, .paired)
    }
}
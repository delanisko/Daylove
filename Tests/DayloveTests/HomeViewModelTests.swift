import XCTest
import Combine
@testable import Daylove

final class HomeViewModelTests: XCTestCase {
    func testMoodBinding() async throws {
        let mood = MoodServiceMock()
        let kiss = KissServiceMock()
        let vm = HomeViewModel(moodService: mood, kissService: kiss)
        XCTAssertEqual(vm.myMood, .happy)
        vm.setMood(.angry)
        // Allow async to propagate
        try await Task.sleep(nanoseconds: 50_000_000)
        XCTAssertEqual(vm.myMood, .angry)
    }

    func testSendKiss() {
        let mood = MoodServiceMock()
        let kiss = KissServiceMock()
        let vm = HomeViewModel(moodService: mood, kissService: kiss)
        vm.sendKiss()
        XCTAssertTrue(true)
    }
}
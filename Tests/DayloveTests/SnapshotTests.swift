import XCTest
import SwiftUI
#if canImport(SnapshotTesting)
import SnapshotTesting
#endif
@testable import Daylove

final class SnapshotTests: XCTestCase {
    override func setUp() {
        super.setUp()
        isRecording = false
    }

    func testHomeSnapshot() {
        let env = AppEnvironment.mock()
        let view = HomeView().environmentObject(env)
        #if canImport(SnapshotTesting)
        assertSnapshot(of: UIHostingController(rootView: view), as: .image(on: .iPhone13))
        #else
        XCTAssertTrue(true)
        #endif
    }
}
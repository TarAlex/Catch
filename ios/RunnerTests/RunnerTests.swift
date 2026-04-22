import Flutter
import UIKit
import XCTest

// DropToKnowledge — iOS unit test host.
//
// This file exists to satisfy the RunnerTests Xcode target declared in
// project.pbxproj. Flutter's own widget and integration tests run via
// `flutter test` from the command line, not through this target.
//
// You can add native Swift tests here (e.g. for any Obj-C / Swift glue code
// you add to AppDelegate), or simply leave this file empty.

class RunnerTests: XCTestCase {
    func testExample() throws {
        // A trivial assertion to keep the target green in CI.
        XCTAssertEqual(1 + 1, 2)
    }
}

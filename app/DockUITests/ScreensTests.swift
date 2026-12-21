import XCTest

/// Walks every screen of the app and keeps a screenshot of each in the test result
/// (export with `xcrun xcresulttool export attachments`).
@MainActor
final class ScreensTests: XCTestCase {
    nonisolated override func setUp() {
        continueAfterFailure = false
    }

    func testFirstRun() {
        let app = XCUIApplication()
        app.launchArguments = ["-onboarded", "NO", "-focusHistory", "<5b5d>"]
        app.launch()

        snap(app, "1 welcome")
        element(app, "welcome.begin").tap()
        XCTAssertTrue(element(app, "welcome.waiting").waitForExistence(timeout: 5))
        snap(app, "2 welcome waiting")
    }

    func testFreeHome() {
        let app = XCUIApplication()
        let now = Date()
        let calendar = Calendar.current
        let records = (1...3).map { offset -> String in
            let day = calendar.date(byAdding: .day, value: -offset, to: now)!
            let start = calendar.date(byAdding: .hour, value: 12, to: calendar.startOfDay(for: day))!
            return record(start: start, end: start.addingTimeInterval(45 * 60), endedBy: "phrase")
        }
        let hex = hexEncoded("[" + records.joined(separator: ",") + "]")
        app.launchArguments = ["-onboarded", "YES", "-focusHistory", "<\(hex)>"]
        app.launch()

        XCTAssertTrue(element(app, "home.free").waitForExistence(timeout: 5))
        snap(app, "3 home free")

        element(app, "home.history").tap()
        XCTAssertTrue(element(app, "recap.view").waitForExistence(timeout: 5))
        snap(app, "4 recap")
        element(app, "recap.done").tap()

        element(app, "home.settings").tap()
        XCTAssertTrue(element(app, "settings.view").waitForExistence(timeout: 5))
        snap(app, "5 settings")
        element(app, "settings.done").tap()
    }

    func testEmergencyUnlock() {
        let app = XCUIApplication()
        let now = Date()
        let calendar = Calendar.current
        let earlier = (1...2).map { offset -> String in
            let day = calendar.date(byAdding: .day, value: -offset, to: now)!
            let start = calendar.date(byAdding: .hour, value: 12, to: calendar.startOfDay(for: day))!
            return record(start: start, end: start.addingTimeInterval(45 * 60), endedBy: "phrase")
        }
        let open = record(start: now.addingTimeInterval(-47 * 60), end: nil, endedBy: nil)
        let hex = hexEncoded("[" + ([open] + earlier).joined(separator: ",") + "]")
        app.launchArguments = ["-onboarded", "YES", "-focusHistory", "<\(hex)>"]
        app.launch()

        XCTAssertTrue(element(app, "home.focusing").waitForExistence(timeout: 5))
        snap(app, "6 home focusing")

        element(app, "home.emergency").tap()
        XCTAssertTrue(element(app, "emergency.sheet").waitForExistence(timeout: 5))
        snap(app, "7 emergency sheet")

        app.typeText("x")
        app.typeText("I need an emer")
        snap(app, "7b ritual typing")
        app.typeText("gency unlock")
        XCTAssertTrue(element(app, "home.free").waitForExistence(timeout: 5))
        snap(app, "8 home free after emergency")
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func record(start: Date, end: Date?, endedBy: String?) -> String {
        var result = #"{"id":"\#(UUID().uuidString)","start":\#(start.timeIntervalSinceReferenceDate)"#
        if let end {
            result += #","end":\#(end.timeIntervalSinceReferenceDate)"#
        }
        if let endedBy {
            result += #","endedBy":"\#(endedBy)""#
        }
        return result + "}"
    }

    private func hexEncoded(_ value: String) -> String {
        value.utf8.map { String(format: "%02x", $0) }.joined()
    }

    private func snap(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}

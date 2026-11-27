import XCTest

final class RoadJourney: XCTestCase {
    func testDriveReadGuideAndReturnToRoad() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["GF_SILENT_QA"] = "1"
        app.launch()
        let setup = app.buttons["Setup"]
        if !setup.waitForExistence(timeout: 4), app.buttons["Skip"].exists { app.buttons["Skip"].tap() }
        XCTAssertTrue(setup.waitForExistence(timeout: 6))
        let road = app.coordinate(withNormalizedOffset: CGVector(dx: 0.52, dy: 0.46))
        road.press(forDuration: 2.3)
        let restart = app.buttons["Roost again"]
        XCTAssertTrue(restart.waitForExistence(timeout: 8))
        restart.tap()
        setup.tap()
        app.buttons["Road guide"].tap()
        XCTAssertTrue(app.staticTexts["Read the rain"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        app.buttons["Close"].tap()
        app.buttons["Ledger"].tap()
        let evidence = XCTAttachment(screenshot: app.screenshot()); evidence.name = "run-ledger"; evidence.lifetime = .keepAlways; add(evidence)
        app.buttons["Close"].tap()
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["Ledger"].waitForExistence(timeout: 8))
    }
}

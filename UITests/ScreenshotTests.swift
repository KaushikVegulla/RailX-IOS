import XCTest

/// Captures real simulator screenshots of the app for the README
/// (docs/screenshots/). Runs against the live Supabase backend with no
/// signed-in user, so every screen shows its honest signed-out state —
/// nothing is mocked or staged.
final class ScreenshotTests: XCTestCase {

    private func shot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testScreenshots() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["Search"].waitForExistence(timeout: 15))
        sleep(1)
        shot(app, "01-search")

        // A real search: New Delhi -> Mumbai Central.
        let from = app.textFields["From station code (e.g. NDLS)"]
        XCTAssertTrue(from.waitForExistence(timeout: 5))
        from.tap()
        from.typeText("NDLS")
        let to = app.textFields["To station code (e.g. MMCT)"]
        to.tap()
        to.typeText("MMCT")
        // Dismiss the keyboard, or it covers the tab bar on the way back.
        if app.keyboards.buttons["Return"].exists {
            app.keyboards.buttons["Return"].tap()
        }
        app.buttons["Search trains"].tap()
        // Wait for the search to settle (progress spinner -> message),
        // then screenshot whatever honest state it reached.
        let signedInPrompt = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'Sign in to search'")).firstMatch
        _ = signedInPrompt.waitForExistence(timeout: 20)
        sleep(1)
        shot(app, "02-results")

        // Back to the Search tab, then Trips (signed out).
        app.navigationBars.buttons.firstMatch.tap()
        if app.keyboards.buttons["Return"].exists {
            app.keyboards.buttons["Return"].tap()
        }
        app.tabBars.buttons["Trips"].tap()
        XCTAssertTrue(app.staticTexts["Sign in to see your trips — they're stored in your RailX account, on Android and iOS alike."].waitForExistence(timeout: 10))
        shot(app, "03-trips")

        // Profile (signed out), then the sign-in screen.
        app.tabBars.buttons["Profile"].tap()
        XCTAssertTrue(app.staticTexts["You're not signed in."].waitForExistence(timeout: 10))
        shot(app, "04-profile")
        app.buttons["Sign in"].tap()
        XCTAssertTrue(app.staticTexts["Use the same account as RailX Android — both apps share one Supabase backend."].waitForExistence(timeout: 10))
        shot(app, "05-sign-in")
    }
}

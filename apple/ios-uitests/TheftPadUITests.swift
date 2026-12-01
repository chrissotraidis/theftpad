import XCTest

/// Drives TheftPad in the Simulator through its real touch controls: the
/// overlay's buttons and sticks feed reG2's gamepad input exactly as on a
/// device. Screenshots are kept as attachments in the result bundle
/// (scripts/ios-uitest.sh exports them). GTA2 data must already be installed
/// in the app container (scripts/sim-seed-game-data.sh).
final class TheftPadUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = true
        XCUIDevice.shared.orientation = .landscapeLeft
        app = XCUIApplication()
        // TEST_RUNNER_GTA2* variables given to xcodebuild reach the app.
        for (key, value) in ProcessInfo.processInfo.environment where key.hasPrefix("GTA2") {
            app.launchEnvironment[key] = value
        }
        app.launch()
    }

    private func snapshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func button(_ identifier: String) -> XCUIElement {
        app.buttons.matching(identifier: identifier).firstMatch
    }

    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }

    /// From the intro to a city with the OK button only, as a player would.
    /// The Simulator draws OpenGL ES in software, a few frames a second, so
    /// presses are long and patient.
    private func enterGame() {
        let fire = button("fire")
        XCTAssertTrue(fire.waitForExistence(timeout: 30))
        for _ in 0..<40 where fire.label != "FIRE" {
            fire.press(forDuration: 0.6)
            pause(5)
        }
        XCTAssertEqual(fire.label, "FIRE", "the game did not start")
    }

    private func hold(_ element: XCUIElement, towards offset: CGVector, seconds: TimeInterval) {
        let center = element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let edge = element.coordinate(withNormalizedOffset: offset)
        center.press(forDuration: 0.05, thenDragTo: edge, withVelocity: .fast, thenHoldForDuration: seconds)
    }

    /// On a Simulator without game data: the import screen TheftPad shows first.
    func testFirstLaunchScreen() {
        let choose = app.buttons["Choose GTA2 Folder or File…"]
        XCTAssertTrue(choose.waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["Import from TheftPad Folder"].exists)
        snapshot("00-first-launch")
        app.buttons["Import from TheftPad Folder"].tap()
        pause(2)
        snapshot("00-first-launch-empty-import-folder")
    }

    /// On a Simulator without game data, with a GTA2 folder in Files › TheftPad › Import
    /// (scripts/prepare-game-data.sh): the import runs and the game starts.
    func testImportFromTheftPadFolder() {
        let folderImport = app.buttons["Import from TheftPad Folder"]
        XCTAssertTrue(folderImport.waitForExistence(timeout: 20))
        folderImport.tap()
        pause(3)
        snapshot("05-importing")
        XCTAssertTrue(button("TheftPadMenu").waitForExistence(timeout: 300), "the game did not start after the import")
        pause(5)
        snapshot("06-game-started")
    }

    func testMenusAndSettings() {
        pause(30)
        snapshot("01-frontend")
        let menu = button("TheftPadMenu")
        XCTAssertTrue(menu.waitForExistence(timeout: 10))
        menu.tap()
        pause(12)
        snapshot("02-three-dot-menu")
        let settings = app.buttons["Touch Control Settings…"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 15))
        settings.tap()
        pause(3)
        snapshot("03-touch-settings")
        app.buttons["Close touch control settings"].firstMatch.tap()
    }

    func testTouchControlsPlayTheGame() {
        enterGame()
        pause(6)
        snapshot("10-in-game")
        hold(app.otherElements["move"], towards: CGVector(dx: 0.5, dy: 0.0), seconds: 4)
        snapshot("11-after-walking")
        button("fire").press(forDuration: 1.5)
        snapshot("12-after-firing")
        button("jump").tap()
        pause(1)
        button("next").tap()
        pause(1)
        snapshot("13-weapon-cycled")
        button("TheftPadMenu").tap()
        pause(2)
        snapshot("14-menu-pauses-game")
        app.buttons["Resume Game"].firstMatch.tap()
        pause(2)
        snapshot("15-resumed")
    }

    /// The three-dot menu's game-data, log and about actions.
    func testMenuActions() {
        let menu = button("TheftPadMenu")
        XCTAssertTrue(menu.waitForExistence(timeout: 60))
        pause(5)
        menu.tap()
        app.buttons["About TheftPad"].firstMatch.tap()
        XCTAssertTrue(app.alerts["TheftPad"].waitForExistence(timeout: 15))
        snapshot("20-about")
        app.alerts["TheftPad"].buttons["OK"].tap()
        pause(2)
        menu.tap()
        app.buttons["Game Data & Saves"].firstMatch.tap()
        pause(2)
        snapshot("21-game-data-menu")
        app.buttons["Back Up Saves to Files"].firstMatch.tap()
        let backup = app.alerts.firstMatch
        XCTAssertTrue(backup.waitForExistence(timeout: 15))
        snapshot("22-save-backup")
        backup.buttons["OK"].tap()
        pause(2)
        menu.tap()
        app.buttons["Share Diagnostic Log…"].firstMatch.tap()
        pause(4)
        snapshot("23-share-log")
    }

    private func waitForLabel(_ element: XCUIElement, _ label: String, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if element.label == label {
                return true
            }
            pause(1)
        }
        return element.label == label
    }

    /// Driving through the touch controls. The game must start beside a parked car, as Residential does
    /// (scripts/sim-play-city.sh ste).
    func testDrivingByTouch() {
        let fire = button("fire")
        XCTAssertTrue(fire.waitForExistence(timeout: 60))
        XCTAssertTrue(waitForLabel(fire, "FIRE", timeout: 60), "the city did not start")
        pause(4)
        snapshot("30-on-foot")
        let enter = button("enter")
        var driving = false
        for attempt in 0..<4 where !driving {
            if attempt > 0 {
                // Closer to the cars parked to the west.
                hold(app.otherElements["move"], towards: CGVector(dx: 0.0, dy: 0.5), seconds: 1.0)
            }
            enter.press(forDuration: 0.6)
            driving = waitForLabel(enter, "EXIT", timeout: 15)
        }
        XCTAssertTrue(driving, "the player did not get into a car")
        snapshot("31-in-car")
        let gas = button("gas")
        let brake = button("brake")
        XCTAssertTrue(gas.exists && gas.isHittable, "GAS does not show while driving")
        XCTAssertTrue(brake.exists && brake.isHittable, "BRAKE does not show while driving")
        XCTAssertEqual(button("jump").label, "H-BRAKE")
        // Full throttle: the last quarter of the GAS slider.
        gas.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).press(forDuration: 3.0)
        snapshot("32-after-gas")
        hold(app.otherElements["move"], towards: CGVector(dx: 1.0, dy: 0.5), seconds: 1.5)
        snapshot("33-after-steering")
        brake.press(forDuration: 2.0)
        button("jump").press(forDuration: 0.6)
        snapshot("34-after-braking")
        enter.press(forDuration: 0.6)
        XCTAssertTrue(waitForLabel(enter, "ENTER", timeout: 20), "the player did not get out")
        pause(2)
        XCTAssertFalse(gas.isHittable, "GAS still shows on foot")
        snapshot("35-on-foot-again")
    }

    /// Saving with reG2's AUTOSAVE on: PAUSE, then QUIT GAME tapped on the screen, then SAVE AND QUIT.
    func testSaveAndQuitByTouch() {
        enterGame()
        pause(6)
        button("pause").press(forDuration: 0.6)
        pause(3)
        snapshot("40-paused")
        // QUIT GAME, the pause menu's last line, tapped where reG2 draws it.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.40, dy: 0.59)).tap()
        pause(3)
        snapshot("41-quit-choices")
        button("fire").press(forDuration: 0.6)
        pause(8)
        snapshot("42-after-save-and-quit")
        XCTAssertTrue(waitForLabel(button("fire"), "OK", timeout: 30), "the game did not return to the start menu")
    }

    /// After testSaveAndQuitByTouch: OK through PLAY, LOAD GAME (selected when a save exists) and the city's
    /// autosave, back into the game.
    func testLoadSavedGameByTouch() {
        let fire = button("fire")
        XCTAssertTrue(fire.waitForExistence(timeout: 30))
        for step in 0..<5 {
            fire.press(forDuration: 0.6)
            pause(5)
            snapshot("5\(step)-frontend")
            if fire.label == "FIRE" {
                break
            }
        }
        XCTAssertEqual(fire.label, "FIRE", "the saved game did not load")
    }
}

import XCTest

final class SecureLoginAppUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUpWithError() throws {
        try super.setUpWithError()

        continueAfterFailure = false
        app = XCUIApplication()

        app.launchArguments = ["--uitesting-reset"]
        app.launch()
    }

    // MARK: - 1. App launches and shows login screen

    func test_loginScreen_isDisplayed() {
        XCTAssertTrue(app.textFields["usernameField"].exists)
        XCTAssertTrue(app.secureTextFields["passwordField"].exists)
        XCTAssertTrue(app.buttons["loginButton"].exists)
    }

    // MARK: - 2. Successful login navigates to welcome screen

    func test_successfulLogin_navigatesToWelcome() {
        let username = app.textFields["usernameField"]
        let password = app.secureTextFields["passwordField"]
        let loginButton = app.buttons["loginButton"]

        username.tap()
        username.typeText("chaithu")

        password.tap()
        password.typeText("banka123")

        loginButton.tap()

        let welcomeText = app.staticTexts["welcomeText"]
        XCTAssertTrue(
            welcomeText.waitForExistence(timeout: 2),
            "Welcome screen should be displayed after successful login"
        )
    }

    // MARK: - 3. Invalid login shows error message

    func test_invalidLogin_showsErrorMessage() {
        let username = app.textFields["usernameField"]
        let password = app.secureTextFields["passwordField"]
        let loginButton = app.buttons["loginButton"]

        username.tap()
        username.typeText("wronguser")

        password.tap()
        password.typeText("wrongpass")

        loginButton.tap()

        let errorText = app.staticTexts["errorText"]
        XCTAssertTrue(
            errorText.waitForExistence(timeout: 2),
            "Error message should appear for invalid credentials"
        )
    }

    // MARK: - 4. Lockout after 3 failed attempts

    func test_lockoutAfterThreeFailures() {
        let username = app.textFields["usernameField"]
        let password = app.secureTextFields["passwordField"]
        let loginButton = app.buttons["loginButton"]

        for _ in 0..<3 {
            username.tap()
            username.typeText("wronguser")

            password.tap()
            password.typeText("wrongpass")

            loginButton.tap()
        }

        let errorText = app.staticTexts["errorText"]
        XCTAssertTrue(
            errorText.waitForExistence(timeout: 2),
            "Lockout message should be shown after 3 failures"
        )
    }

    // MARK: - 5. Remember me persists login (basic)

    func test_rememberMe_persistsSession() {
        let rememberToggle = app.switches["rememberToggle"]
        let username = app.textFields["usernameField"]
        let password = app.secureTextFields["passwordField"]
        let loginButton = app.buttons["loginButton"]

        

        username.tap()
        username.typeText("chaithu")

        password.tap()
        password.typeText("banka123")
        
        rememberToggle.tap()

        loginButton.tap()

        app.terminate()
        app.launch()

        XCTAssertTrue(
            app.staticTexts["welcomeText"].waitForExistence(timeout: 5),
            "User should remain logged in when Remember Me is enabled"
        )
    }
}

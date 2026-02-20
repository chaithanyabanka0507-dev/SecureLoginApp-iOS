import XCTest
@testable import SecureLoginApp

@MainActor
final class SecureLoginAppTests: XCTestCase {

    private var viewModel: AuthViewModel!
    private var authService: MockAuthService!
    private var networkMonitor: MockNetworkMonitor!
    private var timeProvider: MockTimeProvider!

    override func setUp() {
        super.setUp()
        
        UserDefaults.standard.removeObject(forKey: "lockout_until")
        KeychainManager.clearToken()

        authService = MockAuthService()
        networkMonitor = MockNetworkMonitor()
        timeProvider = MockTimeProvider()

        viewModel = AuthViewModel(
            authService: authService,
            networkMonitor: networkMonitor,
            timeProvider: timeProvider
        )
    }

    override func tearDown() {
        viewModel = nil
        authService = nil
        networkMonitor = nil
        timeProvider = nil
        super.tearDown()
    }

    // MARK: - 1. Validation enables/disables button

    func test_loginButtonDisabled_whenInputsInvalid() {
        XCTAssertFalse(viewModel.uiState.canSubmit)

        viewModel.onUsernameChanged("ab")
        viewModel.onPasswordChanged("123")

        XCTAssertFalse(viewModel.uiState.canSubmit)
    }

    func test_loginButtonEnabled_whenInputsValid() {
        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("banka123")

        XCTAssertTrue(viewModel.uiState.canSubmit)
    }

    // MARK: - 2. Success → navigation event

    func test_successfulLogin_emitsNavigationEvent() async {
        authService.loginResult = .success("token")
        networkMonitor.isOnline = true

        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("banka123")

        let navigationExpectation = expectation(description: "Navigation emitted")

        Task {
            for await _ in viewModel.navigationEvents {
                navigationExpectation.fulfill()
                break
            }
        }

        await viewModel.submitLogin()

        await fulfillment(of: [navigationExpectation], timeout: 1.0)
    }

    // MARK: - 3. Error increments failure count

    func test_loginFailure_incrementsFailureCount() async {
        authService.loginResult = .failure(.invalidCredentials)
        networkMonitor.isOnline = true

        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("wrongpass")

        await viewModel.submitLogin()

        XCTAssertEqual(viewModel.uiState.failureCount, 1)
        XCTAssertEqual(viewModel.uiState.errorMessage, AuthError.invalidCredentials.message)
    }

    // MARK: - 4. Lockout after 3 failures

    func test_lockoutOccurs_afterThreeFailures() async {
        authService.loginResult = .failure(.invalidCredentials)
        networkMonitor.isOnline = true

        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("wrongpass")

        await viewModel.submitLogin()
        await viewModel.submitLogin()
        await viewModel.submitLogin()

        XCTAssertNotNil(viewModel.uiState.blockExpiresAt)
        XCTAssertEqual(viewModel.uiState.failureCount, 3)
        XCTAssertEqual(viewModel.uiState.failureCount, 3)
    }

    // MARK: - 5. Offline → show message, no service call

    func test_offlineLogin_showsError_andDoesNotCallService() async {
        networkMonitor.isOnline = false

        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("password123")

        await viewModel.submitLogin()

        XCTAssertEqual(viewModel.uiState.errorMessage, AuthError.noInternet.message)
        XCTAssertEqual(authService.loginCallCount, 0)
    }

    // MARK: - 6. Remember me persists token

    func test_rememberMe_savesTokenOnSuccess() async {
        authService.loginResult = .success("token")
        networkMonitor.isOnline = true

        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("password123")
        viewModel.onRememberUserChanged(true)

        await viewModel.submitLogin()

        XCTAssertEqual(KeychainManager.fetchToken(), "token")
    }
    
    func test_inputSanitization_trimsWhitespace() {
        viewModel.onUsernameChanged("  Chaithu  ")
        viewModel.onPasswordChanged("  banka123  ")

        XCTAssertEqual(viewModel.uiState.username, "Chaithu")
        XCTAssertEqual(viewModel.uiState.password, "banka123")
    }
    
    func test_rememberMe_unchecked_doesNotSaveToken() async {
        authService.loginResult = .success("token")
        networkMonitor.isOnline = true

        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("banka123")
        viewModel.onRememberUserChanged(false)

        await viewModel.submitLogin()

        XCTAssertNil(KeychainManager.fetchToken())
    }
    
    func test_lockoutTimer_expiresCorrectly() async {
        authService.loginResult = .failure(.invalidCredentials)
        networkMonitor.isOnline = true

        viewModel.onUsernameChanged("chaithu")
        viewModel.onPasswordChanged("wrongpass")

        // Trigger lockout
        for _ in 0..<3 {
            await viewModel.submitLogin()
        }

        XCTAssertNotNil(viewModel.uiState.blockExpiresAt)

        // Fast-forward time
        timeProvider.currentTime =
            timeProvider.currentTime.addingTimeInterval(61)

        // Try login again after expiry
        await viewModel.submitLogin()

        XCTAssertNotEqual(
            viewModel.uiState.errorMessage,
            AuthError.accountBlocked(remainingSeconds: 0).message
        )
    }
}

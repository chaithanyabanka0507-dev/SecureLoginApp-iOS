import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {

    // MARK: - Published State

    @Published private(set) var uiState = AuthUiState()

    // Navigation event (success)
    private let navigationEventsStream: AsyncStream<Void>
    private let navigationContinuation: AsyncStream<Void>.Continuation

    var navigationEvents: AsyncStream<Void> {
        navigationEventsStream
    }

    // MARK: - Dependencies

    private let authService: AuthServicing
    private let networkMonitor: NetworkMonitoring
    private let timeProvider: TimeProvider

    
    private let maxFailures = 3
    private let lockoutDuration: TimeInterval = 60

    // MARK: - Init

    init(
        authService: AuthServicing,
        networkMonitor: NetworkMonitoring,
        timeProvider: TimeProvider = SystemTimeProvider()
    ) {
        self.authService = authService
        self.networkMonitor = networkMonitor
        self.timeProvider = timeProvider
        
        var continuation: AsyncStream<Void>.Continuation!
            self.navigationEventsStream = AsyncStream { cont in
                continuation = cont
            }
            self.navigationContinuation = continuation

        restoreLockoutIfNeeded()
    }

    // MARK: - User Actions

    func onUsernameChanged(_ value: String) {
        let sanitized = value
                .trimmingCharacters(in: .whitespacesAndNewlines)

            uiState.username = sanitized
            uiState.errorMessage = nil
    }

    func onPasswordChanged(_ value: String) {
        let sanitized = value
                .trimmingCharacters(in: .whitespacesAndNewlines)

            uiState.password = sanitized
            uiState.errorMessage = nil
    }

    func onRememberUserChanged(_ value: Bool) {
        uiState.rememberUser = value
    }

    func submitLogin() async {
        
        if isCurrentlyBlocked() {
            showBlockMessage()
            return
        }

        // Offline handling
        guard networkMonitor.isConnected else {
            uiState.errorMessage = AuthError.noInternet.message
            return
        }

        uiState.isLoading = true
        uiState.errorMessage = nil

        let result = await authService.login(
            username: uiState.username,
            password: uiState.password
        )

        uiState.isLoading = false

        switch result {
        case .success(let token):
            handleSuccess(token: token)

        case .failure:
            handleFailure()
        }
    }

    func reset() {
        KeychainManager.clearToken()
        UserDefaults.standard.removeObject(forKey: "lockout_until")
        uiState = AuthUiState()
    }

    // MARK: - Private Helpers

    private func handleSuccess(token: String) {
        uiState.failureCount = 0
        uiState.blockExpiresAt = nil

        UserDefaults.standard.removeObject(forKey: "lockout_until")

        if uiState.rememberUser {
            KeychainManager.saveToken(token)
        }

        navigationContinuation.yield(())
    }

    private func handleFailure() {
        uiState.failureCount += 1
        uiState.errorMessage = AuthError.invalidCredentials.message

        if uiState.failureCount >= maxFailures {
            let expiry = timeProvider.now().addingTimeInterval(lockoutDuration)
            uiState.blockExpiresAt = expiry
            UserDefaults.standard.set(expiry.timeIntervalSince1970, forKey: "lockout_until")
        }
    }
    
    private func initiateLockout() {
            let expiry = timeProvider.now().addingTimeInterval(lockoutDuration)
            uiState.blockExpiresAt = expiry

            UserDefaults.standard.set(
                expiry.timeIntervalSince1970,
                forKey: "lockout_until"
            )
        }

    private func showBlockMessage() {
        guard let expiry = uiState.blockExpiresAt else { return }
        let remaining = Int(expiry.timeIntervalSince(timeProvider.now()))
        uiState.errorMessage = AuthError
            .accountBlocked(remainingSeconds: remaining)
            .message
    }

     func restoreSessionIfNeeded() {
        if let _ = KeychainManager.fetchToken() {
            navigationContinuation.yield(())
        }
    }

    private func restoreLockoutIfNeeded() {
        let timestamp = UserDefaults.standard.double(forKey: "lockout_until")
        guard timestamp > 0 else { return }

        let expiry = Date(timeIntervalSince1970: timestamp)
        if expiry > timeProvider.now() {
            uiState.blockExpiresAt = expiry
        } else {
            UserDefaults.standard.removeObject(forKey: "lockout_until")
        }
    }
    
    private func isCurrentlyBlocked() -> Bool {
        guard let expiry = uiState.blockExpiresAt else { return false }
        return expiry > timeProvider.now()
    }
}

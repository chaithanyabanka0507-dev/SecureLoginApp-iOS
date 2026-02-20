import Foundation

/// Represents the complete UI state of the authentication screen.
/// This struct is immutable and driven entirely by the ViewModel.
struct AuthUiState {

    // MARK: - User Input
    var username: String = ""
    var password: String = ""
    var rememberUser: Bool = false

    // MARK: - UI State
    var isLoading: Bool = false
    var failureCount: Int = 0
    var errorMessage: String? = nil

    /// Timestamp until which the user is blocked (lockout)
    var blockExpiresAt: Date? = nil

    // MARK: - Derived State

    /// Returns true if the user is currently blocked from logging in
//    var isBlocked: Bool {
//        guard let expiry = blockExpiresAt else { return false }
//        return expiry > Date()
//    }

    /// Returns true when the login button should be enabled
    var canSubmit: Bool {
        return isUsernameValid &&
               isPasswordValid &&
               !isLoading
    }

    /// Username validation error (if any)
    var usernameError: String? {
        if username.isEmpty { return nil }
        if username.contains(" ") {
            return "Username must not contain spaces"
        }
        if username.count < 3 {
            return "Username must be at least 3 characters"
        }
        return nil
    }

    /// Password validation error (if any)
    var passwordError: String? {
        if password.isEmpty { return nil }
        if password.count < 8 {
            return "Password must be at least 8 characters"
        }
        return nil
    }

    // MARK: - Private Helpers

    private var isUsernameValid: Bool {
        username.count >= 3 && !username.contains(" ")
    }

    private var isPasswordValid: Bool {
        password.count >= 8
    }
}

import Foundation

/// Contract for authentication operations.
/// Abstracted to allow mocking in tests.
protocol AuthServicing {
    func login(username: String, password: String) async -> Result<String, AuthError>
}

/// Default implementation simulating a backend authentication call.
final class AuthService: AuthServicing {

    /// Simulated async login call.
    /// Replace with real API integration when needed.
    func login(username: String, password: String) async -> Result<String, AuthError> {
        // Simulate network latency
        try? await Task.sleep(nanoseconds: 400_000_000) // 0.4s

        // Demo credentials 
        if username.lowercased() == "chaithu", password == "banka123" {
            return .success("mock_jwt_token_123")
        } else {
            return .failure(.invalidCredentials)
        }
    }
}

import Foundation
@testable import SecureLoginApp 

final class MockAuthService: AuthServicing {

    var loginResult: Result<String, AuthError> = .failure(.invalidCredentials)
    private(set) var loginCallCount = 0

    func login(username: String, password: String) async -> Result<String, AuthError> {
        loginCallCount += 1
        return loginResult
    }
}

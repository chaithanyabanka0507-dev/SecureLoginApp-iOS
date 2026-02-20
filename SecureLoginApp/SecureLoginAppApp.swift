
import SwiftUI

@main
struct SecureLoginAppApp: App {
    @State private var isLoggedIn: Bool = false
    
    init() {
            if CommandLine.arguments.contains("--uitesting-reset") {
                // Clear persisted state for UI tests
                KeychainManager.clearToken()
                UserDefaults.standard.removeObject(forKey: "lockout_until")
            }
        }

       var body: some Scene {
           WindowGroup {
               if isLoggedIn {
                   WelcomeScreen {
                       // Logout
                       isLoggedIn = false
                   }
               } else {
                   AuthScreen(
                       viewModel: makeAuthViewModel(),
                       onLoginSuccess: {
                           isLoggedIn = true
                       }
                   )
               }
           }
       }

       // MARK: - Dependency Wiring

       private func makeAuthViewModel() -> AuthViewModel {
           let authService = AuthService()
           let networkMonitor = NetworkMonitor()
           let timeProvider = SystemTimeProvider()

           return AuthViewModel(
               authService: authService,
               networkMonitor: networkMonitor,
               timeProvider: timeProvider
           )
       }
}

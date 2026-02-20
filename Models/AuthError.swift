import Foundation

/// Represents authentication-related errors in a user-friendly way.
/// This enum is used by the ViewModel to map failures into UI messages.
enum AuthError: Error, Equatable {

    case invalidCredentials
    case noInternet
    case accountBlocked(remainingSeconds: Int)
    case unknown

    /// Message suitable for displaying in the UI
    var message: String {
        switch self {
        case .invalidCredentials:
            return "Username or password is incorrect."

        case .noInternet:
            return "You appear to be offline. Please check your internet connection."

        case .accountBlocked(let remainingSeconds):
            let minutes = max(1, remainingSeconds / 60)
            return "Too many failed attempts. Try again in \(minutes) minute(s)."

        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}

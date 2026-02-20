import Foundation

/// Abstraction for providing current time.
/// Allows deterministic testing of time-based logic like lockout.
protocol TimeProvider {
    func now() -> Date
}

/// Default implementation using system clock
final class SystemTimeProvider: TimeProvider {
    func now() -> Date {
        Date()
    }
}

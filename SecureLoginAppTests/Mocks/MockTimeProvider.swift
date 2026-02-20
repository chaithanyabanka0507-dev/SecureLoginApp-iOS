import Foundation
@testable import SecureLoginApp 

final class MockTimeProvider: TimeProvider {
    var currentTime: Date = Date()
    func now() -> Date { currentTime }
}

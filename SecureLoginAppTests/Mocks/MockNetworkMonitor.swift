import Foundation
@testable import SecureLoginApp

final class MockNetworkMonitor: NetworkMonitoring {
    var isOnline: Bool = true
    var isConnected: Bool { isOnline }
}

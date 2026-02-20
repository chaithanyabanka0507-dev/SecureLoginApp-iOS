import Foundation
import Network

/// Abstraction to allow mocking in tests
protocol NetworkMonitoring {
    var isConnected: Bool { get }
}

/// Default implementation using NWPathMonitor
final class NetworkMonitor: NetworkMonitoring {

    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "NetworkMonitorQueue")

    private(set) var isConnected: Bool = true

    init() {
        monitor = NWPathMonitor()
        monitor.pathUpdateHandler = { [weak self] path in
            self?.isConnected = (path.status == .satisfied)
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}

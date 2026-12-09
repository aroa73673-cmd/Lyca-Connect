import Foundation
import Network

/// Reachability via NWPathMonitor. Reports only what iOS exposes:
/// connection status and interface type. Never signal strength.
@MainActor
final class ReachabilityMonitor: ObservableObject {
    enum ConnectionStatus: String {
        case connected = "Connected"
        case disconnected = "No Connection"
        case unknown = "Checking…"
    }

    @Published private(set) var status: ConnectionStatus = .unknown
    @Published private(set) var interfaceDescription: String = "Not available"
    @Published private(set) var isCellular: Bool = false
    @Published private(set) var isWifi: Bool = false
    @Published private(set) var isExpensive: Bool = false
    @Published private(set) var isConstrained: Bool = false

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.private.lycaconnect.reachability")

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                guard let self else { return }
                self.status = path.status == .satisfied ? .connected : .disconnected
                self.isCellular = path.usesInterfaceType(.cellular)
                self.isWifi = path.usesInterfaceType(.wifi)
                self.isExpensive = path.isExpensive
                self.isConstrained = path.isConstrained
                if path.usesInterfaceType(.cellular) {
                    self.interfaceDescription = "Cellular"
                } else if path.usesInterfaceType(.wifi) {
                    self.interfaceDescription = "Wi-Fi"
                } else if path.usesInterfaceType(.wiredEthernet) {
                    self.interfaceDescription = "Wired"
                } else {
                    self.interfaceDescription = "Not available"
                }
            }
        }
        monitor.start(queue: queue)
    }
}

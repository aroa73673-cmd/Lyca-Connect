import Foundation
import Network

@MainActor
final class ConnectivityHistoryRecorder {
    static let shared = ConnectivityHistoryRecorder()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.private.lycaconnect.connectivity-history")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in self?.record(path) }
        }
        monitor.start(queue: queue)
    }

    func start() {}

    private func record(_ path: NWPath) {
        let connected = path.status == .satisfied
        let interface = ConnectivityProbe.interfaceName(path)
        let radio = CarrierInfoProvider().current().radioAccessTechnology
        NetworkHistoryStore.shared.recordConnectivity(
            isConnected: connected,
            interface: interface,
            isExpensive: path.isExpensive,
            radioTechnology: radio
        )
        SharedSnapshotStore.updateConnectivity(
            isConnected: connected,
            interfaceName: interface,
            isExpensive: path.isExpensive,
            radioTechnology: radio
        )
    }
}

import Foundation
import Network

struct ConnectivitySnapshot: Sendable {
    let connected: Bool
    let interface: String
    let isExpensive: Bool
    let timedOut: Bool
}

enum ConnectivityProbe {
    static func current(timeout: TimeInterval = 1.2) async -> ConnectivitySnapshot {
        let monitor = NWPathMonitor()
        monitor.start(queue: DispatchQueue(label: "com.private.lycaconnect.connectivity-probe"))
        try? await Task.sleep(nanoseconds: UInt64(max(timeout, 0.1) * 1_000_000_000))
        let path = monitor.currentPath
        let snapshot = ConnectivitySnapshot(
            connected: path.status == .satisfied,
            interface: interfaceName(path),
            isExpensive: path.isExpensive,
            timedOut: false
        )
        monitor.cancel()
        return snapshot
    }

    static func interfaceName(_ path: NWPath) -> String {
        if path.usesInterfaceType(.cellular) { return "Cellular" }
        if path.usesInterfaceType(.wifi) { return "Wi-Fi" }
        if path.usesInterfaceType(.wiredEthernet) { return "Wired" }
        if path.usesInterfaceType(.loopback) { return "Loopback" }
        return "Not available"
    }
}

enum DNSResolver {
    static func resolutionMilliseconds(host: String) async -> Double? {
        await Task.detached(priority: .userInitiated) { () -> Double? in
            var hints = addrinfo(ai_flags: 0,
                                 ai_family: AF_UNSPEC,
                                 ai_socktype: SOCK_STREAM,
                                 ai_protocol: 0,
                                 ai_addrlen: 0,
                                 ai_canonname: nil,
                                 ai_addr: nil,
                                 ai_next: nil)
            var result: UnsafeMutablePointer<addrinfo>?
            let start = Date()
            let status = getaddrinfo(host, "443", &hints, &result)
            let milliseconds = Date().timeIntervalSince(start) * 1000.0
            if let result { freeaddrinfo(result) }
            return status == 0 ? milliseconds : nil
        }.value
    }
}

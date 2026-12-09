import Foundation
import Network

/// TCP connect latency. iOS does not allow ICMP ping from apps, so this is
/// honestly labelled "TCP connect latency" everywhere it is shown.
struct PingSample: Sendable {
    let host: String
    let milliseconds: Double
}

/// Guards a continuation so it can only ever be resumed once, even if the
/// connection state handler and the timeout both fire.
/// T is Sendable-constrained: Swift 6.2's continuation resume takes its
/// value as `sending`, so only a Sendable payload may cross the boundary.
private final class OnceContinuation<T: Sendable>: @unchecked Sendable {
    private var resumed = false
    private let lock = NSLock()
    private let continuation: CheckedContinuation<T, Never>

    init(_ continuation: CheckedContinuation<T, Never>) {
        self.continuation = continuation
    }

    func resume(returning value: T) {
        lock.lock()
        defer { lock.unlock() }
        guard !resumed else { return }
        resumed = true
        continuation.resume(returning: value)
    }
}

struct PingService: Sendable {
    /// Measures one TCP connect to host:port and returns latency in ms, or nil on failure.
    func measureOnce(host: String, port: UInt16 = 443) async -> Double? {
        guard let nwPort = NWEndpoint.Port(rawValue: port) else { return nil }
        let endpoint = NWEndpoint.hostPort(host: NWEndpoint.Host(host), port: nwPort)
        let connection = NWConnection(to: endpoint, using: .tcp)
        let start = Date()
        return await withCheckedContinuation { continuation in
            let once = OnceContinuation<Double?>(continuation)
            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    let ms = Date().timeIntervalSince(start) * 1000.0
                    once.resume(returning: ms)
                    connection.cancel()
                case .failed, .cancelled:
                    once.resume(returning: nil)
                default:
                    break
                }
            }
            connection.start(queue: .global(qos: .userInitiated))
            // Timeout guard: cancel after 10 seconds.
            DispatchQueue.global().asyncAfter(deadline: .now() + 10) {
                connection.cancel()
            }
        }
    }

    /// 4 samples per host; returns the samples that succeeded.
    func measure(host: String, samples: Int = 4) async -> [PingSample] {
        var results: [PingSample] = []
        for _ in 0..<samples {
            if let ms = await measureOnce(host: host) {
                results.append(PingSample(host: host, milliseconds: ms))
            }
        }
        return results
    }

    static func averageMilliseconds(_ samples: [PingSample]) -> Double? {
        guard !samples.isEmpty else { return nil }
        return samples.map(\.milliseconds).reduce(0, +) / Double(samples.count)
    }

    static func jitterMilliseconds(_ samples: [PingSample]) -> Double? {
        guard samples.count >= 2 else { return nil }
        let differences = zip(samples.dropFirst(), samples).map {
            abs($0.milliseconds - $1.milliseconds)
        }
        return differences.reduce(0, +) / Double(differences.count)
    }
}

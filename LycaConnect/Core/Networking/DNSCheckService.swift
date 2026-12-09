import Foundation
import Network

/// DNS resolution check and HTTPS reachability check. Real measurements only.
struct DNSCheckResult: Sendable {
    let host: String
    let succeeded: Bool
    let milliseconds: Double?
    let detail: String
}

struct HTTPSCheckResult: Sendable {
    let url: URL
    let statusCode: Int?
    let milliseconds: Double?
    let succeeded: Bool
}

private final class OnceBoolContinuation: @unchecked Sendable {
    private var resumed = false
    private let lock = NSLock()
    private let continuation: CheckedContinuation<Bool, Never>

    init(_ continuation: CheckedContinuation<Bool, Never>) {
        self.continuation = continuation
    }

    func resume(returning value: Bool) {
        lock.lock()
        defer { lock.unlock() }
        guard !resumed else { return }
        resumed = true
        continuation.resume(returning: value)
    }
}

struct DNSCheckService: Sendable {
    /// Resolves the host by attempting a TCP connection; success means DNS resolved.
    func checkDNS(host: String) async -> DNSCheckResult {
        let start = Date()
        guard let port = NWEndpoint.Port(rawValue: 443) else {
            return DNSCheckResult(host: host, succeeded: false, milliseconds: nil,
                                  detail: "Could not resolve or connect")
        }
        let endpoint = NWEndpoint.hostPort(host: NWEndpoint.Host(host), port: port)
        let connection = NWConnection(to: endpoint, using: .tcp)
        let succeeded = await withCheckedContinuation { continuation in
            let once = OnceBoolContinuation(continuation)
            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    once.resume(returning: true)
                    connection.cancel()
                case .failed, .cancelled:
                    once.resume(returning: false)
                default:
                    break
                }
            }
            connection.start(queue: .global(qos: .userInitiated))
            DispatchQueue.global().asyncAfter(deadline: .now() + 10) {
                connection.cancel()
            }
        }
        let ms = Date().timeIntervalSince(start) * 1000.0
        return DNSCheckResult(host: host, succeeded: succeeded,
                              milliseconds: succeeded ? ms : nil,
                              detail: succeeded ? "Resolved and connected" : "Could not resolve or connect")
    }

    /// Simple HTTPS GET; reports HTTP status and round-trip time.
    func checkHTTPS(url: URL, session: URLSession = .shared) async -> HTTPSCheckResult {
        let start = Date()
        do {
            let (_, response) = try await session.data(from: url)
            let ms = Date().timeIntervalSince(start) * 1000.0
            if let http = response as? HTTPURLResponse {
                return HTTPSCheckResult(url: url, statusCode: http.statusCode,
                                        milliseconds: ms,
                                        succeeded: (200...399).contains(http.statusCode))
            }
            return HTTPSCheckResult(url: url, statusCode: nil, milliseconds: ms, succeeded: false)
        } catch {
            return HTTPSCheckResult(url: url, statusCode: nil, milliseconds: nil, succeeded: false)
        }
    }
}

import Foundation

enum SpeedTestSize: String, CaseIterable, Identifiable, Sendable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var downloadBytes: Int64 {
        switch self {
        case .small: return 2_000_000
        case .medium: return 10_000_000
        case .large: return 25_000_000
        }
    }

    var uploadBytes: Int64 {
        switch self {
        case .small: return 1_000_000
        case .medium: return 5_000_000
        case .large: return 10_000_000
        }
    }
}

enum SpeedTestEndpoint: String, CaseIterable, Identifiable, Sendable {
    case cloudflare
    case ovh

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cloudflare: return "Cloudflare Speed"
        case .ovh: return "OVH Proof (download only)"
        }
    }

    var supportsUpload: Bool { self == .cloudflare }

    var host: String {
        switch self {
        case .cloudflare: return "speed.cloudflare.com"
        case .ovh: return "proof.ovh.net"
        }
    }

    func downloadURL(bytes: Int64) -> URL? {
        switch self {
        case .cloudflare:
            return URL(string: "https://speed.cloudflare.com/__down?bytes=\(bytes)")
        case .ovh:
            let file = bytes <= 2_000_000 ? "1Mb.dat" : "10Mb.dat"
            return URL(string: "https://proof.ovh.net/files/\(file)")
        }
    }

    var uploadURL: URL? {
        switch self {
        case .cloudflare:
            return URL(string: "https://speed.cloudflare.com/__up")
        case .ovh:
            return nil
        }
    }

    func estimatedDownloadBytes(for size: SpeedTestSize) -> Int64 {
        switch self {
        case .cloudflare:
            return size.downloadBytes
        case .ovh:
            return size == .small ? 1_000_000 : 10_000_000
        }
    }

    func estimatedUploadBytes(for size: SpeedTestSize) -> Int64 {
        supportsUpload ? size.uploadBytes : 0
    }

    func estimatedTotalBytes(for size: SpeedTestSize) -> Int64 {
        estimatedDownloadBytes(for: size) + estimatedUploadBytes(for: size)
    }
}

struct SpeedTestResult: Codable, Identifiable, Sendable {
    let id: UUID
    let date: Date
    let kind: Kind
    let megabitsPerSecond: Double
    let bytesTransferred: Int64
    let durationSeconds: Double

    enum Kind: String, Codable, Sendable {
        case download, upload
    }

    init(id: UUID = UUID(), date: Date = Date(), kind: Kind,
         megabitsPerSecond: Double, bytesTransferred: Int64, durationSeconds: Double) {
        self.id = id
        self.date = date
        self.kind = kind
        self.megabitsPerSecond = megabitsPerSecond
        self.bytesTransferred = bytesTransferred
        self.durationSeconds = durationSeconds
    }
}

enum SpeedTestError: Error, LocalizedError, Sendable {
    case invalidResponse
    case cancelled
    case endpointUnsupported
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The speed test server returned an unexpected response."
        case .cancelled: return "Speed test cancelled."
        case .endpointUnsupported: return "This endpoint does not support that test."
        case .network(let error): return error.localizedDescription
        }
    }
}

struct SpeedTestService: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    static func megabitsPerSecond(bytes: Int64, seconds: Double) -> Double {
        guard seconds > 0, bytes > 0 else { return 0 }
        return (Double(bytes) * 8.0) / seconds / 1_000_000.0
    }

    func runDownload(progress: @escaping @Sendable (Double) -> Void) async throws -> SpeedTestResult {
        try await runDownload(endpoint: .cloudflare,
                              bytes: AppConfiguration.downloadTestBytes,
                              progress: progress)
    }

    func runDownload(endpoint: SpeedTestEndpoint, bytes: Int64,
                     progress: @escaping @Sendable (Double) -> Void) async throws -> SpeedTestResult {
        guard let url = endpoint.downloadURL(bytes: bytes) else {
            throw SpeedTestError.invalidResponse
        }
        var request = URLRequest(url: url,
                                 timeoutInterval: AppConfiguration.networkTimeoutSeconds)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        let start = Date()
        do {
            let (downloaded, response) = try await session.data(for: request)
            try Task.checkCancellation()
            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                throw SpeedTestError.invalidResponse
            }
            let received = Int64(downloaded.count)
            progress(1.0)
            let elapsed = Date().timeIntervalSince(start)
            return SpeedTestResult(kind: .download,
                                   megabitsPerSecond: Self.megabitsPerSecond(bytes: received, seconds: elapsed),
                                   bytesTransferred: received,
                                   durationSeconds: elapsed)
        } catch is CancellationError {
            throw SpeedTestError.cancelled
        } catch let error as SpeedTestError {
            throw error
        } catch {
            throw SpeedTestError.network(error)
        }
    }

    func runUpload(progress: @escaping @Sendable (Double) -> Void) async throws -> SpeedTestResult {
        try await runUpload(endpoint: .cloudflare,
                            bytes: AppConfiguration.uploadTestBytes,
                            progress: progress)
    }

    func runUpload(endpoint: SpeedTestEndpoint, bytes: Int64,
                   progress: @escaping @Sendable (Double) -> Void) async throws -> SpeedTestResult {
        guard endpoint.supportsUpload, let url = endpoint.uploadURL else {
            throw SpeedTestError.endpointUnsupported
        }
        var data = Data(count: Int(bytes))
        data.withUnsafeMutableBytes { buffer in
            guard let base = buffer.baseAddress else { return }
            arc4random_buf(base, buffer.count)
        }
        var request = URLRequest(url: url,
                                 timeoutInterval: AppConfiguration.networkTimeoutSeconds)
        request.httpMethod = "POST"
        request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        let start = Date()
        do {
            let (_, response) = try await session.upload(for: request, from: data)
            try Task.checkCancellation()
            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                throw SpeedTestError.invalidResponse
            }
            progress(1.0)
            let elapsed = Date().timeIntervalSince(start)
            return SpeedTestResult(kind: .upload,
                                   megabitsPerSecond: Self.megabitsPerSecond(bytes: Int64(data.count), seconds: elapsed),
                                   bytesTransferred: Int64(data.count),
                                   durationSeconds: elapsed)
        } catch is CancellationError {
            throw SpeedTestError.cancelled
        } catch let error as SpeedTestError {
            throw error
        } catch {
            throw SpeedTestError.network(error)
        }
    }
}

import Foundation

/// Real speed-test measurements only. Never simulated values.
/// Download: 25 MB from Cloudflare. Upload: ~10 MB generated random data.
/// All work is user-initiated and cancellable via Task cancellation.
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
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The speed test server returned an unexpected response."
        case .cancelled: return "Speed test cancelled."
        case .network(let error): return error.localizedDescription
        }
    }
}

struct SpeedTestService: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Mbps from bytes and elapsed seconds. Pure math — unit-tested.
    static func megabitsPerSecond(bytes: Int64, seconds: Double) -> Double {
        guard seconds > 0, bytes > 0 else { return 0 }
        return (Double(bytes) * 8.0) / seconds / 1_000_000.0
    }

    /// Download test. Reports progress (0…1) via the callback. Throws on cancellation.
    func runDownload(progress: @escaping @Sendable (Double) -> Void) async throws -> SpeedTestResult {
        let request = URLRequest(url: AppConfiguration.downloadTestURL,
                                 timeoutInterval: AppConfiguration.networkTimeoutSeconds)
        let start = Date()
        var received: Int64 = 0
        do {
            let (bytes, response) = try await session.bytes(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                throw SpeedTestError.invalidResponse
            }
            let expected = http.expectedContentLength > 0 ? http.expectedContentLength : AppConfiguration.downloadTestBytes
            for try await chunk in bytes {
                try Task.checkCancellation()
                received += Int64(chunk.count)
                if expected > 0 {
                    progress(min(1.0, Double(received) / Double(expected)))
                }
            }
        } catch is CancellationError {
            throw SpeedTestError.cancelled
        } catch let error as SpeedTestError {
            throw error
        } catch {
            throw SpeedTestError.network(error)
        }
        let elapsed = Date().timeIntervalSince(start)
        return SpeedTestResult(kind: .download,
                               megabitsPerSecond: Self.megabitsPerSecond(bytes: received, seconds: elapsed),
                               bytesTransferred: received,
                               durationSeconds: elapsed)
    }

    /// Upload test: POST ~10 MB of generated random data to Cloudflare.
    func runUpload(progress: @escaping @Sendable (Double) -> Void) async throws -> SpeedTestResult {
        var data = Data(count: Int(AppConfiguration.uploadTestBytes))
        data.withUnsafeMutableBytes { buffer in
            guard let base = buffer.baseAddress else { return }
            arc4random_buf(base, buffer.count)
        }
        var request = URLRequest(url: AppConfiguration.uploadTestURL,
                                 timeoutInterval: AppConfiguration.networkTimeoutSeconds)
        request.httpMethod = "POST"
        request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        let start = Date()
        do {
            let (_, response) = try await session.upload(for: request, from: data)
            try Task.checkCancellation()
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                throw SpeedTestError.invalidResponse
            }
        } catch is CancellationError {
            throw SpeedTestError.cancelled
        } catch let error as SpeedTestError {
            throw error
        } catch {
            throw SpeedTestError.network(error)
        }
        progress(1.0)
        let elapsed = Date().timeIntervalSince(start)
        return SpeedTestResult(kind: .upload,
                               megabitsPerSecond: Self.megabitsPerSecond(bytes: AppConfiguration.uploadTestBytes, seconds: elapsed),
                               bytesTransferred: AppConfiguration.uploadTestBytes,
                               durationSeconds: elapsed)
    }
}

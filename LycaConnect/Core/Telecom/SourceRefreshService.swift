import Foundation

struct SourceCheckResult: Sendable, Equatable {
    let url: String
    let lastChecked: Date
    let statusCode: Int?
    let ok: Bool
    let message: String
}

protocol SourceChecking: Sendable {
    func check(url: URL) async -> SourceCheckResult
}

struct URLSessionSourceChecker: SourceChecking {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func check(url: URL) async -> SourceCheckResult {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 10
        request.cachePolicy = .reloadIgnoringLocalCacheData
        do {
            let (_, response) = try await session.data(for: request)
            let code = (response as? HTTPURLResponse)?.statusCode
            let ok = (code ?? 0) >= 200 && (code ?? 0) < 400
            return SourceCheckResult(url: url.absoluteString,
                                     lastChecked: Date(),
                                     statusCode: code,
                                     ok: ok,
                                     message: ok ? "Source reachable" : "Source returned non-success status")
        } catch {
            return SourceCheckResult(url: url.absoluteString,
                                     lastChecked: Date(),
                                     statusCode: nil,
                                     ok: false,
                                     message: "Source check failed: \(error.localizedDescription)")
        }
    }
}

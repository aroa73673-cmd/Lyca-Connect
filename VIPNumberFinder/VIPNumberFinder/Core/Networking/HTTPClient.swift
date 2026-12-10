import Foundation

enum HTTPError: LocalizedError, Equatable, Sendable {
    case invalidResponse
    case status(Int, String)
    case transport(String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The provider returned an invalid response."
        case let .status(code, message): return message.isEmpty ? "HTTP \(code) from provider." : message
        case let .transport(message): return "Network error: \(message)"
        case let .decoding(message): return "Could not read provider data: \(message)"
        }
    }
}

struct HTTPClient: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    static func makeSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 30
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.httpAdditionalHeaders = [
            "User-Agent": "VIPNumberFinder/1.0 (iOS; official-source research client)",
            "Accept-Language": "en-GB,en;q=0.9"
        ]
        return URLSession(configuration: config)
    }

    func get(_ url: URL) async throws -> (Data, HTTPURLResponse) {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 20
        return try await perform(request)
    }

    func postForm(_ url: URL, fields: [String: String]) async throws -> (Data, HTTPURLResponse) {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")
        var components = URLComponents()
        components.queryItems = fields.map { URLQueryItem(name: $0.key, value: $0.value) }
        request.httpBody = components.percentEncodedQuery?.data(using: .utf8)
        return try await perform(request)
    }

    private func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        guard request.url?.scheme?.lowercased() == "https" else {
            throw HTTPError.transport("Refused a non-HTTPS request.")
        }
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw HTTPError.invalidResponse }
            guard (200...299).contains(http.statusCode) else {
                switch http.statusCode {
                case 403: throw HTTPError.status(403, "Provider blocked the request (HTTP 403). Open the official site instead.")
                case 429: throw HTTPError.status(429, "Provider rate-limited the request (HTTP 429). Try again shortly.")
                default: throw HTTPError.status(http.statusCode, "Provider returned HTTP \(http.statusCode).")
                }
            }
            return (data, http)
        } catch let error as HTTPError {
            throw error
        } catch {
            throw HTTPError.transport(error.localizedDescription)
        }
    }

    func checkReachability(of url: URL) async -> SourceCheck {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) VIPNumberFinder/1.0", forHTTPHeaderField: "User-Agent")
        do {
            let (_, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                return SourceCheck(url: url, statusCode: nil, reachable: false, message: "No HTTP response.", checkedAt: Date())
            }
            let code = http.statusCode
            let reachable = (200...399).contains(code)
            let message: String
            if reachable { message = "Reachable (HTTP \(code))." }
            else if code == 403 || code == 429 { message = "Blocked automated checks (HTTP \(code)); open in browser." }
            else { message = "Unreachable (HTTP \(code))." }
            return SourceCheck(url: url, statusCode: code, reachable: reachable, message: message, checkedAt: Date())
        } catch {
            return SourceCheck(url: url, statusCode: nil, reachable: false, message: "Check failed: \(error.localizedDescription)", checkedAt: Date())
        }
    }
}

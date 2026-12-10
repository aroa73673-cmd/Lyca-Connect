import Foundation

struct ShopifySource: NumberSource {
    let id: String
    let name: String
    let baseURL: URL
    let eSIMStatus: ESIMStatus
    let portabilityNote: String
    let sourceNote: String
    let http: HTTPClient

    init(id: String, name: String, baseURL: URL, eSIMStatus: ESIMStatus,
         portabilityNote: String, sourceNote: String, http: HTTPClient = HTTPClient(session: HTTPClient.makeSession())) {
        self.id = id
        self.name = name
        self.baseURL = baseURL
        self.eSIMStatus = eSIMStatus
        self.portabilityNote = portabilityNote
        self.sourceNote = sourceNote
        self.http = http
    }

    struct SuggestResponse: Decodable {
        let resources: Resources

        struct Resources: Decodable { let results: Results }
        struct Results: Decodable { let products: [Product] }
    }

    struct Product: Decodable {
        let title: String
        let price: String
        let url: String
        let available: Bool?
        let vendor: String?
        let type: String?
        let tags: [String]?
        let image: String?
    }

    func search(query: String, limit: Int) async throws -> [NumberOffer] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        guard var components = URLComponents(url: baseURL.appendingPathComponent("search/suggest.json"),
                                             resolvingAgainstBaseURL: false) else {
            throw HTTPError.transport("Invalid source URL.")
        }
        components.queryItems = [
            URLQueryItem(name: "q", value: trimmed),
            URLQueryItem(name: "resources[type]", value: "product"),
            URLQueryItem(name: "resources[limit]", value: String(max(limit, 1)))
        ]
        guard let url = components.url else { throw HTTPError.transport("Invalid search URL.") }
        let (data, _) = try await http.get(url)
        let response: SuggestResponse
        do {
            response = try JSONDecoder().decode(SuggestResponse.self, from: data)
        } catch {
            throw HTTPError.decoding(error.localizedDescription)
        }
        let now = Date()
        return response.resources.results.products.compactMap { product in
            Self.makeOffer(product: product, source: self, fetchedAt: now)
        }
    }

    static func makeOffer(product: Product, source: ShopifySource, fetchedAt: Date) -> NumberOffer? {
        guard !product.title.isEmpty else { return nil }
        let normalized = NumberTools.normalizeUKMobile(product.title)
        let kind: OfferKind = normalized == nil ? .providerProduct : .individualNumber
        let price = Double(product.price)
        let listingURL = URL(string: product.url, relativeTo: source.baseURL)?.absoluteURL
            ?? source.baseURL
        var tags = normalized.map(NumberTools.patternHighlights) ?? []
        if tags.isEmpty, let rawTags = product.tags { tags = Array(rawTags.prefix(3)) }
        let identifier = "\(source.id)|" + (normalized ?? product.url)
        return NumberOffer(
            id: identifier,
            sourceId: source.id,
            sourceName: source.name,
            kind: kind,
            number: normalized,
            title: product.title,
            network: product.vendor?.isEmpty == false ? product.vendor : nil,
            price: price,
            priceDisplay: "£" + product.price,
            isAvailable: product.available ?? false,
            eSIMStatus: source.eSIMStatus,
            voiceAndSMS: true,
            portabilityNote: source.portabilityNote,
            listingURL: listingURL,
            fetchedAt: fetchedAt,
            patternTags: tags,
            sourceNote: source.sourceNote
        )
    }
}

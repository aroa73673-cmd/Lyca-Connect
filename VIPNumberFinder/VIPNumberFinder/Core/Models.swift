import Foundation

enum OfferKind: String, Codable, Hashable, Sendable {
    case individualNumber
    case providerProduct
}

enum ESIMStatus: String, Codable, Hashable, Sendable {
    case advertisedByProvider = "eSIM advertised by provider"
    case checkWithProvider = "Check eSIM with provider"
    case physicalSIMReported = "Physical SIM reported by provider"
}

struct NumberOffer: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let sourceId: String
    let sourceName: String
    let kind: OfferKind
    let number: String?
    let title: String
    let network: String?
    let price: Double?
    let priceDisplay: String
    let isAvailable: Bool
    let eSIMStatus: ESIMStatus
    let voiceAndSMS: Bool
    let portabilityNote: String
    let listingURL: URL
    let fetchedAt: Date
    let patternTags: [String]
    let sourceNote: String?

    var displayTitle: String {
        if let number { return NumberTools.displayUKMobile(number) }
        return title
    }

    var shareableNumber: String? {
        guard let number else { return nil }
        return NumberTools.e164UKMobile(number)
    }
}

struct SearchFilters: Equatable, Sendable {
    var availableOnly: Bool = true
    var priceLimitEnabled: Bool = false
    var maxPrice: Double = 2500
    var eSIMAdvertisedOnly: Bool = false
    var enabledSourceIds: Set<String> = []

    func matches(_ offer: NumberOffer) -> Bool {
        if availableOnly && !offer.isAvailable { return false }
        if eSIMAdvertisedOnly && offer.eSIMStatus != .advertisedByProvider { return false }
        if priceLimitEnabled, let price = offer.price, price > maxPrice { return false }
        if !enabledSourceIds.isEmpty && !enabledSourceIds.contains(offer.sourceId) { return false }
        return true
    }
}

enum OfferSort: String, CaseIterable, Identifiable, Sendable {
    case priceLowHigh = "Price: low to high"
    case priceHighLow = "Price: high to low"
    case newest = "Newest fetch"

    var id: String { rawValue }
}

struct SourceRun: Identifiable, Sendable {
    var id: String { sourceId }
    let sourceId: String
    let sourceName: String
    let offers: [NumberOffer]
    let errorMessage: String?
    let fetchedAt: Date
    let duration: TimeInterval
}

struct ProviderRecord: Identifiable, Sendable {
    let id: String
    let name: String
    let tagline: String
    let liveInApp: Bool
    let website: URL
    let inventoryURL: URL?
    let networkNote: String
    let esimNote: String
    let portingNote: String
    let evidenceNote: String
    let verifiedOn: String
}

struct SourceCheck: Identifiable, Sendable {
    var id: String { url.absoluteString }
    let url: URL
    let statusCode: Int?
    let reachable: Bool
    let message: String
    let checkedAt: Date
}

struct SavedOffer: Identifiable, Codable, Hashable, Sendable {
    let offer: NumberOffer
    let savedAt: Date
    var id: String { offer.id }
}

struct SearchHistoryEntry: Identifiable, Codable, Hashable, Sendable {
    let query: String
    let searchedAt: Date
    var id: String { query }
}

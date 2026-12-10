import Combine
import Foundation

@MainActor
final class NumberOfferRepository: ObservableObject {
    typealias Discover = @Sendable (String, Date) async throws -> DiscoveryReport

    @Published private(set) var qualifyingOffers: [ZeroCostOffer] = []
    @Published private(set) var evidence: [ProviderEvidence] = []
    @Published private(set) var isRefreshing = false
    @Published private(set) var hasLoaded = false
    @Published private(set) var lastUpdated: Date?
    @Published private(set) var errorMessage: String?

    private let engine: ZeroCostEligibilityEngine
    private let discover: Discover

    init(
        discovery: NumberDiscoveryService = NumberDiscoveryService(),
        engine: ZeroCostEligibilityEngine = ZeroCostEligibilityEngine()
    ) {
        self.engine = engine
        self.discover = { query, now in
            await discovery.discover(query: query, now: now)
        }
    }

    init(
        engine: ZeroCostEligibilityEngine = ZeroCostEligibilityEngine(),
        discover: @escaping Discover
    ) {
        self.engine = engine
        self.discover = discover
    }

    var providerCount: Int { evidence.count }
    var qualifyingCount: Int { qualifyingOffers.count }

    var rejectedCount: Int {
        evidence.filter { $0.status == .rejected }.count
    }

    var conditionalCount: Int {
        evidence.filter { $0.status == .conditional || $0.status == .unverified }.count
    }

    func refresh(query: String = "", now: Date = Date()) async {
        if isRefreshing { return }
        isRefreshing = true
        defer {
            isRefreshing = false
            hasLoaded = true
        }
        do {
            let report = try await discover(query, now)
            let qualified = report.candidates.filter { offer in
                offer.status == .verifiedFree && engine.isQualifying(offer, now: now)
            }
            var seen = Set<String>()
            qualifyingOffers = qualified
                .filter { seen.insert($0.id).inserted }
                .sorted { $0.verifiedAt > $1.verifiedAt }
            evidence = report.evidence
            lastUpdated = report.generatedAt
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

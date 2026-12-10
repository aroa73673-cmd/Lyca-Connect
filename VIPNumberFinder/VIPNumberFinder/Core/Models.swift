import Foundation

enum VerificationStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case verifiedFree
    case conditional
    case unverified
    case expired
    case rejected

    var id: String { rawValue }

    var title: String {
        switch self {
        case .verifiedFree: return "Verified Free"
        case .conditional: return "Conditional"
        case .unverified: return "Unverified"
        case .expired: return "Expired"
        case .rejected: return "Rejected"
        }
    }

    var explanation: String {
        switch self {
        case .verifiedFree: return "Total cost is confirmed as zero with current official evidence."
        case .conditional: return "Free only when extra eligibility conditions are met."
        case .unverified: return "Insufficient or conflicting evidence."
        case .expired: return "Evidence is older than the freshness window."
        case .rejected: return "Official terms require payment or another exclusion applies."
        }
    }

    var isQualifying: Bool { self == .verifiedFree }
}

struct ProviderEvidence: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let provider: String
    let network: String
    let offerSummary: String
    let status: VerificationStatus
    let decisionReason: String
    let evidenceQuote: String
    let officialURLs: [URL]
    let checkedOn: Date
    let requiresPaymentToActivate: Bool
    let requiresTopUpOrPlan: Bool
    let requiresCardDetails: Bool
    let trialOnly: Bool
    let eligibilityRestricted: Bool
    let publicOrSharedNumber: Bool
    let voipOrTemporary: Bool

    func isFresh(now: Date = Date()) -> Bool {
        now.timeIntervalSince(checkedOn) <= ZeroCostEligibilityEngine.freshnessWindow
    }

    func withStatus(_ newStatus: VerificationStatus, reason: String? = nil) -> ProviderEvidence {
        ProviderEvidence(
            id: id,
            provider: provider,
            network: network,
            offerSummary: offerSummary,
            status: newStatus,
            decisionReason: reason ?? decisionReason,
            evidenceQuote: evidenceQuote,
            officialURLs: officialURLs,
            checkedOn: checkedOn,
            requiresPaymentToActivate: requiresPaymentToActivate,
            requiresTopUpOrPlan: requiresTopUpOrPlan,
            requiresCardDetails: requiresCardDetails,
            trialOnly: trialOnly,
            eligibilityRestricted: eligibilityRestricted,
            publicOrSharedNumber: publicOrSharedNumber,
            voipOrTemporary: voipOrTemporary
        )
    }
}

struct ZeroCostOffer: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let nationalNumber: String?
    let provider: String
    let network: String
    let status: VerificationStatus
    let totalCostIsZero: Bool
    let requiresTopUpOrPlan: Bool
    let requiresCardDetails: Bool
    let trialOnly: Bool
    let publicOrSharedNumber: Bool
    let voipOrTemporary: Bool
    let verifiedAt: Date
    let evidenceURLs: [URL]
    let notes: String

    var displayNumber: String? {
        nationalNumber.map(NumberTools.displayUKMobile)
    }

    var shareableNumber: String? {
        nationalNumber.flatMap(NumberTools.e164UKMobile)
    }
}

enum EligibilityDecision: Equatable, Sendable {
    case qualified
    case conditional(String)
    case unverified(String)
    case expired(String)
    case rejected(String)

    var status: VerificationStatus {
        switch self {
        case .qualified: return .verifiedFree
        case .conditional: return .conditional
        case .unverified: return .unverified
        case .expired: return .expired
        case .rejected: return .rejected
        }
    }

    var isQualified: Bool {
        if case .qualified = self { return true }
        return false
    }

    var reason: String? {
        switch self {
        case .qualified: return nil
        case let .conditional(reason), let .unverified(reason), let .expired(reason), let .rejected(reason):
            return reason
        }
    }
}

struct NumberPatternTemplate: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let maskedExample: String
    let explanation: String
    let keywords: [String]

    static let exampleLabel = "Pattern example — not an available number."
}

struct DiscoveryReport: Sendable {
    let query: String
    let evidence: [ProviderEvidence]
    let candidates: [ZeroCostOffer]
    let generatedAt: Date
}

struct ProviderVerificationResult: Identifiable, Hashable, Sendable {
    let id: String
    let evidence: ProviderEvidence
    let verifiedAt: Date
}

struct SavedNumber: Identifiable, Codable, Hashable, Sendable {
    let offer: ZeroCostOffer
    let savedAt: Date
    var id: String { offer.id }
}

struct SearchHistoryEntry: Identifiable, Codable, Hashable, Sendable {
    let query: String
    let searchedAt: Date
    var id: String { query }
}

struct LycaHandoffStep: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let detail: String
}

struct GuideSection: Identifiable, Hashable, Sendable {
    let id: String
    let heading: String
    let body: String
}

struct Guide: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let systemImage: String
    let sections: [GuideSection]
    let showsLycaHandoff: Bool
}

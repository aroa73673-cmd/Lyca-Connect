import Foundation

struct ZeroCostEligibilityEngine: Sendable {
    static let freshnessWindow: TimeInterval = 30 * 24 * 60 * 60

    init() {}

    func decision(for offer: ZeroCostOffer, now: Date = Date()) -> EligibilityDecision {
        if offer.publicOrSharedNumber {
            return .rejected("Public or shared numbers never qualify.")
        }
        if offer.voipOrTemporary {
            return .rejected("Temporary, recycled or VoIP numbers are excluded.")
        }
        if offer.trialOnly {
            return .rejected("Trial-only offers do not provide a permanent zero-cost number.")
        }
        if offer.requiresCardDetails {
            return .rejected("A card requirement means the offer is not unconditional zero-cost.")
        }
        if offer.requiresTopUpOrPlan {
            return .rejected("A top-up or paid plan is required to activate or keep the number.")
        }
        guard offer.totalCostIsZero else {
            return .rejected("The provider does not confirm a zero total cost.")
        }

        switch offer.status {
        case .rejected:
            return .rejected("Provider evidence marks this offer as rejected.")
        case .conditional:
            return .conditional("Free only when eligibility conditions are met.")
        case .unverified:
            return .unverified("Availability or zero-cost terms are not verified.")
        case .expired:
            return .expired("The evidence has expired.")
        case .verifiedFree:
            break
        }

        guard offer.nationalNumber != nil else {
            return .unverified("No specific number has been verified.")
        }
        guard !offer.evidenceURLs.isEmpty else {
            return .unverified("No official evidence link is attached.")
        }
        guard offer.verifiedAt <= now.addingTimeInterval(60) else {
            return .unverified("The verification date is not current.")
        }
        guard now.timeIntervalSince(offer.verifiedAt) <= Self.freshnessWindow else {
            return .expired("Evidence is older than 30 days.")
        }
        return .qualified
    }

    func isQualifying(_ offer: ZeroCostOffer, now: Date = Date()) -> Bool {
        decision(for: offer, now: now).isQualified
    }

    func status(for offer: ZeroCostOffer, now: Date = Date()) -> VerificationStatus {
        decision(for: offer, now: now).status
    }
}

import Foundation

struct ProviderEvidenceRepository: Sendable {
    static let shared = ProviderEvidenceRepository()

    let register: [ProviderEvidence]

    init(register: [ProviderEvidence] = ProviderEvidenceRepository.defaultRegister) {
        self.register = register
    }

    func currentEvidence(now: Date = Date()) -> [ProviderEvidence] {
        register.map { evidence in
            switch evidence.status {
            case .verifiedFree, .conditional, .unverified:
                if !evidence.isFresh(now: now) {
                    return evidence.withStatus(.expired, reason: "Evidence is older than 30 days and must be re-checked.")
                }
                return evidence
            case .expired, .rejected:
                return evidence
            }
        }
    }

    var candidateOffers: [ZeroCostOffer] { [] }

    static func checkedDate() -> Date {
        utcDate(year: 2026, month: 12, day: 10)
    }

    static func utcDate(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.calendar = Calendar(identifier: .gregorian)
        components.timeZone = TimeZone(secondsFromGMT: 0)
        components.year = year
        components.month = month
        components.day = day
        return components.date ?? .distantPast
    }

    static let defaultRegister: [ProviderEvidence] = [
        ProviderEvidence(
            id: "giffgaff",
            provider: "giffgaff",
            network: "giffgaff (O2 network)",
            offerSummary: "Free SIM advertised, but the activation flow requires a paid plan before the number can be used.",
            status: .rejected,
            decisionReason: "Activation requires choosing a plan and paying. The SIM alone is not a usable zero-cost number.",
            evidenceQuote: "The activation flow asks the customer to choose a plan and pay before the SIM is activated.",
            officialURLs: [
                URL(string: "https://www.giffgaff.com/activate")!,
                URL(string: "https://www.giffgaff.com/sim-only-deals")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "vodafone",
            provider: "Vodafone",
            network: "Vodafone",
            offerSummary: "Free SIM available, but activation needs a minimum top-up or a paid bundle.",
            status: .rejected,
            decisionReason: "The number is not activated without a top-up or bundle payment.",
            evidenceQuote: "Vodafone's activation guidance requires a minimum top-up or a Big Value Bundle before use.",
            officialURLs: [
                URL(string: "https://www.vodafone.co.uk/sim-only/pay-as-you-go")!,
                URL(string: "https://www.vodafone.co.uk/help")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "ee",
            provider: "EE",
            network: "EE",
            offerSummary: "Free PAYG SIM ordered online, but a top-up is required to use the number.",
            status: .rejected,
            decisionReason: "EE states that a top-up is needed to cover the chosen plan before the number can be used.",
            evidenceQuote: "To use your number, you will need to top up to cover the balance of your chosen plan.",
            officialURLs: [
                URL(string: "https://ee.co.uk/mobile/free-sim")!,
                URL(string: "https://ee.co.uk/help/mobile/getting-started/sim/set-up-my-new-sim")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "o2",
            provider: "O2",
            network: "O2",
            offerSummary: "Free SIM to order, but new Pay As You Go customers must top up to activate it.",
            status: .rejected,
            decisionReason: "Top-up is part of activation for a new Pay As You Go SIM.",
            evidenceQuote: "New Pay As You Go customers need to put the SIM in a device and then top up to activate it.",
            officialURLs: [
                URL(string: "https://www.o2.co.uk/help/phones-and-devices/sims-and-numbers/activating-your-sim")!,
                URL(string: "https://www.o2.co.uk/shop/sim-cards/pay-as-you-go")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "three",
            provider: "Three",
            network: "Three",
            offerSummary: "A free SIM cannot be ordered on its own; a paid Data Pack is required.",
            status: .rejected,
            decisionReason: "Three sells the SIM only as part of a paid Data Pack order.",
            evidenceQuote: "You cannot order a free Pay As You Go SIM on its own; you need to choose and pay for a Data Pack.",
            officialURLs: [
                URL(string: "https://www.three.co.uk/pay-as-you-go/free-sim")!,
                URL(string: "https://www.three.co.uk/pay-as-you-go/sim-with-data-pack")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "lyca",
            provider: "Lyca Mobile",
            network: "Lyca Mobile",
            offerSummary: "Free SIM included with a bundle plan; prepaid credit or a plan is required for service.",
            status: .rejected,
            decisionReason: "The number is tied to a prepaid plan or top-up. Free trial plans also require payment details and auto-renewal.",
            evidenceQuote: "Lyca includes a free SIM when a bundle is purchased and requires prepaid credit before services are used.",
            officialURLs: [
                URL(string: "https://www.lycamobile.co.uk/en/how-to-order/how-can-i-order-sim-online")!,
                URL(string: "https://www.lycamobile.co.uk/en/termscondition")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "lebara",
            provider: "Lebara",
            network: "Lebara (Vodafone network)",
            offerSummary: "Free SIM available, but a plan or positive top-up credit is required to use it.",
            status: .rejected,
            decisionReason: "Lebara's terms require a plan or positive credit balance to use the services.",
            evidenceQuote: "Use the SIM with a plan or a top-up; Lebara's terms require a positive credit balance to use the service.",
            officialURLs: [
                URL(string: "https://www.lebara.co.uk/en/free-sim.html")!,
                URL(string: "https://www.lebara.co.uk/en/terms-and-conditions.html")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "smarty",
            provider: "SMARTY",
            network: "SMARTY (Three network)",
            offerSummary: "SIM is included free with a paid rolling monthly plan.",
            status: .rejected,
            decisionReason: "The SIM is free only when a monthly plan is purchased.",
            evidenceQuote: "The SIM itself costs nothing; every plan includes a free SIM and you pay for the plan you choose.",
            officialURLs: [
                URL(string: "https://smarty.co.uk/free-sim")!,
                URL(string: "https://smarty.co.uk/all-plans")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: true,
            requiresTopUpOrPlan: true,
            requiresCardDetails: true,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        ),
        ProviderEvidence(
            id: "national-databank",
            provider: "National Databank",
            network: "O2, Vodafone and Three via Good Things Foundation",
            offerSummary: "Free data SIM for eligible low-income households through participating community hubs.",
            status: .conditional,
            decisionReason: "Eligibility is restricted and distribution is through participating hubs, so it is not a general zero-cost number offer.",
            evidenceQuote: "Free SIMs are available to eligible low-income households through participating Digital Inclusion Hubs.",
            officialURLs: [
                URL(string: "https://www.goodthingsfoundation.org/find-support/mobile-sim-card-guidance")!
            ],
            checkedOn: checkedDate(),
            requiresPaymentToActivate: false,
            requiresTopUpOrPlan: false,
            requiresCardDetails: false,
            trialOnly: false,
            eligibilityRestricted: true,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        )
    ]
}

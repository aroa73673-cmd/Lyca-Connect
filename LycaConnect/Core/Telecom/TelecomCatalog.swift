import Foundation

enum TelecomOfferKind: String, Codable, CaseIterable, Sendable {
    case free = "Free"
    case freeWithConditions = "Free With Conditions"
    case paid = "Paid"
}

enum TelecomSmsCategory: String, Codable, CaseIterable, Sendable {
    case publicShared = "Public / Shared"
    case privateDedicated = "Private / Dedicated"
    case temporary = "Temporary"
    case carrierIssued = "Carrier-Issued"
    case unverified = "Unverified"
}

struct TelecomSmsProvider: Identifiable, Sendable {
    let id: String
    let name: String
    let category: TelecomSmsCategory
    let zeroCost: Bool
    let description: String
    let activationNotes: String
    let officialUrl: String?
    let supportsPublic: Bool
    let supportsPrivate: Bool
    let supportsCalls: Bool
    let supportsSms: Bool
    let policy: String

    init(id: String, name: String, category: TelecomSmsCategory, zeroCost: Bool,
         description: String, activationNotes: String, officialUrl: String?,
         supportsPublic: Bool, supportsPrivate: Bool, supportsCalls: Bool, supportsSms: Bool,
         policy: String) {
        self.id = id
        self.name = name
        self.category = category
        self.zeroCost = zeroCost
        self.description = description
        self.activationNotes = activationNotes
        self.officialUrl = officialUrl
        self.supportsPublic = supportsPublic
        self.supportsPrivate = supportsPrivate
        self.supportsCalls = supportsCalls
        self.supportsSms = supportsSms
        self.policy = policy
    }
}

struct TelecomEsimOffer: Identifiable, Sendable {
    let id: String
    let provider: String
    let name: String
    let kind: TelecomOfferKind
    let isDataOnly: Bool
    let dataAllowance: String
    let validityDays: Int?
    let includesCallsAndSms: Bool
    let includesPhoneNumber: Bool
    let eligibilityNote: String
    let activationUrl: String
    let activationNotes: String
    let iosHandoffSupported: Bool
    let requiresNewCustomer: Bool

    init(id: String, provider: String, name: String, kind: TelecomOfferKind, isDataOnly: Bool,
         dataAllowance: String, validityDays: Int?, includesCallsAndSms: Bool, includesPhoneNumber: Bool,
         eligibilityNote: String, activationUrl: String, activationNotes: String, iosHandoffSupported: Bool,
         requiresNewCustomer: Bool) {
        self.id = id
        self.provider = provider
        self.name = name
        self.kind = kind
        self.isDataOnly = isDataOnly
        self.dataAllowance = dataAllowance
        self.validityDays = validityDays
        self.includesCallsAndSms = includesCallsAndSms
        self.includesPhoneNumber = includesPhoneNumber
        self.eligibilityNote = eligibilityNote
        self.activationUrl = activationUrl
        self.activationNotes = activationNotes
        self.iosHandoffSupported = iosHandoffSupported
        self.requiresNewCustomer = requiresNewCustomer
    }
}

enum TelecomCatalog {
    static let ukCountryCode = "+44"

    static let smsProviders: [TelecomSmsProvider] = [
        TelecomSmsProvider(
            id: "asms-free-uk",
            name: "ASMS — Free UK numbers",
            category: .publicShared,
            zeroCost: true,
            description: "Free UK mobile numbers (+44) that receive SMS in real time. Shared public inbox; no signup, no card, no registration required.",
            activationNotes: "Pick a free UK number from the ASMS UK listing, use it to receive a verification code, and read the message on the number page. Messages on shared numbers are cleared periodically.",
            officialUrl: "https://asms.ai/united-kingdom",
            supportsPublic: true,
            supportsPrivate: false,
            supportsCalls: false,
            supportsSms: true,
            policy: "Public/shared inbox. Not for banking, financial services, government, sensitive accounts or password recovery."
        )
    ]

    static let eSIMOffers: [TelecomEsimOffer] = [
        TelecomEsimOffer(
            id: "fuse-free-trial",
            provider: "Fuse Mobile",
            name: "Fuse Mobile — Free Trial (multi-network)",
            kind: .free,
            isDataOnly: true,
            dataAllowance: "Multi-network data (EE, Three, Vodafone, O2)",
            validityDays: 7,
            includesCallsAndSms: false,
            includesPhoneNumber: false,
            eligibilityNote: "Free trial; no charge during trial; cancel any time before day 7 and pay nothing.",
            activationUrl: "https://www.fusemobile.co.uk/free-trial",
            activationNotes: "Check eSIM capability (iPhone XS or newer), sign up for the free trial, receive QR by email, install via iOS eSIM flow.",
            iosHandoffSupported: true,
            requiresNewCustomer: false
        ),
        TelecomEsimOffer(
            id: "vodafone-uk-trial",
            provider: "Vodafone UK",
            name: "Vodafone UK — Network Trial",
            kind: .freeWithConditions,
            isDataOnly: false,
            dataAllowance: "50GB UK data, 500 minutes, 500 texts",
            validityDays: 7,
            includesCallsAndSms: true,
            includesPhoneNumber: true,
            eligibilityNote: "Free trial for new UK mobile customers only; UK resident with UK billing address; device eSIM-enabled and located in UK at order; must activate within 7 days of order completion.",
            activationUrl: "https://www.vodafone.co.uk/sim-only/esim",
            activationNotes: "Order the free Pay-as-you-go Plus eSIM trial via My Vodafone or the web; install the eSIM on an eSIM-capable iPhone located in the UK; one trial per customer/device.",
            iosHandoffSupported: true,
            requiresNewCustomer: true
        ),
        TelecomEsimOffer(
            id: "cosim-free-uk",
            provider: "co:sim",
            name: "co:sim — Free eSIM for UK",
            kind: .free,
            isDataOnly: true,
            dataAllowance: "1GB data",
            validityDays: 7,
            includesCallsAndSms: false,
            includesPhoneNumber: false,
            eligibilityNote: "Free for new users; payment card verified at checkout but never charged; one per person.",
            activationUrl: "https://cosim.io/en/blog/free-esim-for-uk",
            activationNotes: "Claim the free eSIM, install via QR, data-only.",
            iosHandoffSupported: true,
            requiresNewCustomer: true
        ),
        TelecomEsimOffer(
            id: "bitrefill-free-uk",
            provider: "Bitrefill",
            name: "Bitrefill — UK Free eSIM Trial",
            kind: .free,
            isDataOnly: true,
            dataAllowance: "1GB data",
            validityDays: 7,
            includesCallsAndSms: false,
            includesPhoneNumber: false,
            eligibilityNote: "Free trial; no card needed; no hidden fees; multi-network (Three, O2, Vodafone UK).",
            activationUrl: "https://www.bitrefill.com/esims/free-esim-united-kingdom",
            activationNotes: "Claim free trial eSIM, install via QR, data-only.",
            iosHandoffSupported: true,
            requiresNewCustomer: true
        ),
        TelecomEsimOffer(
            id: "iqtravel-free-uk",
            provider: "IQ Travel",
            name: "IQ Travel — Free eSIM Trial",
            kind: .free,
            isDataOnly: true,
            dataAllowance: "500MB data across Europe (incl. UK)",
            validityDays: 2,
            includesCallsAndSms: false,
            includesPhoneNumber: false,
            eligibilityNote: "Free trial; no card; no auto-renew; data-only; delivered by email.",
            activationUrl: "https://www.iqtravel.net/en-gb/free-trial",
            activationNotes: "Sign up, receive eSIM by email, install via QR; data-only.",
            iosHandoffSupported: true,
            requiresNewCustomer: false
        ),
        TelecomEsimOffer(
            id: "nomad-free-uk",
            provider: "Nomad",
            name: "Nomad — Free eSIM Trial",
            kind: .free,
            isDataOnly: true,
            dataAllowance: "1GB data",
            validityDays: 3,
            includesCallsAndSms: false,
            includesPhoneNumber: false,
            eligibilityNote: "Free for new users; no card; 80 destinations incl. UK; hotspot supported.",
            activationUrl: "https://cheapsimcard.com/nomad/",
            activationNotes: "Redeem trial in Nomad app/site; install via QR; data-only.",
            iosHandoffSupported: true,
            requiresNewCustomer: true
        ),
        TelecomEsimOffer(
            id: "stayconnected-free-uk",
            provider: "StayConnected365",
            name: "StayConnected365 — Free Trial",
            kind: .free,
            isDataOnly: true,
            dataAllowance: "500MB data",
            validityDays: 7,
            includesCallsAndSms: false,
            includesPhoneNumber: false,
            eligibilityNote: "Free trial; no card; no auto-renew; data-only; limited availability.",
            activationUrl: "https://stayconnected365.com/free-trial",
            activationNotes: "Claim trial in app; install via QR; data-only.",
            iosHandoffSupported: true,
            requiresNewCustomer: false
        ),
        TelecomEsimOffer(
            id: "99esim-free-uk",
            provider: "99 eSIM",
            name: "99 eSIM — Free eSIM for UK",
            kind: .free,
            isDataOnly: true,
            dataAllowance: "3GB data",
            validityDays: 3,
            includesCallsAndSms: false,
            includesPhoneNumber: false,
            eligibilityNote: "Free for new users; credit card for identity verification only, never charged; data-only.",
            activationUrl: "https://www.99esim.com/free-esim/united-kingdom",
            activationNotes: "Claim free eSIM; install via QR; data-only.",
            iosHandoffSupported: true,
            requiresNewCustomer: true
        )
    ]

    static var zeroCostOffers: [TelecomEsimOffer] {
        eSIMOffers.filter { $0.kind == .free || $0.kind == .freeWithConditions }
    }

    static func classificationLabel(for kind: TelecomOfferKind) -> String {
        kind.rawValue
    }
}

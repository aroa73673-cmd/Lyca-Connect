import Foundation

enum CandidateStatus: String, Codable, CaseIterable, Sendable {
    case verifiedAvailable = "Verified Available"
    case potentialCandidate = "Potential Candidate"
    case numberRangeOnly = "Number Range Only"
    case paid = "Paid"
    case temporary = "Temporary"
    case sharedPublic = "Shared / Public"
    case unverified = "Unverified"
}

struct TelecomProvider: Identifiable, Sendable, Codable {
    let id: String
    let name: String
    let zeroCost: Bool
    let eSIMSupport: Bool
    let smsSupport: Bool
    let otpSuitability: String
    let privateDedicated: Bool
    let freeActivation: Bool
    let activationCost: String
    let validityNote: String
    let sourceUrl: String
    let lastCheckedDate: Date

    init(id: String, name: String, zeroCost: Bool, eSIMSupport: Bool, smsSupport: Bool,
         otpSuitability: String, privateDedicated: Bool, freeActivation: Bool, activationCost: String,
         validityNote: String, sourceUrl: String, lastCheckedDate: Date) {
        self.id = id
        self.name = name
        self.zeroCost = zeroCost
        self.eSIMSupport = eSIMSupport
        self.smsSupport = smsSupport
        self.otpSuitability = otpSuitability
        self.privateDedicated = privateDedicated
        self.freeActivation = freeActivation
        self.activationCost = activationCost
        self.validityNote = validityNote
        self.sourceUrl = sourceUrl
        self.lastCheckedDate = lastCheckedDate
    }
}

struct VIPNumberCandidate: Identifiable, Sendable, Codable {
    let id: UUID
    let pattern: String
    let status: CandidateStatus
    let providerId: String?
    let zeroCost: Bool
    let privateDedicated: Bool?
    let eSIMCompatible: Bool?
    let smsSupport: Bool?
    let otpSupport: Bool?
    let sourceUrl: String?
    let lastCheckedDate: Date?
    let note: String?

    init(id: UUID, pattern: String, status: CandidateStatus, providerId: String?, zeroCost: Bool,
         privateDedicated: Bool?, eSIMCompatible: Bool?, smsSupport: Bool?, otpSupport: Bool?,
         sourceUrl: String?, lastCheckedDate: Date?, note: String?) {
        self.id = id
        self.pattern = pattern
        self.status = status
        self.providerId = providerId
        self.zeroCost = zeroCost
        self.privateDedicated = privateDedicated
        self.eSIMCompatible = eSIMCompatible
        self.smsSupport = smsSupport
        self.otpSupport = otpSupport
        self.sourceUrl = sourceUrl
        self.lastCheckedDate = lastCheckedDate
        self.note = note
    }
}

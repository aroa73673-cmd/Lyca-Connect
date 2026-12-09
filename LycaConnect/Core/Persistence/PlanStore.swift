import Foundation

enum TetheringPolicy: String, Codable, CaseIterable, Identifiable, Sendable {
    case included
    case restricted
    case unknown

    var id: String { rawValue }

    var title: String {
        switch self {
        case .included: return "Tethering included"
        case .restricted: return "Tethering restricted or limited"
        case .unknown: return "Not sure"
        }
    }

    var explanation: String {
        switch self {
        case .included:
            return "You noted that your plan allows Personal Hotspot. Confirm the current terms with Lyca before using a lot of data."
        case .restricted:
            return "You noted that your plan restricts or limits tethering. Hotspot use may be blocked or charged separately. Check your plan terms with Lyca."
        case .unknown:
            return "This app cannot read your Lyca contract or tethering allowance. Check your plan terms or contact Lyca support."
        }
    }
}

struct PlanProfile: Codable, Sendable {
    var planName: String
    var contractStartDate: Date
    var contractMonths: Int
    var unlimitedData: Bool
    var tetheringPolicy: TetheringPolicy
    var renewalReminders: Bool
    var notes: String

    static func defaultProfile(now: Date = Date()) -> PlanProfile {
        PlanProfile(planName: "Lyca Mobile — 24 Month Plan",
                    contractStartDate: now,
                    contractMonths: 24,
                    unlimitedData: true,
                    tetheringPolicy: .unknown,
                    renewalReminders: false,
                    notes: "")
    }
}

struct BillingCycle: Identifiable, Hashable, Sendable {
    let index: Int
    let start: Date
    let end: Date

    var id: Int { index }
}

@MainActor
final class PlanStore: ObservableObject {
    static let shared = PlanStore()

    @Published private(set) var profile: PlanProfile = .defaultProfile()

    private let fileName = "plan-profile.json"

    private var fileURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(fileName)
    }

    init() { load() }

    func load() {
        if let url = fileURL, let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(PlanProfile.self, from: data) {
            profile = decoded
            return
        }
        var migrated = PlanProfile.defaultProfile()
        let legacy = ProfileStore.shared.profile
        migrated.planName = legacy.planName
        if let start = legacy.contractStartDate {
            migrated.contractStartDate = start
        }
        migrated.notes = legacy.notes
        profile = migrated
    }

    func save(_ profile: PlanProfile) {
        self.profile = profile
        guard let url = fileURL else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(profile) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func delete() {
        profile = .defaultProfile()
        if let url = fileURL { try? FileManager.default.removeItem(at: url) }
    }

    var cycles: [BillingCycle] {
        Self.cycles(for: profile)
    }

    var currentCycle: BillingCycle? {
        Self.cycle(containing: Date(), profile: profile)
    }

    static func cycles(for profile: PlanProfile, calendar: Calendar = .current) -> [BillingCycle] {
        guard profile.contractMonths > 0 else { return [] }
        return (0..<profile.contractMonths).compactMap { index in
            guard let start = calendar.date(byAdding: .month, value: index, to: profile.contractStartDate),
                  let nextStart = calendar.date(byAdding: .month, value: index + 1, to: profile.contractStartDate),
                  let end = calendar.date(byAdding: .day, value: -1, to: nextStart) else {
                return nil
            }
            return BillingCycle(index: index, start: start, end: end)
        }
    }

    static func cycle(containing date: Date, profile: PlanProfile,
                      calendar: Calendar = .current) -> BillingCycle? {
        cycles(for: profile, calendar: calendar).first { date >= $0.start && date <= $0.end }
    }

    static func nextCycleStart(profile: PlanProfile, now: Date = Date(),
                               calendar: Calendar = .current) -> Date? {
        cycles(for: profile, calendar: calendar).first { $0.start > now }?.start
    }
}

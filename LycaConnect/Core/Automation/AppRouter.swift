import Foundation

enum DeepLink {
    static let pendingRouteKey = "pendingRoute"
    static let scheme = "lycaconnect"
}

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case home
    case hotspot
    case analytics
    case lab
    case more

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .hotspot: return "Hotspot"
        case .analytics: return "Analytics"
        case .lab: return "Lab"
        case .more: return "More"
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .hotspot: return "personalhotspot"
        case .analytics: return "chart.bar.fill"
        case .lab: return "flask.fill"
        case .more: return "ellipsis.circle.fill"
        }
    }
}

enum MoreRoute: String, Hashable, CaseIterable {
    case tools
    case networkIntelligence
    case advisor
    case plan
    case multiDevice
    case automation
    case security
    case simProfile
    case help
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var selectedTab: AppTab = .home
    @Published var morePath: [MoreRoute] = []

    func handle(url: URL) {
        let raw = url.host ?? url.pathComponents.dropFirst().first ?? ""
        open(route: raw)
    }

    func open(route raw: String) {
        switch raw.lowercased() {
        case "home":
            selectedTab = .home
        case "hotspot", "hotspot-assistant":
            selectedTab = .hotspot
        case "analytics":
            selectedTab = .analytics
        case "lab", "speed-test":
            selectedTab = .lab
        case "tools":
            selectedTab = .more
            morePath = [.tools]
        case "advisor", "network-advisor":
            selectedTab = .more
            morePath = [.advisor]
        case "plan", "plan-assistant":
            selectedTab = .more
            morePath = [.plan]
        case "multi-device", "multi-device-setup":
            selectedTab = .more
            morePath = [.multiDevice]
        case "automation", "shortcuts":
            selectedTab = .more
            morePath = [.automation]
        case "security":
            selectedTab = .more
            morePath = [.security]
        case "history", "network-history", "network-intelligence":
            selectedTab = .more
            morePath = [.networkIntelligence]
        case "more":
            selectedTab = .more
        default:
            selectedTab = .more
        }
    }

    func consumePendingRoute() {
        let defaults = UserDefaults.standard
        guard let raw = defaults.string(forKey: DeepLink.pendingRouteKey), !raw.isEmpty else { return }
        defaults.removeObject(forKey: DeepLink.pendingRouteKey)
        open(route: raw)
    }

    static func schedule(route: String) {
        UserDefaults.standard.set(route, forKey: DeepLink.pendingRouteKey)
    }
}

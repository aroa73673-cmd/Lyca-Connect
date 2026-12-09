import SwiftUI

/// App-wide configuration constants. No secrets, no API keys.
enum AppConfiguration {
    static let appName = "Lyca Connect"
    static let bundleIdentifier = "com.private.lycaconnect"
    static let marketingVersion = "1.0.0"
    static let buildNumber = "1"
    static let repositoryURL = "https://github.com/aroa73673-cmd/Lyca-Connect"
    static let lycaSupportDomain = "lycamobile.co.uk"
    static let disclaimer = "Lyca Connect is an independent private network utility. It is not affiliated with or endorsed by Lyca Mobile."

    // Speed-test endpoints (public, Cloudflare). No other network calls are made.
    static let downloadTestURL = URL(string: "https://speed.cloudflare.com/__down?bytes=25000000")!
    static let uploadTestURL = URL(string: "https://speed.cloudflare.com/__up")!
    static let httpsCheckURL = URL(string: "https://www.cloudflare.com")!
    static let internetCheckURL = URL(string: "https://captive.apple.com/hotspot-detect.html")!
    static let pingHostCloudflare = "speed.cloudflare.com"
    static let pingHostOneOneOneOne = "1.1.1.1"
    static let downloadTestBytes: Int64 = 25_000_000
    static let uploadTestBytes: Int64 = 10_000_000
    static let networkTimeoutSeconds: TimeInterval = 30
    static let appGroupIdentifier = "group.com.private.lycaconnect"
    static let urlScheme = "lycaconnect"
}

/// Appearance choices. Default is Dark.
enum AppearanceOption: String, CaseIterable, Identifiable {
    case dark = "Dark"
    case light = "Light"
    case system = "System"

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .dark: return .dark
        case .light: return .light
        case .system: return nil
        }
    }
}

/// Data-retention choices for test history and manual usage entries.
enum DataRetentionOption: String, CaseIterable, Identifiable {
    case days30 = "30 days"
    case days90 = "90 days"
    case days365 = "365 days"
    case unlimited = "Unlimited"

    var id: String { rawValue }

    var days: Int? {
        switch self {
        case .days30: return 30
        case .days90: return 90
        case .days365: return 365
        case .unlimited: return nil
        }
    }
}

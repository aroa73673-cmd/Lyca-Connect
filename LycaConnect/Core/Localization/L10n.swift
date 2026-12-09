import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case english = "en"
    case sorani = "ckb"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .sorani: return "کوردی (سۆرانی)"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }

    var layoutDirection: LayoutDirection {
        self == .sorani ? .rightToLeft : .leftToRight
    }

    static var current: AppLanguage {
        let raw = UserDefaults.standard.string(forKey: "appLanguage") ?? AppLanguage.english.rawValue
        return AppLanguage(rawValue: raw) ?? .english
    }
}

enum L10n {
    static func text(_ key: String, language: AppLanguage) -> String {
        switch language {
        case .english:
            return english[key] ?? key
        case .sorani:
            return sorani[key] ?? english[key] ?? key
        }
    }

    static func text(_ key: String) -> String {
        text(key, language: .current)
    }

    static let english: [String: String] = [
        "notification.weekly.title": "Lyca Connect — Weekly Summary",
        "notification.weekly.body": "Open Lyca Connect to review your recent speed tests and usage.",
        "notification.billing.title": "Lyca Connect — Plan cycle reminder",
        "notification.billing.body": "Your Lyca Mobile plan cycle ends soon. Open Plan Assistant to review your plan and usage.",
        "advisor.recommendation.offline": "No network path is available. Turn on cellular data or Wi-Fi, then run the advisor again.",
        "advisor.recommendation.connectedNoInternet": "The iPhone is connected, but a real internet request failed. Try airplane mode on and off, reset network settings, or contact Lyca support if it persists.",
        "advisor.recommendation.dnsFailure": "Internet requests worked but DNS resolution failed. Try another DNS setting in iOS Settings > Wi-Fi, or retry on cellular data.",
        "advisor.recommendation.httpsFailure": "DNS worked but the secure HTTPS request failed. A captive portal, VPN or network filter may be blocking it. Open Safari to check for a login page.",
        "advisor.recommendation.healthy": "All measured checks passed. If another device cannot join your hotspot, follow the Hotspot Center guide and verify your plan allows tethering.",
        "security.export.ready": "Encrypted export created.",
        "security.export.failed": "Encrypted export could not be created because the Keychain is unavailable.",
        "plan.reminder.scheduled": "Monthly cycle reminder scheduled.",
        "plan.reminder.denied": "Notification permission was not granted."
    ]

    static let sorani: [String: String] = [
        "notification.weekly.title": "لیکا کۆنێکت — پوختەی هەفتانە",
        "notification.weekly.body": "لیکا کۆنێکت بکەرەوە بۆ پێداچوونەوە بە تاقیکردنەوەکانی خێرایی و بەکارهێنانی نوێ.",
        "notification.billing.title": "لیکا کۆنێکت — بیرخستنەوەی خولی پلان",
        "notification.billing.body": "خولی پلانی لیکا مۆبایلی تۆ بەم زووانە کۆتایی دێت. یاریدەدەری پلان بکەرەوە بۆ پێداچوونەوە.",
        "advisor.recommendation.offline": "هیچ ڕێگای تۆڕ بەردەست نییە. داتای مۆبایل یان وایفای روشن بکە، پاشان ڕاوێژکارەکە دووبارە بکەرەوە.",
        "advisor.recommendation.connectedNoInternet": "ئایفۆن پەیوەندی هەیە، بەڵام داواکاری ئینتەرنێتی ڕاستەقینە سەرکەوتوو نەبوو. دۆخی فرۆکە روشن و کوژێنەوە، ڕێکخستنەکانی تۆڕ ڕیسێت بکە، یان پەیوەندی بە پشتگیری لیکا بکە.",
        "advisor.recommendation.dnsFailure": "داواکاری ئینتەرنێت کارکرد، بەڵام شیکاری DNS سەرکەوتوو نەبوو. لە ڕێکخستنەکانی ئایفۆن > وایفای DNS بگۆڕە، یان بە داتای مۆبایل دووبارە هەوڵ بدە.",
        "advisor.recommendation.httpsFailure": "DNS کارکرد بەڵام داواکاری HTTPS سەرکەوتوو نەبوو. لەوانەیە پۆرتاڵی چاوەڕوان، VPN یان فلتەرێک ڕێگری بکات. سافاری بکەرەوە بۆ پشکنینی لاپەڕەی چوونەژوورەوە.",
        "advisor.recommendation.healthy": "هەموو پشکنینەکان سەرکەوتوو بوون. ئەگەر ئامێرێکی تر ناتوانێت بچێتە هۆتسپۆتی تۆ، ڕێنمایی ناوەندی هۆتسپۆت شوێن بکە و دڵنیابە پلانەکەت ڕێگە بە تێترینگ دەدات.",
        "security.export.ready": "هەناردەکردنی شفرەکراو دروست کرا.",
        "security.export.failed": "هەناردەکردنی شفرەکراو دروست نەکرا چونکە کیچەین بەردەست نییە.",
        "plan.reminder.scheduled": "بیرخستنەوەی خولی مانگانە ڕێکخرا.",
        "plan.reminder.denied": "ڕێگەپێدانی ئاگادارکردنەوە نەدرا."
    ]
}

import Foundation

enum NumberTools {
    static func digits(_ value: String) -> String {
        value.filter { $0.isNumber }
    }

    /// Normalises a UK mobile number to national format: 07XXXXXXXXX (11 digits).
    static func normalizeUKMobile(_ value: String) -> String? {
        var d = digits(value)
        if d.hasPrefix("0044") { d = "0" + d.dropFirst(4) }
        else if d.hasPrefix("44") && d.count == 12 { d = "0" + d.dropFirst(2) }
        guard d.count == 11, d.hasPrefix("07"), d.dropFirst(2).allSatisfy({ $0.isNumber }) else { return nil }
        return d
    }

    static func displayUKMobile(_ national: String) -> String {
        guard national.count == 11 else { return national }
        let a = national.prefix(5)
        let b = national.dropFirst(5)
        return "\(a) \(b)"
    }

    static func e164UKMobile(_ national: String) -> String? {
        guard national.count == 11, national.hasPrefix("0") else { return nil }
        return "+44" + national.dropFirst()
    }

    static func patternScore(_ national: String) -> Int {
        guard national.count == 11 else { return 0 }
        let d = Array(national.dropFirst(2))
        var score = 40
        var longest = 1
        var run = 1
        for i in 1..<d.count {
            if d[i] == d[i-1] { run += 1; longest = max(longest, run) } else { run = 1 }
        }
        if longest >= 3 { score += (longest - 2) * 18 }
        let window = Array(d.suffix(4))
        if Set(window).count == 1 { score += 25 }
        if d.count >= 6 {
            let half = Array(d.suffix(6).prefix(3))
            if Array(d.suffix(6)) == half + half { score += 20 }
        }
        let last6 = Array(d.suffix(6))
        if last6 == Array(last6.reversed()) { score += 12 }
        return min(score, 100)
    }

    static func patternHighlights(_ national: String) -> [String] {
        guard national.count == 11 else { return [] }
        let d = Array(national.dropFirst(2))
        var tags: [String] = []
        var longest = 1
        var run = 1
        for i in 1..<d.count {
            if d[i] == d[i-1] { run += 1; longest = max(longest, run) } else { run = 1 }
        }
        if longest >= 3, let repeated = (1..<d.count).first(where: { d[$0] == d[$0-1] }).map({ d[$0] }) {
            tags.append("Repeated \(repeated)s")
        }
        let last6 = Array(d.suffix(6))
        if last6 == Array(last6.reversed()) { tags.append("Mirror ending") }
        if d.count >= 6 {
            let s = Array(d.suffix(6))
            if s[0] == s[3] && s[1] == s[4] && s[2] == s[5] { tags.append("ABCABC ending") }
        }
        if d.suffix(4).map({ Int(String($0)) ?? 0 }).enumerated().allSatisfy({ idx, val in idx == 0 || val == (Int(String(d[d.count - 4 + idx - 1])) ?? 0) + 1 }) {
            tags.append("Sequence ending")
        }
        return tags
    }
}

extension NumberOffer {
    func matches(query raw: String) -> Bool {
        let query = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return true }
        let digitsQuery = NumberTools.digits(query)
        if let number, !digitsQuery.isEmpty, NumberTools.digits(number).contains(digitsQuery) {
            return true
        }
        if title.lowercased().contains(query) { return true }
        if let network, network.lowercased().contains(query) { return true }
        if patternTags.contains(where: { $0.lowercased().contains(query) }) { return true }
        return false
    }
}

import Foundation

struct NumberPatternEngine: Sendable {
    static let catalog: [NumberPatternTemplate] = [
        NumberPatternTemplate(
            id: "repeated",
            name: "Repeated digits",
            maskedExample: "07••• ••• 111",
            explanation: "A short run of the same digit makes a number easy to remember.",
            keywords: ["111", "repeat", "repeated", "run"]
        ),
        NumberPatternTemplate(
            id: "mirror",
            name: "Mirror ending",
            maskedExample: "07••• ••• 121",
            explanation: "The final digits read the same forwards and backwards.",
            keywords: ["121", "mirror", "palindrome", "reverse"]
        ),
        NumberPatternTemplate(
            id: "sequence",
            name: "Sequential ending",
            maskedExample: "07••• ••• 345",
            explanation: "Consecutive digits at the end of the number.",
            keywords: ["345", "sequence", "sequential", "consecutive"]
        ),
        NumberPatternTemplate(
            id: "double-pair",
            name: "Double pair",
            maskedExample: "07••• ••• 1122",
            explanation: "Two repeated pairs create a clean, rhythmic ending.",
            keywords: ["1122", "pair", "pairs", "double"]
        ),
        NumberPatternTemplate(
            id: "alternating",
            name: "Alternating pair",
            maskedExample: "07••• ••• 1212",
            explanation: "Two digits alternate to form a memorable ending.",
            keywords: ["1212", "alternating", "alternate"]
        ),
        NumberPatternTemplate(
            id: "round-block",
            name: "Round block",
            maskedExample: "07••• ••• 1000",
            explanation: "A rounded block of digits is easy to say and share.",
            keywords: ["1000", "round", "block", "zeros"]
        )
    ]

    func matches(query raw: String) -> [NumberPatternTemplate] {
        let query = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return Self.catalog }
        return Self.catalog.filter { template in
            template.name.lowercased().contains(query)
                || template.explanation.lowercased().contains(query)
                || template.keywords.contains(where: { $0.contains(query) || query.contains($0) })
        }
    }

    func highlights(for national: String) -> [String] {
        guard national.count == 11, national.hasPrefix("07") else { return [] }
        let digits = Array(national.dropFirst(2))
        var tags: [String] = []

        var longest = 1
        var run = 1
        for index in 1..<digits.count {
            if digits[index] == digits[index - 1] {
                run += 1
                longest = max(longest, run)
            } else {
                run = 1
            }
        }
        if longest >= 3 { tags.append("Repeated digits") }

        let lastSix = Array(digits.suffix(6))
        if lastSix == Array(lastSix.reversed()) { tags.append("Mirror ending") }

        if digits.count >= 6 {
            let tail = Array(digits.suffix(6))
            if tail[0] == tail[3] && tail[1] == tail[4] && tail[2] == tail[5] {
                tags.append("Repeated block")
            }
        }

        let lastFour = Array(digits.suffix(4))
        if lastFour.count == 4 {
            let isSequence = zip(lastFour, lastFour.dropFirst()).allSatisfy { pair in
                guard let a = pair.0.wholeNumberValue, let b = pair.1.wholeNumberValue else { return false }
                return b == a + 1
            }
            if isSequence { tags.append("Sequential ending") }
        }

        return Array(Set(tags)).sorted()
    }

    func score(for national: String) -> Int {
        let tags = highlights(for: national)
        guard !tags.isEmpty else { return 0 }
        return min(100, 40 + tags.count * 15)
    }
}

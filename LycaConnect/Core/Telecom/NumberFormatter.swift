import Foundation

enum NumberFormatter {
    static func normalizedUKMobileNumber(_ number: String) -> String? {
        var digits = number.replacingOccurrences(of: " ", with: "")
        digits = digits.replacingOccurrences(of: "-", with: "")
        var candidate = digits
        if candidate.hasPrefix("+44") || candidate.hasPrefix("0044") {
            candidate = candidate.replacingOccurrences(of: "0044", with: "+44", options: .literal)
        }
        var core = candidate
        if core.hasPrefix("+44") { core = String(core.dropFirst(3)) }
        else if core.hasPrefix("0044") { core = String(core.dropFirst(4)) }
        guard core.count == 10, core.hasPrefix("7") else { return nil }
        return "+44" + core
    }

    static func isValidUKMobileNumber(_ number: String) -> Bool {
        normalizedUKMobileNumber(number) != nil
    }

    static func formatUKMobileNumber(_ number: String) -> String? {
        normalizedUKMobileNumber(number)
    }
}

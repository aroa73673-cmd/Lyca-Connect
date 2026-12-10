import Foundation

enum NumberTools {
    static func digits(_ value: String) -> String {
        value.filter(\.isNumber)
    }

    /// Normalises a UK mobile number to national format: 07XXXXXXXXX (11 digits).
    static func normalizeUKMobile(_ value: String) -> String? {
        var d = digits(value)
        if d.hasPrefix("0044") { d = "0" + d.dropFirst(4) }
        else if d.hasPrefix("44") && d.count == 12 { d = "0" + d.dropFirst(2) }
        guard d.count == 11, d.hasPrefix("07"), d.dropFirst(2).allSatisfy(\.isNumber) else { return nil }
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

    static func isUKMobile(_ value: String) -> Bool {
        normalizeUKMobile(value) != nil
    }

    /// Builds a masked example for a national number. Middle digits are never shown.
    static func maskedExample(_ national: String) -> String {
        let d = Array(national)
        guard d.count == 11 else { return "07••• ••• •••" }
        return String(d[0...4]) + " •••" + String(d[9...10])
    }
}

import Foundation

enum VIPPatternGenerator {
    static let templates: [String] = [
        "XXXX7777", "XXXX1111", "XXX777", "XXX888", "XXYYXX", "121212", "ABCABC",
        "ABCCBA", "1234", "4321", "112233", "223344", "777777", "141414"
    ]

    static func patterns() -> [String] {
        templates
    }
}

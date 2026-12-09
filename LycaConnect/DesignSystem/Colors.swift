import SwiftUI

/// Design system — deep navy theme from the supplied references.
enum LCColors {
    static let background = Color(hex: 0x050B1E)
    static let card = Color(hex: 0x0B1733)
    static let cardElevated = Color(hex: 0x101E42)
    static let electricBlue = Color(hex: 0x2F7CF6)
    static let cyan = Color(hex: 0x22D3EE)
    static let purple = Color(hex: 0x8B5CF6)
    static let purpleBright = Color(hex: 0xA855F7)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.65)
    static let textMuted = Color.white.opacity(0.45)
    static let success = Color.green
    static let warning = Color.orange
    static let danger = Color.red

    static let brandGradient = LinearGradient(
        colors: [electricBlue, cyan],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let purpleGradient = LinearGradient(
        colors: [purple, purpleBright],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

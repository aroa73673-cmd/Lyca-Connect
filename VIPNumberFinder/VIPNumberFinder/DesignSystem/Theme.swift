import SwiftUI

enum VNFTheme {
    static let background = Color(hex: 0x06101F)
    static let backgroundElevated = Color(hex: 0x0B1B33)
    static let card = Color(hex: 0x0E2038)
    static let cardElevated = Color(hex: 0x122A47)
    static let cyan = Color(hex: 0x38E1FF)
    static let blue = Color(hex: 0x4D8BFF)
    static let purple = Color(hex: 0x8B5CF6)
    static let gold = Color(hex: 0xF5C451)
    static let green = Color(hex: 0x3DDB8A)
    static let red = Color(hex: 0xFF6B6B)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)
    static let textMuted = Color.white.opacity(0.45)

    static let brandGradient = LinearGradient(
        colors: [cyan, blue, purple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [Color.white.opacity(0.07), Color.white.opacity(0.02)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func title(_ size: CGFloat = 30) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
    static func heading(_ size: CGFloat = 19) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func body(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .regular) }
    static func mono(_ size: CGFloat = 22) -> Font { .system(size: size, weight: .semibold, design: .monospaced) }
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

struct VNFBackground: View {
    var body: some View {
        ZStack {
            VNFTheme.background
            RadialGradient(colors: [VNFTheme.cyan.opacity(0.16), .clear],
                           center: .topLeading, startRadius: 10, endRadius: 420)
            RadialGradient(colors: [VNFTheme.purple.opacity(0.18), .clear],
                           center: .bottomTrailing, startRadius: 10, endRadius: 460)
        }
        .ignoresSafeArea()
    }
}

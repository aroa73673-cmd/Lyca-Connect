import SwiftUI
import WidgetKit

enum WidgetPalette {
    static let backgroundTop = Color(red: 0.02, green: 0.045, blue: 0.12)
    static let backgroundBottom = Color(red: 0.04, green: 0.09, blue: 0.22)
    static let cyan = Color(red: 0.13, green: 0.83, blue: 0.93)
    static let textSecondary = Color.white.opacity(0.65)
    static let textMuted = Color.white.opacity(0.45)
}

struct WidgetBackground: View {
    var body: some View {
        LinearGradient(colors: [WidgetPalette.backgroundTop, WidgetPalette.backgroundBottom],
                       startPoint: .topLeading,
                       endPoint: .bottomTrailing)
    }
}

func widgetMbps(_ value: Double) -> String {
    String(format: "%.1f Mbps", value)
}

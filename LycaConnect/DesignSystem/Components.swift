import SwiftUI

// MARK: - Buttons

struct LCButton: View {
    enum Style { case primary, secondary, destructive }

    let title: String
    let style: Style
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(background)
                .foregroundStyle(foreground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .accessibilityLabel(title)
    }

    private var background: AnyView {
        switch style {
        case .primary: return AnyView(LCColors.brandGradient)
        case .secondary: return AnyView(LCColors.cardElevated)
        case .destructive: return AnyView(Color.red.opacity(0.85))
        }
    }

    private var foreground: Color {
        switch style {
        case .primary, .destructive: return .white
        case .secondary: return .white
        }
    }
}

// MARK: - Card

struct LCCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LCColors.card)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Stat tile

struct LCStatTile: View {
    let label: String
    let value: String
    let footnote: String?
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundStyle(LCColors.cyan)
                Text(label)
                    .font(LCTypography.statLabel())
                    .foregroundStyle(LCColors.textSecondary)
            }
            Text(value)
                .font(LCTypography.statValue())
                .foregroundStyle(LCColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if let footnote {
                Text(footnote)
                    .font(.caption2)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LCColors.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}

// MARK: - Gauge

/// Simple speed gauge. Only ever fed real measured values — never a fake reading.
struct LCGaugeView: View {
    let valueMbps: Double
    let maxMbps: Double

    var body: some View {
        VStack(spacing: 4) {
            Gauge(value: valueMbps, in: 0...maxMbps) {
                Text("Download speed")
            } currentValueLabel: {
                Text(Formatters.megabitsPerSecond(valueMbps))
                    .font(.headline)
            } minimumValueLabel: {
                Text("0")
            } maximumValueLabel: {
                Text("\(Int(maxMbps))")
            }
            .gaugeStyle(.accessoryLinearCapacity)
            .tint(LCColors.brandGradient)
            .accessibilityLabel("Download speed \(Formatters.megabitsPerSecond(valueMbps))")
        }
    }
}

// MARK: - Section header

struct LCSectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(LCColors.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Honest "not available" state

/// Shown whenever iOS does not expose a value to third-party apps.
/// Never replaced with an invented number.
struct LCUnavailableView: View {
    let title: String
    let explanation: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.circle")
                    .foregroundStyle(LCColors.warning)
                Text(title)
                    .font(.subheadline.bold())
            }
            Text("Not available on iOS")
                .font(.headline)
                .foregroundStyle(LCColors.textPrimary)
            Text(explanation)
                .font(.footnote)
                .foregroundStyle(LCColors.textSecondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LCColors.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): Not available on iOS. \(explanation)")
        .accessibilityIdentifier("unavailable-state")
    }
}

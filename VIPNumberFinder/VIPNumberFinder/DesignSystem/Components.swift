import SwiftUI

struct VNFCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(VNFTheme.cardGradient)
            .background(VNFTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            }
    }
}

struct VNFSectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(VNFTheme.heading())
                .foregroundStyle(VNFTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }
}

enum VNFBadgeTone {
    case live, source, gold, warn, danger, neutral

    var colors: (Color, Color) {
        switch self {
        case .live: return (VNFTheme.green, VNFTheme.green.opacity(0.14))
        case .source: return (VNFTheme.cyan, VNFTheme.cyan.opacity(0.14))
        case .gold: return (VNFTheme.gold, VNFTheme.gold.opacity(0.14))
        case .warn: return (VNFTheme.gold, VNFTheme.gold.opacity(0.12))
        case .danger: return (VNFTheme.red, VNFTheme.red.opacity(0.12))
        case .neutral: return (VNFTheme.textSecondary, Color.white.opacity(0.08))
        }
    }
}

struct VNFBadge: View {
    let text: String
    var tone: VNFBadgeTone = .neutral
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage).font(.system(size: 10, weight: .bold))
            }
            Text(text).font(.system(size: 11, weight: .bold, design: .rounded))
        }
        .foregroundStyle(tone.colors.0)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(tone.colors.1)
        .clipShape(Capsule())
    }
}

struct VNFStatusBadge: View {
    let status: VerificationStatus

    private var tone: VNFBadgeTone {
        switch status {
        case .verifiedFree: return .live
        case .conditional: return .warn
        case .unverified: return .source
        case .expired: return .neutral
        case .rejected: return .danger
        }
    }

    private var icon: String {
        switch status {
        case .verifiedFree: return "checkmark.seal.fill"
        case .conditional: return "questionmark.circle.fill"
        case .unverified: return "exclamationmark.triangle.fill"
        case .expired: return "clock.badge.exclamationmark"
        case .rejected: return "xmark.octagon.fill"
        }
    }

    var body: some View {
        VNFBadge(text: status.title, tone: tone, systemImage: icon)
    }
}

struct VNFPrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(Color(hex: 0x04121F))
            .background(VNFTheme.brandGradient)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

struct VNFSecondaryButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).font(.system(size: 15, weight: .semibold, design: .rounded))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .foregroundStyle(VNFTheme.textPrimary)
            .background(Color.white.opacity(0.07))
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

struct VNFEmptyState: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(VNFTheme.cyan.opacity(0.9))
            Text(title)
                .font(VNFTheme.heading(17))
                .foregroundStyle(VNFTheme.textPrimary)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("emptyStateTitle")
            Text(message)
                .font(VNFTheme.body(13))
                .foregroundStyle(VNFTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .padding(.horizontal, 16)
    }
}

struct VNFCheckRow: View {
    let passed: Bool
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(passed ? VNFTheme.green : VNFTheme.red)
            Text(text)
                .font(VNFTheme.body(13))
                .foregroundStyle(VNFTheme.textSecondary)
        }
    }
}

struct VNFStatusDot: View {
    let color: Color
    var body: some View {
        Circle().fill(color).frame(width: 8, height: 8)
    }
}

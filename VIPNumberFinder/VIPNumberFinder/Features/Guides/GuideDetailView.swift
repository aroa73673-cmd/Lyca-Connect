import SwiftUI

struct GuideDetailView: View {
    let guide: Guide

    @Environment(\.openURL) private var openURL
    private let lyca = LycaHandoffCoordinator()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VNFCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: guide.systemImage)
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(VNFTheme.cyan)
                        Text(guide.title)
                            .font(VNFTheme.title(24))
                            .foregroundStyle(VNFTheme.textPrimary)
                        Text(guide.summary)
                            .font(VNFTheme.body(14))
                            .foregroundStyle(VNFTheme.textSecondary)
                    }
                }

                ForEach(guide.sections) { section in
                    VNFCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(section.heading)
                                .font(VNFTheme.heading(16))
                                .foregroundStyle(VNFTheme.textPrimary)
                            Text(section.body)
                                .font(VNFTheme.body(13))
                                .foregroundStyle(VNFTheme.textSecondary)
                        }
                    }
                }

                if guide.showsLycaHandoff {
                    handoffCard
                }
            }
            .padding(16)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(VNFBackground())
        .navigationTitle("Guide")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var handoffCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Lyca Connect handoff")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)

                Text(lyca.portingWarning)
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.gold)

                ForEach(lyca.steps) { step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(step.id)")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color(hex: 0x04121F))
                            .frame(width: 22, height: 22)
                            .background(VNFTheme.cyan)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(step.title)
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(VNFTheme.textPrimary)
                            Text(step.detail)
                                .font(VNFTheme.body(12))
                                .foregroundStyle(VNFTheme.textSecondary)
                        }
                    }
                }

                VNFPrimaryButton(title: "Open Lyca Connect", systemImage: "arrow.up.right.square") {
                    openURL(LycaHandoffCoordinator.schemeURL)
                }

                Text("If the app does not open, install Lyca Connect and follow the official porting guidance. This app does not submit the port or activate an eSIM.")
                    .font(VNFTheme.body(11))
                    .foregroundStyle(VNFTheme.textMuted)

                HStack(spacing: 14) {
                    Link("Ofcom switching guidance", destination: LycaHandoffCoordinator.officialSwitchingURL)
                    Link("Lyca porting", destination: LycaHandoffCoordinator.lycaPortingURL)
                }
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(VNFTheme.cyan)
            }
        }
    }
}

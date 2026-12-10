import SwiftUI

struct SavedView: View {
    @EnvironmentObject private var savedStore: SavedNumberStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    if savedStore.saved.isEmpty {
                        VNFCard {
                            VNFEmptyState(
                                systemImage: "bookmark.slash",
                                title: "No saved numbers",
                                message: "Only numbers that pass every zero-cost check can be saved here. When a verified-free number appears in Search, open it and tap Save."
                            )
                        }
                    } else {
                        ForEach(savedStore.saved) { savedNumber in
                            savedCard(savedNumber)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(VNFBackground())
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: ZeroCostOffer.self) { offer in
                NumberDetailView(offer: offer)
            }
        }
    }

    private func savedCard(_ savedNumber: SavedNumber) -> some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VNFStatusBadge(status: savedNumber.offer.status)
                    Spacer()
                    Button {
                        savedStore.remove(id: savedNumber.id)
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(VNFTheme.red)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove saved number")
                }

                Text(savedNumber.offer.displayNumber ?? "Verified number")
                    .font(VNFTheme.mono(24))
                    .foregroundStyle(VNFTheme.textPrimary)

                Text(savedNumber.offer.provider)
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)

                if savedStore.needsReverification(savedNumber) {
                    Label("Needs re-verification", systemImage: "clock.badge.exclamationmark")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(VNFTheme.gold)
                }

                NavigationLink(value: savedNumber.offer) {
                    HStack {
                        Text("Open verification details")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundStyle(VNFTheme.cyan)
                }
                .buttonStyle(.plain)

                Text("Saved \(savedNumber.savedAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(VNFTheme.body(11))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }
}

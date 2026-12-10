import SwiftUI

struct SavedView: View {
    @EnvironmentObject private var savedStore: SavedOffersStore
    @State private var confirmClear = false
    @State private var selectedOffer: NumberOffer?

    var body: some View {
        NavigationStack {
            ZStack {
                VNFBackground()
                if savedStore.saved.isEmpty {
                    ScrollView {
                        VStack(spacing: 14) {
                            VNFCard {
                                VNFEmptyState(
                                    systemImage: "bookmark",
                                    title: "No saved numbers yet",
                                    message: "Tap the bookmark on any live offer to keep it here. Saved offers stay on this device."
                                )
                            }
                            tipCard
                        }
                        .padding(16)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(savedStore.saved) { item in
                                savedRow(item)
                                    .contentShape(Rectangle())
                                    .onTapGesture { selectedOffer = item.offer }
                                    .accessibilityAddTraits(.isButton)
                            }
                            tipCard
                        }
                        .padding(16)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationDestination(item: $selectedOffer) { offer in
                OfferDetailView(offer: offer)
            }
            .navigationTitle("Saved")
            .toolbarBackground(VNFTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                if !savedStore.saved.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear", role: .destructive) { confirmClear = true }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(VNFTheme.red)
                    }
                }
            }
            .confirmationDialog("Remove all saved numbers?", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Remove all", role: .destructive) {
                    for item in savedStore.saved { savedStore.remove(id: item.offer.id) }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func savedRow(_ item: SavedOffer) -> some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.offer.displayTitle)
                            .font(VNFTheme.mono(item.offer.kind == .individualNumber ? 22 : 17))
                            .foregroundStyle(VNFTheme.textPrimary)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                        Text("\(item.offer.sourceName) · saved \(item.savedAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(VNFTheme.textMuted)
                    }
                    Spacer()
                    Button {
                        savedStore.remove(id: item.offer.id)
                    } label: {
                        Image(systemName: "bookmark.slash")
                            .foregroundStyle(VNFTheme.red)
                            .padding(6)
                    }
                }
                HStack {
                    VNFPriceText(price: item.offer.price, display: item.offer.priceDisplay)
                    Spacer()
                    if let network = item.offer.network {
                        VNFBadge(text: network, tone: .source)
                    }
                    VNFBadge(text: item.offer.isAvailable ? "Available" : "Unconfirmed",
                             tone: item.offer.isAvailable ? .live : .warn)
                }
                Text("Live data can change. Re-check price and availability on the provider's page.")
                    .font(.system(size: 10))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    private var tipCard: some View {
        VNFCard {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "lock.shield.fill")
                    .foregroundStyle(VNFTheme.green)
                Text("Saved numbers are stored privately on this iPhone using UserDefaults. Nothing is uploaded, and no provider account is created by this app.")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textSecondary)
            }
        }
    }
}

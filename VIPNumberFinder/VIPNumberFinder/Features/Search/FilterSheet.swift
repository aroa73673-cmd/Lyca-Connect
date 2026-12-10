import SwiftUI

struct FilterSheet: View {
    @Binding var filters: SearchFilters
    @Environment(\.dismiss) private var dismiss

    private var liveProviders: [ProviderRecord] {
        ProviderRegistry.records.filter(\.liveInApp)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                VNFBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        VNFCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Toggle(isOn: $filters.availableOnly) {
                                    filterLabel("Available only", detail: "Hide listings the source reports as unavailable.")
                                }
                                .tint(VNFTheme.cyan)
                                Divider().overlay(Color.white.opacity(0.08))
                                Toggle(isOn: $filters.eSIMAdvertisedOnly) {
                                    filterLabel("eSIM advertised only", detail: "Only providers that advertise eSIM support for the listing.")
                                }
                                .tint(VNFTheme.cyan)
                            }
                        }

                        VNFCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Toggle(isOn: $filters.priceLimitEnabled) {
                                    filterLabel("Limit maximum price", detail: "Off by default so every live listing is visible.")
                                }
                                .tint(VNFTheme.cyan)
                                HStack {
                                    Text("Maximum price")
                                        .font(VNFTheme.heading(16))
                                        .foregroundStyle(VNFTheme.textPrimary)
                                    Spacer()
                                    Text("£\(Int(filters.maxPrice))")
                                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                                        .foregroundStyle(filters.priceLimitEnabled ? VNFTheme.gold : VNFTheme.textMuted)
                                        .monospacedDigit()
                                }
                                .opacity(filters.priceLimitEnabled ? 1 : 0.45)
                                Slider(value: $filters.maxPrice, in: 0...2500, step: 25)
                                    .tint(VNFTheme.cyan)
                                    .disabled(!filters.priceLimitEnabled)
                                    .opacity(filters.priceLimitEnabled ? 1 : 0.45)
                                Text("Applies only to listings with a published price. Offers without a listed price are kept and flagged.")
                                    .font(VNFTheme.body(12))
                                    .foregroundStyle(VNFTheme.textMuted)
                            }
                        }

                        VNFCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Sources")
                                    .font(VNFTheme.heading(16))
                                    .foregroundStyle(VNFTheme.textPrimary)
                                Text("No source selected means all live sources.")
                                    .font(VNFTheme.body(12))
                                    .foregroundStyle(VNFTheme.textMuted)
                                ForEach(liveProviders) { provider in
                                    Button {
                                        toggleSource(provider.id)
                                    } label: {
                                        HStack {
                                            Image(systemName: filters.enabledSourceIds.contains(provider.id)
                                                  ? "checkmark.square.fill" : "square")
                                                .foregroundStyle(filters.enabledSourceIds.contains(provider.id)
                                                                 ? VNFTheme.cyan : VNFTheme.textMuted)
                                            Text(provider.name)
                                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                                .foregroundStyle(VNFTheme.textPrimary)
                                            Spacer()
                                            VNFBadge(text: "Live", tone: .live)
                                        }
                                        .padding(.vertical, 4)
                                    }
                                }
                            }
                        }

                        VNFSecondaryButton(title: "Reset filters", systemImage: "arrow.counterclockwise") {
                            filters = SearchFilters()
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(VNFTheme.cyan)
                }
            }
        }
    }

    private func filterLabel(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(VNFTheme.textPrimary)
            Text(detail)
                .font(VNFTheme.body(11))
                .foregroundStyle(VNFTheme.textSecondary)
        }
    }

    private func toggleSource(_ id: String) {
        if filters.enabledSourceIds.contains(id) {
            filters.enabledSourceIds.remove(id)
        } else {
            filters.enabledSourceIds.insert(id)
        }
    }
}

import SwiftUI
import UIKit

struct OfferDetailView: View {
    let offer: NumberOffer

    @EnvironmentObject private var savedStore: SavedOffersStore
    @Environment(\.openURL) private var openURL
    @State private var didCopy = false
    @State private var showSaveToast = false

    var body: some View {
        ZStack {
            VNFBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    headline
                    factsCard
                    actionCard
                    portingCard
                    esimCard
                    sourceCard
                    disclaimer
                }
                .padding(16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Number details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(VNFTheme.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    private var headline: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VNFBadge(text: offer.sourceName, tone: .source, systemImage: "checkmark.seal")
                    Spacer()
                    Button {
                        savedStore.toggle(offer)
                        showSaveToast = true
                    } label: {
                        Label(savedStore.isSaved(offer) ? "Saved" : "Save",
                              systemImage: savedStore.isSaved(offer) ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(savedStore.isSaved(offer) ? VNFTheme.gold : VNFTheme.textSecondary)
                    }
                }
                Text(offer.displayTitle)
                    .font(VNFTheme.mono(offer.kind == .individualNumber ? 30 : 20))
                    .foregroundStyle(VNFTheme.textPrimary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                    .textSelection(.enabled)
                VNFPriceText(price: offer.price, display: offer.priceDisplay)
                if !offer.patternTags.isEmpty {
                    Text(offer.patternTags.joined(separator: " · "))
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.purple)
                }
                if showSaveToast {
                    Text(savedStore.isSaved(offer) ? "Saved to your collection." : "Removed from saved.")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(VNFTheme.green)
                }
            }
        }
    }

    private var factsCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                VNFSectionHeader(title: "Verified listing facts")
                factRow("Availability", offer.isAvailable ? "Source reports available" : "Source has not confirmed availability",
                        color: offer.isAvailable ? VNFTheme.green : VNFTheme.gold)
                factRow("Provider", offer.sourceName, color: VNFTheme.textPrimary)
                factRow("Network", offer.network ?? "Not stated by provider", color: VNFTheme.textPrimary)
                factRow("eSIM", offer.eSIMStatus.rawValue, color: offer.eSIMStatus == .advertisedByProvider ? VNFTheme.gold : VNFTheme.textSecondary)
                factRow("Voice & SMS", offer.voiceAndSMS ? "UK mobile service expected" : "Not confirmed", color: VNFTheme.textPrimary)
                factRow("Fetched", offer.fetchedAt.formatted(date: .abbreviated, time: .shortened), color: VNFTheme.textSecondary)
                if let note = offer.sourceNote {
                    Text(note)
                        .font(VNFTheme.body(12))
                        .foregroundStyle(VNFTheme.textMuted)
                        .padding(.top, 2)
                }
            }
        }
    }

    private var actionCard: some View {
        VNFCard {
            VStack(spacing: 10) {
                Link(destination: offer.listingURL) {
                    HStack(spacing: 8) {
                        Image(systemName: "safari.fill")
                        Text("Open provider listing")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Color(hex: 0x04121F))
                    .background(VNFTheme.brandGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .accessibilityIdentifier("openListingButton")

                HStack(spacing: 10) {
                    VNFSecondaryButton(title: didCopy ? "Copied" : "Copy number",
                                       systemImage: didCopy ? "checkmark" : "doc.on.doc") {
                        copyNumber()
                    }
                    if let number = offer.shareableNumber {
                        ShareLink(item: number) {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .foregroundStyle(VNFTheme.textPrimary)
                                .background(Color.white.opacity(0.07))
                                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                        }
                    }
                }
                Text("Purchases happen on the provider's own site. This app does not take payment.")
                    .font(.system(size: 11))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    private var portingCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                VNFSectionHeader(title: "Keep the number when you move",
                                 subtitle: "Ofcom gives UK mobile customers the right to keep their number when switching networks.")
                numberedStep(1, "Ask your current provider for a PAC by texting PAC to 65075. It is free and valid for 30 days.")
                numberedStep(2, "Choose a Lyca Mobile plan, then submit the PAC through Lyca's official port-in form. Do not cancel your old contract first.")
                numberedStep(3, "Lyca confirms the port date. Keep your old SIM active until the port completes, then follow Lyca's activation steps.")
                Link("Ofcom switching guidance", destination: SupportLinks.ofcomSwitching)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(VNFTheme.cyan)
                Link("Lyca: transfer your number", destination: SupportLinks.lycaPortInGuide)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(VNFTheme.cyan)
                Link("Lyca port-in form", destination: SupportLinks.lycaPortInForm)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(VNFTheme.cyan)
                Button {
                    openURL(SupportLinks.lycaConnectScheme)
                } label: {
                    Label("Open Lyca Connect (if installed)", systemImage: "arrow.up.forward.app")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(VNFTheme.gold)
                }
                .padding(.top, 2)
            }
        }
    }

    private var esimCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                VNFSectionHeader(title: "eSIM activation path",
                                 subtitle: offer.eSIMStatus.rawValue)
                Text("1. Confirm with the provider that the exact number can be issued as an eSIM.")
                Text("2. Request an eSIM from your chosen network. iOS installs it from the provider's QR code or activation link.")
                Text("3. On iPhone: Settings > Cellular > Add eSIM. Keep your old SIM until the new line works.")
                Text("4. For Lyca, follow Lyca's own eSIM activation guide. This app never activates a SIM on your behalf.")
                    .foregroundStyle(VNFTheme.textSecondary)
                Link("Lyca eSIM information", destination: SupportLinks.lycaESIM)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(VNFTheme.cyan)
                Link("Lyca eSIM activation guide", destination: SupportLinks.lycaESIMActivation)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(VNFTheme.cyan)
            }
            .font(VNFTheme.body(13))
            .foregroundStyle(VNFTheme.textPrimary)
        }
    }

    private var sourceCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                VNFSectionHeader(title: "Evidence")
                Text("This offer was read live from \(offer.sourceName) at \(offer.fetchedAt.formatted(date: .abbreviated, time: .standard)).")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textSecondary)
                Link(offer.listingURL.absoluteString, destination: offer.listingURL)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(VNFTheme.cyan)
                    .lineLimit(2)
                Text(offer.portabilityNote)
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    private var disclaimer: some View {
        Text("SMS, voice and portability are shown as provider claims, not as tests performed by this app. Verify with the provider before paying. No affiliation with the providers unless stated.")
            .font(.system(size: 11))
            .foregroundStyle(VNFTheme.textMuted)
    }

    private func factRow(_ label: String, _ value: String, color: Color) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(VNFTheme.textSecondary)
                .frame(width: 92, alignment: .leading)
            Text(value)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func numberedStep(_ index: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(index)")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(hex: 0x04121F))
                .frame(width: 20, height: 20)
                .background(VNFTheme.cyan)
                .clipShape(Circle())
            Text(text)
                .font(VNFTheme.body(13))
                .foregroundStyle(VNFTheme.textSecondary)
        }
    }

    private func copyNumber() {
        guard let number = offer.shareableNumber ?? offer.number else { return }
        UIPasteboard.general.string = number
        didCopy = true
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            didCopy = false
        }
    }
}

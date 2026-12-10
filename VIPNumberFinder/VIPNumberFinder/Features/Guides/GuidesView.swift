import SwiftUI

struct GuideLink: Hashable {
    let title: String
    let url: URL
}

struct GuideSection: Hashable {
    let heading: String
    let bullets: [String]
}

struct Guide: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let symbol: String
    let sections: [GuideSection]
    let links: [GuideLink]
}

enum GuideLibrary {
    static let guides: [Guide] = [
        Guide(
            id: "safe-buying",
            title: "Buy a VIP number safely",
            summary: "What to confirm on the provider's site before you pay.",
            symbol: "checkmark.shield.fill",
            sections: [
                GuideSection(heading: "Before paying", bullets: [
                    "Open the exact listing from this app; the number, price and network must match what you saw.",
                    "Confirm the number is still available. Marketplaces can sell a number once, and stock changes in minutes.",
                    "Read the provider's delivery terms: physical SIM, eSIM, or a number transfer onto your network.",
                    "Check whether the price is one-off or includes a required plan. The app shows the listing price only."
                ]),
                GuideSection(heading: "Questions worth asking the provider", bullets: [
                    "Can this exact number be supplied as an eSIM?",
                    "Which UK network issues the number, and can it be ported later with a PAC?",
                    "What is the returns policy if the number cannot be activated?",
                    "Are there monthly fees attached to keeping the number?"
                ])
            ],
            links: [GuideLink(title: "NumbersMarket", url: URL(string: "https://numbersmarket.co.uk/")!),
                    GuideLink(title: "GoldNumbers4You", url: URL(string: "https://goldnumbers4you.co.uk/")!),
                    GuideLink(title: "1pMobile Gold Numbers", url: URL(string: "https://www.1pmobile.com/gold-numbers")!)]
        ),
        Guide(
            id: "pac-lyca",
            title: "Move a saved number to Lyca",
            summary: "Use a PAC to keep your VIP number when switching to Lyca Mobile.",
            symbol: "arrow.triangle.swap",
            sections: [
                GuideSection(heading: "Get your PAC", bullets: [
                    "Text PAC to 65075 from the number you want to keep. The reply is free and the code is valid for 30 days.",
                    "Do not cancel your current contract before the port completes; a cancelled line cannot be ported.",
                    "If your current plan is pay-as-you-go, make sure the SIM is still active and topped up as required."
                ]),
                GuideSection(heading: "Port into Lyca", bullets: [
                    "Choose the Lyca plan you want and start the transfer through Lyca's official page.",
                    "Enter the PAC exactly as provided, with the number in national format.",
                    "Keep the old SIM inserted until the port date. Lyca will confirm when the switch happens.",
                    "After the port, install Lyca's eSIM or use the physical SIM Lyca supplies."
                ]),
                GuideSection(heading: "If the port fails", bullets: [
                    "Check that the name, number and PAC match your current account.",
                    "An expired PAC (over 30 days) must be requested again.",
                    "Contact Lyca support with the port reference before cancelling anything."
                ])
            ],
            links: [GuideLink(title: "Ofcom: switching provider", url: SupportLinks.ofcomSwitching),
                    GuideLink(title: "Lyca: transfer your number", url: SupportLinks.lycaPortInGuide),
                    GuideLink(title: "Lyca: port-in form", url: SupportLinks.lycaPortInForm)]
        ),
        Guide(
            id: "esim",
            title: "eSIM activation explained",
            summary: "How eSIM installation works on iPhone and what to verify first.",
            symbol: "simcard.fill",
            sections: [
                GuideSection(heading: "Check first", bullets: [
                    "The app labels eSIM support exactly as the provider describes it. 'Advertised by provider' is not a guarantee for a specific number.",
                    "Ask the provider to confirm eSIM availability for the exact VIP number before purchase.",
                    "Make sure your iPhone is carrier-unlocked. A locked phone cannot install another network's eSIM."
                ]),
                GuideSection(heading: "Install", bullets: [
                    "Request the eSIM from your network and follow their official activation instructions.",
                    "On iPhone, open Settings > Cellular > Add eSIM and scan the provider's QR code or use their activation link.",
                    "Label the line (for example 'VIP') and choose it for calls, SMS and data as needed.",
                    "Keep your previous SIM active until the new number is confirmed working."
                ]),
                GuideSection(heading: "Lyca eSIM", bullets: [
                    "Lyca publishes its own eSIM activation flow. Use it rather than third-party instructions.",
                    "If the QR code expires, request a new eSIM from Lyca support; do not reuse an old code.",
                    "This app links to Lyca's guidance and never installs or activates a SIM itself."
                ])
            ],
            links: [GuideLink(title: "Lyca eSIM", url: SupportLinks.lycaESIM),
                    GuideLink(title: "Lyca eSIM activation guide", url: SupportLinks.lycaESIMActivation)]
        ),
        Guide(
            id: "verify-service",
            title: "Verify SMS, voice and portability",
            summary: "Provider claims versus checks you can perform yourself.",
            symbol: "antenna.radiowaves.left.and.right",
            sections: [
                GuideSection(heading: "What this app can verify", bullets: [
                    "That the listing exists live in the provider's public inventory.",
                    "The listing's published number, price, network and availability flag.",
                    "The provider's own statements about eSIM and number portability."
                ]),
                GuideSection(heading: "What only the provider can verify", bullets: [
                    "That the specific number can receive SMS and calls on their network.",
                    "That the number can be ported out later, and any restrictions attached to it.",
                    "That the number can be issued as an eSIM for your device.",
                    "Delivery times and activation timelines."
                ]),
                GuideSection(heading: "Practical checks", bullets: [
                    "Ask the provider for written confirmation that SMS and voice work on the number.",
                    "Ask whether the number has any premium-rate or barred-call restrictions.",
                    "After activation, test an inbound SMS, an outbound call and mobile data.",
                    "Keep written evidence of the provider's claims in case of a dispute."
                ])
            ],
            links: [GuideLink(title: "Ofcom switching guidance", url: SupportLinks.ofcomSwitching)]
        ),
        Guide(
            id: "evidence",
            title: "How sources are verified",
            summary: "The methodology behind every live offer in this app.",
            symbol: "doc.text.magnifyingglass",
            sections: [
                GuideSection(heading: "Live sources only", bullets: [
                    "Every result comes from a query made at search time against the provider's public site or public storefront API.",
                    "No bundled sample inventory, placeholder numbers or invented prices are used anywhere.",
                    "If a source fails, the app shows the error and does not substitute cached or fabricated results."
                ]),
                GuideSection(heading: "Source-by-source", bullets: [
                    "NumbersMarket and GoldNumbers4You are Shopify storefronts; the app uses their public search suggest endpoint and follows each product link.",
                    "1pMobile is searched through its official Gold Numbers form; the app parses only the returned official listings.",
                    "Provider pages that block bots (HTTP 403) are reported honestly as blocked, with a browser link."
                ]),
                GuideSection(heading: "What is not claimed", bullets: [
                    "The app does not test SMS, voice or portability itself.",
                    "The app does not guarantee stock, price or delivery; those remain the provider's responsibility.",
                    "The app has no partnership with the providers and does not process payments."
                ])
            ],
            links: [GuideLink(title: "Ofcom: switching provider", url: SupportLinks.ofcomSwitching)]
        )
    ]
}

struct GuidesView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                VNFBackground()
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(GuideLibrary.guides) { guide in
                            NavigationLink {
                                GuideDetailView(guide: guide)
                            } label: {
                                guideRow(guide)
                            }
                            .buttonStyle(.plain)
                        }
                        VNFCard {
                            Link(destination: SupportLinks.ofcomSwitching) {
                                HStack {
                                    Image(systemName: "building.columns.fill")
                                        .foregroundStyle(VNFTheme.gold)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Ofcom switching guidance")
                                            .font(.system(size: 14, weight: .bold, design: .rounded))
                                            .foregroundStyle(VNFTheme.textPrimary)
                                        Text("Official UK rules for keeping your number.")
                                            .font(VNFTheme.body(12))
                                            .foregroundStyle(VNFTheme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "arrow.up.right")
                                        .foregroundStyle(VNFTheme.cyan)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Guides")
            .toolbarBackground(VNFTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func guideRow(_ guide: Guide) -> some View {
        VNFCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: guide.symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(VNFTheme.cyan)
                    .frame(width: 34, height: 34)
                    .background(VNFTheme.cyan.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(guide.title)
                        .font(VNFTheme.heading(16))
                        .foregroundStyle(VNFTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                    Text(guide.summary)
                        .font(VNFTheme.body(12))
                        .foregroundStyle(VNFTheme.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }
}

import SwiftUI

enum GuideCatalog {
    static let all: [Guide] = [
        Guide(
            id: "verification",
            title: "How zero-cost verification works",
            summary: "The five states, the eligibility gate, and why only Verified Free enters results.",
            systemImage: "checkmark.shield",
            sections: [
                GuideSection(
                    id: "states",
                    heading: "Five honest states",
                    body: "Verified Free means every check passed with current official evidence. Conditional means an eligibility rule still applies. Unverified means the evidence is incomplete or conflicting. Expired means the 30-day evidence window has passed. Rejected means official terms require payment or another exclusion applies."
                ),
                GuideSection(
                    id: "gate",
                    heading: "The gate runs in the data layer",
                    body: "The eligibility engine checks cost, activation, card requirements, trial status, permanence and number type before an offer can reach the repository. The interface cannot promote an offer that the engine rejected."
                ),
                GuideSection(
                    id: "listing",
                    heading: "Only one state is listed",
                    body: "Conditional, Unverified, Expired and Rejected offers are never mixed into search results. They remain visible only in the provider evidence register so the decision can be audited."
                )
            ],
            showsLycaHandoff: false
        ),
        Guide(
            id: "free-sim-reality",
            title: "Why most free SIM offers fail",
            summary: "A free plastic SIM is not the same as a free mobile number.",
            systemImage: "simcard.2",
            sections: [
                GuideSection(
                    id: "activation",
                    heading: "Activation usually needs money",
                    body: "A SIM can be posted at no charge while the number remains unusable until a top-up, bundle or monthly plan is paid. If activation requires a payment, the offer fails the zero-cost test."
                ),
                GuideSection(
                    id: "card",
                    heading: "Card details and trials",
                    body: "Free trials commonly require card details and auto-renewal. A trial does not provide a permanent zero-cost number, so trial-only offers are rejected even when the first period costs nothing."
                ),
                GuideSection(
                    id: "eligibility",
                    heading: "Eligibility-restricted schemes",
                    body: "Charity or social-tariff schemes can be genuinely free for eligible people, but they are conditional. They are recorded as Conditional and never presented as generally available inventory."
                )
            ],
            showsLycaHandoff: false
        ),
        Guide(
            id: "lyca-porting",
            title: "Port a number with Lyca Connect",
            summary: "PAC basics, the replacement warning, and the handoff to the companion app.",
            systemImage: "arrow.triangle.2.circlepath",
            sections: [
                GuideSection(
                    id: "pac",
                    heading: "Get a PAC first",
                    body: "Text PAC to 65075 from the number you want to keep. The code is valid for 30 days. A PAC authorises a port; it does not guarantee that a particular number is available."
                ),
                GuideSection(
                    id: "replace",
                    heading: "Porting normally replaces a line",
                    body: "If you port a number onto a Lyca line, the existing number on that line is normally replaced. Confirm your intention before starting and back up anything tied to the old number."
                ),
                GuideSection(
                    id: "limits",
                    heading: "No automatic action",
                    body: "This app opens Lyca Connect but never submits a port or activates an eSIM. Complete the process directly with Lyca Mobile and verify the result in the Lyca app."
                )
            ],
            showsLycaHandoff: true
        ),
        Guide(
            id: "patterns",
            title: "Patterns are not inventory",
            summary: "Masked examples illustrate memorable shapes without inventing availability.",
            systemImage: "textformat.abc",
            sections: [
                GuideSection(
                    id: "masked",
                    heading: "Middle digits are always hidden",
                    body: "Every pattern example on the Search screen is masked and labelled as a pattern example. It is not a real number, not a listing, and not evidence that such a number is available."
                ),
                GuideSection(
                    id: "allocation",
                    heading: "Allocations are not availability",
                    body: "Ofcom numbering data shows which ranges are allocated to operators. It does not show whether an individual number is free, so the app never converts an allocation into an available listing."
                )
            ],
            showsLycaHandoff: false
        ),
        Guide(
            id: "shared-numbers",
            title: "Avoid shared and temporary numbers",
            summary: "Public SMS inboxes, VoIP aliases and recycled numbers create real risks.",
            systemImage: "person.2.slash",
            sections: [
                GuideSection(
                    id: "public",
                    heading: "Public and shared numbers",
                    body: "Public SMS receive sites and shared inboxes expose verification codes to other people. Numbers used by many people can break account recovery and privacy, so they are excluded."
                ),
                GuideSection(
                    id: "voip",
                    heading: "VoIP and temporary services",
                    body: "Temporary, disposable, recycled or VoIP-only numbers are not permanent UK mobile numbers and are rejected by the eligibility engine."
                )
            ],
            showsLycaHandoff: false
        ),
        Guide(
            id: "evidence",
            title: "Evidence and freshness",
            summary: "What counts as proof, how long it lasts, and what the app refuses to claim.",
            systemImage: "doc.text.magnifyingglass",
            sections: [
                GuideSection(
                    id: "sources",
                    heading: "Official sources only",
                    body: "Evidence comes from official provider help, terms and offer pages. Quotes are summarised so the decision can be reproduced without scraping paid inventory or bypassing bot protection."
                ),
                GuideSection(
                    id: "freshness",
                    heading: "Thirty-day validity",
                    body: "A positive or conditional claim expires after 30 days without re-checking. Stale evidence is shown as Expired and cannot qualify a number."
                ),
                GuideSection(
                    id: "honesty",
                    heading: "No invented availability",
                    body: "If no provider passes, the results area stays empty and explains why. An empty result is the correct outcome when the evidence does not support a zero-cost number."
                )
            ],
            showsLycaHandoff: false
        )
    ]
}

struct GuidesView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 12)], spacing: 12) {
                        ForEach(GuideCatalog.all) { guide in
                            NavigationLink(value: guide) {
                                VNFCard {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Image(systemName: guide.systemImage)
                                            .font(.system(size: 22, weight: .semibold))
                                            .foregroundStyle(VNFTheme.cyan)
                                        Text(guide.title)
                                            .font(VNFTheme.heading(17))
                                            .foregroundStyle(VNFTheme.textPrimary)
                                            .multilineTextAlignment(.leading)
                                        Text(guide.summary)
                                            .font(VNFTheme.body(12))
                                            .foregroundStyle(VNFTheme.textSecondary)
                                            .multilineTextAlignment(.leading)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(VNFBackground())
            .navigationTitle("Guides")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Guide.self) { guide in
                GuideDetailView(guide: guide)
            }
        }
    }
}

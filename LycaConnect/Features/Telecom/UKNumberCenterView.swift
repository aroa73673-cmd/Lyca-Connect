import SwiftUI

struct UKNumberCenterView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("UK Numbers")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("United Kingdom only. Every number handled here is +44. The module is built around genuinely free routes; no number or SMS is ever simulated.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                LCSectionHeader(title: "Number types")
                LCBulletRow(text: "Public / shared: free UK numbers that anyone can read (ASMS free tier). Use for low-stakes one-time codes.")
                LCBulletRow(text: "Private / dedicated: a number only you control; at zero cost this is not available, so private routes are not offered here.")
                LCBulletRow(text: "Temporary: disposable numbers for short verification windows.")
                LCBulletRow(text: "Carrier-issued: numbers and eSIM profiles issued by a UK carrier through a free trial (Vodafone Network Trial).")
                LCBulletRow(text: "Unverified: offers that have not been re-checked against current terms; they are labelled, not recommended.")

                LCSectionHeader(title: "Free number route")
                LCStatusBadge(title: "ASMS — Free UK numbers", color: LCColors.success)
                Text(TelecomCatalog.smsProviders[0].description)
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)
                LCBulletRow(text: "Free public UK number, real +44 mobile receiving SMS, no signup, no card, no registration.")
                LCBulletRow(text: "Shared inbox: incoming messages are visible to anyone viewing the number page; not for sensitive use.")

                LCSectionHeader(title: "Free eSIM route")
                LCStatusBadge(title: "Vodafone UK Network Trial", color: LCColors.success)
                Text(TelecomCatalog.eSIMOffers.first { $0.id == "vodafone-uk-trial" }?.eligibilityNote ?? "")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)

                LCSectionHeader(title: "Activation workflow")
                LCStepRow(number: 1, text: "Choose a legitimate free route: a shared UK SMS number or a free eSIM trial.")
                LCStepRow(number: 2, text: "Complete the zero-cost step with the provider (no payment, no subscription).")
                LCStepRow(number: 3, text: "Use the number or eSIM for the intended verification or connectivity need.")
                LCStepRow(number: 4, text: "Read the result through the supported provider flow (browser handoff or eSIM install).")
                LCStepRow(number: 5, text: "Cancel or let a free trial end; never activate a paid offer.")

                LCButton(title: "Open ASMS Free UK Numbers", style: .primary) {
                    if let url = URL(string: TelecomCatalog.smsProviders[0].officialUrl ?? "") {
                        openURL(url)
                    }
                }
                .padding(.top, 4)
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("UK Numbers")
    }
}

import SwiftUI

struct SmsHubView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("SMS Hub")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Real SMS receiving through genuinely free UK routes. Nothing here is simulated; the free public-number route reads messages through the provider's own flow.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                LCSectionHeader(title: "Free provider: ASMS — Free UK numbers")
                Text(TelecomCatalog.smsProviders[0].description)
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)
                LCBulletRow(text: "Shared public UK numbers (+44) that receive SMS in real time; no signup, no card, no registration required.")
                LCBulletRow(text: "Use a number for a one-time verification code, then read the message on the number page.")
                LCBulletRow(text: "Messages on shared numbers are visible to everyone viewing the page; not for sensitive use.")
                LCBulletRow(text: "Private / dedicated numbers exist at other providers, but they are paid; the zero-cost module does not offer them.")

                LCSectionHeader(title: "How to use")
                LCStepRow(number: 1, text: "Open the ASMS UK free numbers page in the in-app browser.")
                LCStepRow(number: 2, text: "Pick a free UK number and copy its +44 number.")
                LCStepRow(number: 3, text: "Use that number for the service that asked for SMS verification.")
                LCStepRow(number: 4, text: "Return to the number page and read the arriving code; copy the OTP when needed.")
                LCStepRow(number: 5, text: "Repeat with another number if a number is busy or blocked by the receiving service.")

                LCSectionHeader(title: "Privacy")
                LCBulletRow(text: "Public inboxes are shared; never use them for banking, financial services, government, sensitive accounts or password recovery.")
                LCBulletRow(text: "Lyca Connect cannot read these inboxes itself at zero cost; the integration opens the provider flow in-app.")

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
        .navigationTitle("SMS Hub")
    }
}

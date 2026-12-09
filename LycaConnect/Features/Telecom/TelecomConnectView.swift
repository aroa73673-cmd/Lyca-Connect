import SwiftUI

struct TelecomConnectView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Number + eSIM Connection")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Unified zero-cost workflow: a UK number for SMS plus a free eSIM for data, or a single carrier-issued trial that carries number, calls and SMS.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                LCSectionHeader(title: "Free number + free eSIM data")
                LCBulletRow(text: "Shared free UK SMS number (ASMS) for one-time verification codes.")
                LCBulletRow(text: "Free eSIM data trial (Fuse, co:sim, Bitrefill, IQ, Nomad, StayConnected, 99eSIM) for connectivity; data-only.")
                LCStepRow(number: 1, text: "Open the free UK number page and the chosen free eSIM trial.")
                LCStepRow(number: 2, text: "Use the UK number for SMS verification on the target service.")
                LCStepRow(number: 3, text: "Install the free eSIM and use it for data while keeping the existing line for calls/SMS.")

                LCSectionHeader(title: "Carrier-issued trial")
                Text(TelecomCatalog.eSIMOffers.first { $0.id == "vodafone-uk-trial" }?.eligibilityNote ?? "")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
                LCBulletRow(text: "Vodafone UK Network Trial bundles UK data, minutes and texts in one eSIM; free for eligible new customers.")

                LCSectionHeader(title: "Boundaries")
                LCBulletRow(text: "iOS does not allow apps to install an eSIM without the carrier-supported flow; the app uses official handoff pages.")
                LCBulletRow(text: "Public numbers are shared; private numbers are not offered at zero cost.")
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Connect Number + eSIM")
    }
}

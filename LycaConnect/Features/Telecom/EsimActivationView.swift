import SwiftUI

struct EsimActivationView: View {
    @Environment(\.openURL) private var openURL
    @State private var selectedOfferId: String = TelecomCatalog.eSIMOffers.first?.id ?? ""

    var selectedOffer: TelecomEsimOffer? {
        TelecomCatalog.eSIMOffers.first { $0.id == selectedOfferId } ?? TelecomCatalog.eSIMOffers.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("eSIM Activation")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)

                if let offer = selectedOffer {
                    Text(offer.name)
                        .font(.subheadline.bold())
                        .foregroundStyle(LCColors.textPrimary)
                    Text(offer.activationNotes)
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                    Text(offer.eligibilityNote)
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)

                    LCSectionHeader(title: "Activation steps")
                    switch offer.id {
                    case "fuse-free-trial":
                        LCStepRow(number: 1, text: "Check that the device is eSIM capable (iPhone XS or newer).")
                        LCStepRow(number: 2, text: "Open the official free-trial page and sign up; no charge during trial.")
                        LCStepRow(number: 3, text: "Receive the eSIM QR by email and install it through the iOS eSIM flow.")
                        LCStepRow(number: 4, text: "Let the trial run; cancel before day 7 if you do not want it to roll into a paid plan.")
                    case "vodafone-uk-trial":
                        LCStepRow(number: 1, text: "Confirm you are a new UK mobile customer eligible for the free trial.")
                        LCStepRow(number: 2, text: "Confirm the device is eSIM capable and located in the UK when ordering.")
                        LCStepRow(number: 3, text: "Order the free Pay-as-you-go Plus eSIM trial through My Vodafone or the web.")
                        LCStepRow(number: 4, text: "Activate through My Vodafone / iOS eSIM flow; trial lasts 7 days from order completion.")
                        LCStepRow(number: 5, text: "Do not use the number for anything requiring a private line; the trial is not privately owned.")
                    default:
                        LCStepRow(number: 1, text: "Open the official activation page and follow the provider's current instructions.")
                        LCStepRow(number: 2, text: "Install any eSIM through Apple's supported flow (Quick Start / QR / manual SM-DP).")
                        LCStepRow(number: 3, text: "Confirm the offer is genuinely free before activation; paid offers are never surfaced here.")
                    }

                    Button {
                        if let url = URL(string: offer.activationUrl) {
                            openURL(url)
                        }
                    } label: {
                        Text("Open official activation page")
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(LCColors.cardElevated)
                            .foregroundStyle(LCColors.textPrimary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("eSIM Activation")
    }
}

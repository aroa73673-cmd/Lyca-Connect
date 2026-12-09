import SwiftUI

struct EsimDiscoveryView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Free eSIM Discovery")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Genuinely free UK eSIM offers surfaced by Lyca Connect. Paid offers are excluded by the absolute zero-cost requirement.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                ForEach(TelecomCatalog.zeroCostOffers) { offer in
                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "sim.card")
                                    .foregroundStyle(LCColors.cyan)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(offer.name)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(LCColors.textPrimary)
                                    Text(offer.provider)
                                        .font(.caption)
                                        .foregroundStyle(LCColors.textSecondary)
                                }
                                Spacer(minLength: 0)
                                LCStatusBadge(title: offer.kind.rawValue, color: offer.kind == .free ? LCColors.success : LCColors.warning)
                            }
                            Text(offer.dataAllowance)
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                            if let validity = offer.validityDays {
                                Text("Validity: \(validity) days")
                                    .font(.footnote)
                                    .foregroundStyle(LCColors.textSecondary)
                            }
                            Text(offer.eligibilityNote)
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                            Text(offer.activationNotes)
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                            if offer.includesCallsAndSms || offer.includesPhoneNumber {
                                Text("Includes calls/SMS or a phone number where offered by the trial.")
                                    .font(.footnote)
                                    .foregroundStyle(LCColors.textSecondary)
                            }
                        }
                    }
                    .padding(12)
                    .background(LCColors.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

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
        .navigationTitle("Free eSIM Discovery")
    }
}

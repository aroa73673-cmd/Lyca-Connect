import SwiftUI

struct HelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Help & Support")
                    .font(LCTypography.largeTitle())
                faq(question: "Why can't I see signal strength?",
                    answer: "iOS does not expose signal strength to third-party apps. Lyca Connect shows an honest “Not available on iOS” instead of inventing a number.")
                faq(question: "Why can't the app turn on my hotspot?",
                    answer: "iOS does not allow apps to control Personal Hotspot. Use the step-by-step guide in the Hotspot tab and the Open Settings button.")
                faq(question: "Why is there no total data usage?",
                    answer: "iOS does not share total cellular usage with apps. Analytics shows only data from speed tests you ran, plus usage figures you enter manually.")
                faq(question: "How much data does a speed test use?",
                    answer: "The download test uses about 25 MB and the upload test about 10 MB. The app asks you to confirm before each test.")
                faq(question: "Does the app log into my Lyca account?",
                    answer: "No. The app never logs into any Lyca account and never asks for Lyca credentials. Plan details are entered by you.")
                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Contact Lyca support")
                        Text("For questions about your Lyca plan, tethering or your account, please contact Lyca support via lycamobile.co.uk.")
                            .font(.body)
                            .foregroundStyle(LCColors.textSecondary)
                    }
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .foregroundStyle(LCColors.textPrimary)
        .navigationTitle("Help & Support")
    }

    private func faq(question: String, answer: String) -> some View {
        LCCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(question).font(.headline)
                Text(answer).font(.body).foregroundStyle(LCColors.textSecondary)
            }
        }
    }
}

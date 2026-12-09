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
                    answer: "You choose a size before each test. Small uses about 2 MB download and 1 MB upload, medium about 10 MB and 5 MB, and large about 25 MB and 10 MB. The app shows a data estimate and asks for approval before any test runs.")
                faq(question: "What is Plan Assistant?",
                    answer: "It stores plan details you enter, shows your contract's billing cycles and estimates cycle data use from speed tests you ran plus usage you typed in. It is not carrier billing, and it never logs into Lyca.")
                faq(question: "Does unlimited data mean unlimited hotspot?",
                    answer: "Not necessarily. A plan can describe phone data as unlimited while hotspot tethering has its own allowance, speed limit or exclusion. Check your Lyca plan terms; Lyca Connect cannot read them.")
                faq(question: "How do Shortcuts and widgets work?",
                    answer: "Built-in App Intents let Shortcuts and Siri run diagnostics, show the last measured speed or open a tool. Widgets show the last snapshot saved by the app. iOS controls widget refresh timing, and speed tests always need your approval.")
                faq(question: "Is Sorani Kurdish supported?",
                    answer: "Yes. Switch between English and Sorani Kurdish in More > Language. Core screens are translated where strings are available; technical and diagnostic details may remain in English.")
                faq(question: "Can Lyca Connect block ads, run a firewall or scan for malware?",
                    answer: "No. The app does not include a firewall, VPN, ad blocker or malware scanner and does not claim to. Its security checks are real DNS and HTTPS reachability checks.")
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

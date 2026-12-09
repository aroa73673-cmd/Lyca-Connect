import SwiftUI

/// First-launch onboarding: 5 pages, skippable, accessible.
struct OnboardingView: View {
    let onComplete: () -> Void
    @State private var page = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pages: [OnboardingPage] = [
        OnboardingPage(icon: "antenna.radiowaves.left.and.right", title: "Your network, at a glance",
                       body: "Lyca Connect shows your connection status, carrier details and real speed-test results — all on your device."),
        OnboardingPage(icon: "lock.shield", title: "What the app can — and can't — see",
                       body: "iOS does not share signal strength, hotspot state, connected devices or total data usage with apps. This app never invents those numbers — it tells you honestly when something is not available on iOS."),
        OnboardingPage(icon: "personalhotspot", title: "Personal Hotspot, guided",
                       body: "Apps cannot switch Personal Hotspot on or off. Lyca Connect walks you through turning it on in Settings and connecting your Mac and iPad."),
        OnboardingPage(icon: "laptopcomputer.and.ipad", title: "Connect your Mac and iPad",
                       body: "Share your iPhone's cellular internet over Wi-Fi, Bluetooth or USB. The Hotspot tab has step-by-step instructions for each."),
        OnboardingPage(icon: "chart.bar", title: "Honest limits",
                       body: "Speed results come only from tests you run yourself. Usage totals come only from those tests or numbers you enter manually. Nothing is guessed, and no data leaves your device except the speed-test servers.")
    ]

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button("Skip") { onComplete() }
                    .foregroundStyle(LCColors.cyan)
                    .accessibilityLabel("Skip onboarding")
                    .accessibilityIdentifier("onboarding.skip")
            }
            .padding()

            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { index in
                    VStack(spacing: 20) {
                        Image(systemName: pages[index].icon)
                            .font(.system(size: 64))
                            .foregroundStyle(LCColors.brandGradient)
                            .padding(.top, 40)
                        Text(pages[index].title)
                            .font(LCTypography.title())
                            .multilineTextAlignment(.center)
                        Text(pages[index].body)
                            .font(.body)
                            .foregroundStyle(LCColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .animation(reduceMotion ? nil : .easeInOut, value: page)

            LCButton(title: page == pages.count - 1 ? "Get Started" : "Next", style: .primary) {
                if page == pages.count - 1 {
                    onComplete()
                } else {
                    page += 1
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .foregroundStyle(LCColors.textPrimary)
    }
}

private struct OnboardingPage {
    let icon: String
    let title: String
    let body: String
}

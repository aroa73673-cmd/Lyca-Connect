import SwiftUI

/// First-launch onboarding: skippable, accessible, and honest about iOS limits.
struct OnboardingView: View {
    let onComplete: () -> Void
    @State private var page = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pages: [OnboardingPage] = [
        OnboardingPage(icon: "antenna.radiowaves.left.and.right", title: "Your network, at a glance",
                       body: "Lyca Connect shows your connection status, carrier details and real speed-test results — all on your device."),
        OnboardingPage(icon: "lock.shield", title: "What the app can — and can't — see",
                       body: "iOS does not share signal strength, hotspot state, connected devices or total data usage with apps. This app never invents those numbers — it tells you honestly when something is not available on iOS."),
        OnboardingPage(icon: "waveform.path.ecg", title: "Smart tools that stay honest",
                       body: "Network Intelligence records measured uptime and diagnostics while the app runs. Connection Advisor checks connectivity, internet, DNS and HTTPS — and clearly marks anything that is guidance rather than measurement."),
        OnboardingPage(icon: "calendar.badge.clock", title: "Plan and data, without guessing",
                       body: "Plan Assistant keeps your plan details and billing cycle on this device. Usage figures come only from tests you ran or numbers you entered — never from a hidden carrier lookup."),
        OnboardingPage(icon: "personalhotspot", title: "Personal Hotspot, guided",
                       body: "Apps cannot switch Personal Hotspot on or off. Lyca Connect walks you through turning it on in Settings and connecting your Mac, iPad or another iPhone."),
        OnboardingPage(icon: "laptopcomputer.and.ipad", title: "Connect your Mac and iPad",
                       body: "Share your iPhone's cellular internet over Wi-Fi, Bluetooth or USB. Multi-Device Setup has step-by-step instructions for each method."),
        OnboardingPage(icon: "wand.and.stars", title: "Shortcuts, widgets and two languages",
                       body: "Use App Intents with Siri and Shortcuts, add a Home Screen widget, and switch the working language between English and Sorani Kurdish in More."),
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
            .onChange(of: page) { _, _ in
                Haptics.impact(.soft)
            }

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

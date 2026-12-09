import SwiftUI

struct HotspotView: View {
    @StateObject private var viewModel = HotspotViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Hotspot Center")
                        .font(LCTypography.largeTitle())
                        .foregroundStyle(LCColors.textPrimary)

                    LCUnavailableView(
                        title: "Hotspot status",
                        explanation: "Check in Settings — iOS does not expose hotspot state to apps. This app cannot tell whether Personal Hotspot is on, and it cannot show connected devices."
                    )

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Why the app can't switch it on")
                            Text("iOS does not allow any third-party app to turn Personal Hotspot on or off. You switch it on yourself in Settings — this guide shows you how.")
                                .font(.body)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Turn on Personal Hotspot")
                            step(number: 1, text: "Open Settings on your iPhone.")
                            step(number: 2, text: "Tap Personal Hotspot.")
                            step(number: 3, text: "Turn on Allow Others to Join.")
                            step(number: 4, text: "Note the Wi-Fi password shown — your Mac and iPad will need it.")
                            LCButton(title: "Open Settings", style: .primary) {
                                viewModel.openSettings()
                            }
                            .padding(.top, 4)
                            Text("This opens the Settings app. Then tap Personal Hotspot.")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textMuted)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Connect your Mac")
                            step(number: 1, text: "On your Mac, click the Wi-Fi icon in the menu bar.")
                            step(number: 2, text: "Choose your iPhone's name from the network list.")
                            step(number: 3, text: "Enter the hotspot Wi-Fi password from your iPhone.")
                            Text("You can also connect over Bluetooth (pair in Bluetooth settings) or USB (plug in with a cable and trust the computer).")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Connect your iPad")
                            step(number: 1, text: "On your iPad, open Settings > Wi-Fi.")
                            step(number: 2, text: "Choose your iPhone's name from the network list.")
                            step(number: 3, text: "Enter the hotspot Wi-Fi password from your iPhone.")
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Troubleshooting")
                            bullet("If your iPhone's name doesn't appear, turn Personal Hotspot off and on again.")
                            bullet("Make sure Allow Others to Join is on.")
                            bullet("Keep your iPhone unlocked and nearby while connecting.")
                            bullet("If Wi-Fi doesn't work, try Bluetooth or a USB cable.")
                            bullet("Restart your iPhone if the hotspot still doesn't appear.")
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "About tethering")
                            Text("Tethering (sharing your mobile data over Personal Hotspot) is governed by the terms of your Lyca plan. This app does not know your contract terms. If you are unsure whether tethering is included in your plan, please check your plan details or contact Lyca support via lycamobile.co.uk.")
                                .font(.body)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }
                }
                .padding()
            }
            .background(LCColors.background)
        }
    }

    private func step(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.headline)
                .frame(width: 28, height: 28)
                .background(LCColors.brandGradient)
                .foregroundStyle(.white)
                .clipShape(Circle())
            Text(text)
                .font(.body)
                .foregroundStyle(LCColors.textPrimary)
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•").foregroundStyle(LCColors.cyan)
            Text(text).font(.body).foregroundStyle(LCColors.textPrimary)
        }
    }
}

import SwiftUI

struct MultiDeviceSetupView: View {
    private let methods: [GuideSection] = [
        ContentLibrary.wifiGuide,
        ContentLibrary.bluetoothGuide,
        ContentLibrary.usbGuide
    ]

    private let devices: [GuideSection] = [
        ContentLibrary.macGuide,
        ContentLibrary.ipadGuide,
        ContentLibrary.iphoneGuide
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Multi-Device Setup")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Guided steps for sharing this iPhone's connection. iOS does not let apps control Personal Hotspot or list connected devices, so these are instructions, not live control.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Before you start")
                        ForEach(Array(ContentLibrary.hotspotActivationSteps.enumerated()), id: \.offset) { item in
                            LCStepRow(number: item.offset + 1, text: item.element)
                        }
                    }
                }

                LCSectionHeader(title: "Choose a connection method")
                ForEach(methods) { guide in
                    guideCard(guide)
                }

                LCSectionHeader(title: "Connect a device")
                ForEach(devices) { guide in
                    guideCard(guide)
                }

                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Troubleshooting")
                        ForEach(Array(ContentLibrary.multiDeviceTroubleshooting.enumerated()), id: \.offset) { item in
                            LCBulletRow(text: item.element)
                        }
                    }
                }

                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Plan and tethering honesty")
                        ForEach(ContentLibrary.carrierPolicy) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(LCColors.textPrimary)
                                Text(item.body)
                                    .font(.footnote)
                                    .foregroundStyle(LCColors.textSecondary)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Multi-Device Setup")
    }

    private func guideCard(_ guide: GuideSection) -> some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: guide.title)
                ForEach(Array(guide.steps.enumerated()), id: \.offset) { item in
                    LCStepRow(number: item.offset + 1, text: item.element)
                }
                if let footnote = guide.footnote {
                    Text(footnote)
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
            }
        }
    }
}

import SwiftUI

struct HotspotView: View {
    @StateObject private var viewModel = HotspotViewModel()
    @AppStorage("hotspotConfirmedOn") private var confirmedOn = false
    @AppStorage("hotspotPasswordChecked") private var passwordChecked = false
    @AppStorage("hotspotPreferredMethod") private var preferredMethod = "Wi-Fi"
    @AppStorage("hotspotSetupNotes") private var setupNotes = ""
    @State private var tetheringPolicy: TetheringPolicy = .unknown

    private let methods = ["Wi-Fi", "Bluetooth", "USB"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Hotspot Center")
                        .font(LCTypography.largeTitle())
                        .foregroundStyle(LCColors.textPrimary)
                    Text("A guided control center for Personal Hotspot. iOS keeps the on/off switch and connected-device list private to Settings, so the app guides you instead of pretending to control them.")
                        .font(.body)
                        .foregroundStyle(LCColors.textSecondary)

                    LCUnavailableView(
                        title: "Hotspot status",
                        explanation: "Check in Settings — iOS does not expose hotspot state to apps. This app cannot tell whether Personal Hotspot is on, and it cannot show connected devices."
                    )

                    manualChecklistCard
                    quickStartCard
                    methodCard
                    securityCard
                    troubleshootingCard
                    tetheringCard
                }
                .padding()
            }
            .background(LCColors.background)
            .onAppear {
                tetheringPolicy = PlanStore.shared.profile.tetheringPolicy
            }
        }
    }

    private var manualChecklistCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 10) {
                LCSectionHeader(title: "Your checklist")
                Text("These are confirmations you tap, not measurements. The app cannot verify them.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
                Toggle("Personal Hotspot is switched on in Settings", isOn: $confirmedOn)
                Toggle("I set a strong hotspot password", isOn: $passwordChecked)
                ProgressView(value: checklistProgress)
                    .tint(LCColors.cyan)
                Text(checklistProgress == 1 ? "Checklist complete." : "\(Int(checklistProgress * 100))% confirmed")
                    .font(.caption)
                    .foregroundStyle(LCColors.textSecondary)
                Picker("Preferred method", selection: $preferredMethod) {
                    ForEach(methods, id: \.self) { method in
                        Text(method).tag(method)
                    }
                }
                .pickerStyle(.segmented)
                TextField("Setup notes (optional)", text: $setupNotes, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...4)
            }
        }
    }

    private var quickStartCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Turn on Personal Hotspot")
                ForEach(Array(ContentLibrary.hotspotActivationSteps.prefix(4).enumerated()), id: \.offset) { item in
                    LCStepRow(number: item.offset + 1, text: item.element)
                }
                LCButton(title: "Open Settings", style: .primary) {
                    viewModel.openSettings()
                }
                .padding(.top, 4)
                Text("This opens the Settings app. Then tap Personal Hotspot.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
    }

    private var methodCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Connect using \(preferredMethod)")
                let guide = guideForPreferredMethod
                ForEach(Array(guide.steps.enumerated()), id: \.offset) { item in
                    LCStepRow(number: item.offset + 1, text: item.element)
                }
                if let footnote = guide.footnote {
                    Text(footnote)
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
                NavigationLink(destination: MultiDeviceSetupView()) {
                    Label("Open Multi-Device Setup", systemImage: "laptopcomputer.and.iphone")
                        .font(.footnote.bold())
                        .foregroundStyle(LCColors.cyan)
                }
                .padding(.top, 2)
            }
        }
    }

    private var securityCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 10) {
                LCSectionHeader(title: "Hotspot security")
                ForEach(ContentLibrary.hotspotSecurity.prefix(3)) { item in
                    VStack(alignment: .leading, spacing: 3) {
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

    private var troubleshootingCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Troubleshooting")
                ForEach(Array(ContentLibrary.hotspotTroubleshooting.enumerated()), id: \.offset) { item in
                    LCBulletRow(text: item.element)
                }
            }
        }
    }

    private var tetheringCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Plan and tethering")
                Text(tetheringPolicy.explanation)
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)
                NavigationLink(destination: PlanAssistantView()) {
                    Label("Open Plan Assistant", systemImage: "calendar.badge.clock")
                        .font(.footnote.bold())
                        .foregroundStyle(LCColors.cyan)
                }
                Text("iOS does not tell apps whether your Lyca plan includes tethering, and this app cannot see connected devices or their traffic.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
    }

    private var checklistProgress: Double {
        var value = 0.0
        if confirmedOn { value += 0.5 }
        if passwordChecked { value += 0.5 }
        return value
    }

    private var guideForPreferredMethod: GuideSection {
        switch preferredMethod {
        case "Bluetooth": return ContentLibrary.bluetoothGuide
        case "USB": return ContentLibrary.usbGuide
        default: return ContentLibrary.wifiGuide
        }
    }
}

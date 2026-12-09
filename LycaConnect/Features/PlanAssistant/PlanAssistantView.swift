import SwiftUI

struct PlanAssistantView: View {
    @State private var draft: PlanProfile = .defaultProfile()
    @State private var savedMessage: String?
    @State private var reminderStatus: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Plan Assistant")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Plan details and usage figures here are entered by you or measured by this app. Lyca Connect never logs into Lyca and never reads your bill or allowance.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                detailsCard
                cycleCard
                usageCard
                policyCard

                LCButton(title: "Save Plan", style: .primary) {
                    save()
                }
                if let savedMessage {
                    Text(savedMessage)
                        .font(.footnote)
                        .foregroundStyle(LCColors.success)
                }
                if let reminderStatus {
                    Text(reminderStatus)
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }
                Button("Reset unsaved changes") {
                    draft = PlanStore.shared.profile
                    savedMessage = nil
                    reminderStatus = nil
                }
                .font(.footnote)
                .foregroundStyle(LCColors.cyan)
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Plan Assistant")
        .onAppear {
            draft = PlanStore.shared.profile
        }
    }

    private var detailsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 12) {
                LCSectionHeader(title: "Plan details")
                TextField("Plan name", text: $draft.planName)
                    .textFieldStyle(.roundedBorder)
                DatePicker("Contract start", selection: $draft.contractStartDate,
                           displayedComponents: .date)
                Stepper("Contract length: \(draft.contractMonths) months",
                        value: $draft.contractMonths, in: 1...60)
                Toggle("Phone data described as unlimited", isOn: $draft.unlimitedData)
                Picker("Tethering", selection: $draft.tetheringPolicy) {
                    ForEach(TetheringPolicy.allCases) { policy in
                        Text(policy.title).tag(policy)
                    }
                }
                Text(draft.tetheringPolicy.explanation)
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
                Toggle("Monthly cycle reminder", isOn: $draft.renewalReminders)
                Text("Reminders are local notifications scheduled on this iPhone for the cycle start day (capped at day 28 so every month can trigger). They are not messages from Lyca.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
    }

    private var cycleCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Billing cycle")
                if let cycle = PlanStore.cycle(containing: Date(), profile: draft) {
                    row(label: "Current cycle", value: "\(Formatters.date(cycle.start)) – \(Formatters.date(cycle.end))")
                    row(label: "Cycle", value: "\(cycle.index + 1) of \(max(draft.contractMonths, 1))")
                    ProgressView(value: cycleFraction(for: cycle))
                        .tint(LCColors.cyan)
                    Text("\(daysRemaining(in: cycle)) days remaining in this cycle.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                } else {
                    Text("Today is outside the contract dates you entered. Update the contract start or length.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.warning)
                }
                if let next = PlanStore.nextCycleStart(profile: draft) {
                    row(label: "Next cycle starts", value: Formatters.date(next))
                }
            }
        }
    }

    private var usageCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Data accounting this cycle")
                if let cycle = PlanStore.cycle(containing: Date(), profile: draft) {
                    let results = TestHistoryStore.shared.results.filter {
                        $0.date >= cycle.start && $0.date <= cycle.end
                    }
                    let measuredBytes = results.map(\.bytesTransferred).reduce(0, +)
                    let measuredMB = Double(measuredBytes) / 1_000_000.0
                    let enteredMB = UsageStore.shared.totalMegabytes(from: cycle.start, to: cycle.end)
                    row(label: "Measured by speed tests", value: Formatters.megabytes(measuredMB))
                    row(label: "Entered by you", value: Formatters.megabytes(enteredMB))
                    Text("Estimated, not carrier billing. The measured figure is only traffic this app itself used during tests. The entered figure is what you typed in Analytics. Neither is your total Lyca usage.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                } else {
                    Text("Add valid contract dates to see cycle accounting.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
                if draft.unlimitedData {
                    Text("Unlimited phone data does not automatically mean unlimited hotspot tethering. Confirm the hotspot terms with Lyca.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.warning)
                }
            }
        }
    }

    private var policyCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Honest limits")
                ForEach(Array(ContentLibrary.planPolicyNotes.enumerated()), id: \.offset) { item in
                    LCBulletRow(text: item.element)
                }
            }
        }
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(LCColors.textSecondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.subheadline)
    }

    private func cycleFraction(for cycle: BillingCycle) -> Double {
        let total = max(Calendar.current.dateComponents([.day], from: cycle.start, to: cycle.end).day ?? 0, 1)
        let elapsed = max(Calendar.current.dateComponents([.day], from: cycle.start, to: Date()).day ?? 0, 0)
        return min(max(Double(elapsed) / Double(total), 0), 1)
    }

    private func daysRemaining(in cycle: BillingCycle) -> Int {
        max(Calendar.current.dateComponents([.day], from: Date(), to: cycle.end).day ?? 0, 0)
    }

    private func save() {
        PlanStore.shared.save(draft)
        savedMessage = "Plan details saved on this device."
        Haptics.success()
        Task { await updateReminder() }
    }

    private func updateReminder() async {
        guard draft.renewalReminders else {
            await NotificationManager.shared.cancelBillingReminder()
            reminderStatus = nil
            return
        }
        let granted = await NotificationManager.shared.requestAuthorization()
        guard granted else {
            reminderStatus = L10n.text("plan.reminder.denied")
            return
        }
        let day = Calendar.current.component(.day, from: draft.contractStartDate)
        await NotificationManager.shared.scheduleBillingReminder(dayOfMonth: day)
        reminderStatus = L10n.text("plan.reminder.scheduled")
    }
}

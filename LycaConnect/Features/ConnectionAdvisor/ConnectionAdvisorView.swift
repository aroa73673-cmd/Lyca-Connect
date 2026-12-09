import SwiftUI

struct ConnectionAdvisorView: View {
    @State private var report: AdvisorReport?
    @State private var isRunning = false
    @State private var tetheringPolicy: TetheringPolicy = .unknown

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Connection Advisor")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("This runs real checks from this iPhone: network path, internet reachability, DNS resolution and a secure HTTPS request. It uses a few kilobytes, not megabytes.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Tethering note (entered by you)")
                        Picker("Tethering policy", selection: $tetheringPolicy) {
                            ForEach(TetheringPolicy.allCases) { policy in
                                Text(policy.title).tag(policy)
                            }
                        }
                        .pickerStyle(.menu)
                        Text(tetheringPolicy.explanation)
                            .font(.footnote)
                            .foregroundStyle(LCColors.textSecondary)
                    }
                }

                LCButton(title: isRunning ? "Running Checks…" : "Run Advisor",
                         style: .primary) {
                    runAdvisor()
                }
                .disabled(isRunning)

                if isRunning {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Measuring connectivity, DNS and HTTPS…")
                            .font(.footnote)
                            .foregroundStyle(LCColors.textSecondary)
                    }
                }

                if let report {
                    recommendationCard(report)
                    stepsCard(report)
                    metricsCard(report)
                }

                LCCard {
                    Text("The advisor cannot see whether Personal Hotspot is switched on, and cannot test a connected Mac or iPad. Those steps are guidance, clearly marked.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Connection Advisor")
        .onAppear {
            tetheringPolicy = PlanStore.shared.profile.tetheringPolicy
        }
    }

    private func recommendationCard(_ report: AdvisorReport) -> some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Recommendation")
                Text(report.recommendation)
                    .font(.body)
                    .foregroundStyle(LCColors.textPrimary)
                Text("Based on measured checks at \(Formatters.date(report.date)).")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
    }

    private func stepsCard(_ report: AdvisorReport) -> some View {
        LCCard {
            VStack(alignment: .leading, spacing: 12) {
                LCSectionHeader(title: "Checks")
                ForEach(report.steps) { step in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: iconName(for: step))
                            .foregroundStyle(iconColor(for: step))
                            .font(.headline)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(step.title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(LCColors.textPrimary)
                                LCStatusBadge(title: step.measured ? "Measured" : "Guidance",
                                              color: step.measured ? LCColors.cyan : LCColors.warning)
                            }
                            Text(step.evidence)
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private func metricsCard(_ report: AdvisorReport) -> some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Measurements")
                row(label: "Latency", value: report.metrics.latencyMilliseconds.map(Formatters.milliseconds) ?? "Not measured")
                row(label: "Jitter", value: report.metrics.jitterMilliseconds.map(Formatters.milliseconds) ?? "Not measured")
                row(label: "DNS", value: report.metrics.dnsMilliseconds.map(Formatters.milliseconds) ?? "Not measured")
                row(label: "HTTPS", value: report.metrics.httpsMilliseconds.map(Formatters.milliseconds) ?? "Not measured")
            }
        }
    }

    private func iconName(for step: AdvisorStep) -> String {
        switch step.passed {
        case .some(true): return "checkmark.circle.fill"
        case .some(false): return "xmark.octagon.fill"
        case .none: return "info.circle.fill"
        }
    }

    private func iconColor(for step: AdvisorStep) -> Color {
        switch step.passed {
        case .some(true): return LCColors.success
        case .some(false): return LCColors.danger
        case .none: return LCColors.textMuted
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

    private func runAdvisor() {
        guard !isRunning else { return }
        isRunning = true
        Task {
            let newReport = await AdvisorEngine.run(tetheringPolicy: tetheringPolicy)
            NetworkHistoryStore.shared.recordDiagnostics(
                DiagnosticRecord(
                    date: newReport.date,
                    latencyMilliseconds: newReport.metrics.latencyMilliseconds,
                    jitterMilliseconds: newReport.metrics.jitterMilliseconds,
                    dnsMilliseconds: newReport.metrics.dnsMilliseconds,
                    httpsMilliseconds: newReport.metrics.httpsMilliseconds,
                    httpsSucceeded: newReport.metrics.httpsSucceeded,
                    source: "Connection Advisor"
                )
            )
            report = newReport
            isRunning = false
            Haptics.success()
        }
    }
}

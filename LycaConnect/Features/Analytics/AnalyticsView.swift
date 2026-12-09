import Charts
import SwiftUI

struct AnalyticsView: View {
    @StateObject private var viewModel = AnalyticsViewModel()
    @State private var showingAddEntry = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Analytics")
                        .font(LCTypography.largeTitle())
                        .foregroundStyle(LCColors.textPrimary)

                    Text("Only two kinds of numbers appear here: traffic this app measured during its own speed tests, and usage figures you entered yourself. This is not your total iPhone usage — iOS does not share that with apps.")
                        .font(.body)
                        .foregroundStyle(LCColors.textSecondary)

                    Picker("Range", selection: $viewModel.range) {
                        ForEach(AnalyticsRange.allCases) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)

                    HStack(spacing: 12) {
                        LCStatTile(label: "Measured by this app",
                                   value: Formatters.megabytes(viewModel.measuredTotalMB),
                                   footnote: "Bytes used by speed tests you ran",
                                   icon: "speedometer")
                        LCStatTile(label: "Entered by you",
                                   value: Formatters.megabytes(viewModel.enteredTotalMB),
                                   footnote: "Manual carrier usage entries",
                                   icon: "pencil")
                    }

                    if viewModel.isOverAlertThreshold {
                        Text("Usage alert: your entered usage (\(Formatters.megabytes(viewModel.enteredTotalMB))) has reached your alert threshold (\(Formatters.megabytes(viewModel.alertThresholdMB))).")
                            .font(.footnote)
                            .foregroundStyle(LCColors.warning)
                            .padding()
                            .background(LCColors.card)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Measured by this app — \(viewModel.range.rawValue)")
                            chart(for: .measured)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Entered by you — \(viewModel.range.rawValue)")
                            chart(for: .entered)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 12) {
                            LCSectionHeader(title: "Usage alert threshold")
                            Text("Alert when your entered usage reaches this amount.")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                            HStack {
                                TextField("MB", value: $viewModel.alertThresholdMB, format: .number)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(.roundedBorder)
                                    .accessibilityLabel("Alert threshold in megabytes")
                                Text("MB")
                            }
                            LCButton(title: "Save Threshold", style: .secondary) {
                                viewModel.saveThreshold()
                            }
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Manual usage entries")
                            if UsageStore.shared.entries.isEmpty {
                                Text("No entries yet. Add the usage shown by your carrier if you want to track it here.")
                                    .font(.footnote)
                                    .foregroundStyle(LCColors.textSecondary)
                            } else {
                                ForEach(UsageStore.shared.entries) { entry in
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(Formatters.megabytes(entry.megabytes))
                                                .font(.subheadline.bold())
                                            Text(Formatters.day(entry.date))
                                                .font(.caption)
                                                .foregroundStyle(LCColors.textMuted)
                                        }
                                        Spacer()
                                        Text("Entered by you")
                                            .font(.caption)
                                            .foregroundStyle(LCColors.textMuted)
                                    }
                                    .swipeActions {
                                        Button("Delete", role: .destructive) {
                                            viewModel.deleteEntry(entry)
                                        }
                                    }
                                }
                                ShareLink(item: Formatters.csvForUsage(UsageStore.shared.entries),
                                          preview: SharePreview("Manual usage (CSV)")) {
                                    Label("Export Usage (CSV)", systemImage: "square.and.arrow.up")
                                }
                                .foregroundStyle(LCColors.cyan)
                            }
                            LCButton(title: "Add Manual Entry", style: .primary) {
                                showingAddEntry = true
                            }
                        }
                    }
                }
                .padding()
            }
            .background(LCColors.background)
            .sheet(isPresented: $showingAddEntry) { addEntrySheet }
            .onAppear { viewModel.refresh() }
        }
    }

    @ViewBuilder
    private func chart(for source: DailyUsagePoint.Source) -> some View {
        let points = viewModel.points(for: source)
        if points.isEmpty {
            Text("No data in this range yet.")
                .font(.footnote)
                .foregroundStyle(LCColors.textMuted)
        } else {
            Chart(points) { point in
                BarMark(
                    x: .value("Day", point.date, unit: .day),
                    y: .value("MB", point.megabytes)
                )
                .foregroundStyle(source == .measured ? LCColors.electricBlue : LCColors.purple)
            }
            .frame(height: 180)
            .accessibilityLabel("Bar chart of \(source.rawValue) usage")
        }
    }

    private var addEntrySheet: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $viewModel.newEntryDate, displayedComponents: .date)
                HStack {
                    TextField("Amount", text: $viewModel.newEntryAmount)
                        .keyboardType(.decimalPad)
                        .accessibilityLabel("Usage amount")
                    Picker("Unit", selection: $viewModel.newEntryUnit) {
                        Text("MB").tag("MB")
                        Text("GB").tag("GB")
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 140)
                }
                TextField("Note (optional)", text: $viewModel.newEntryNote)
            }
            .navigationTitle("Add Usage Entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddEntry = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        viewModel.addManualEntry()
                        showingAddEntry = false
                    }
                }
            }
        }
    }
}

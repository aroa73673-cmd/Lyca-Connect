import SwiftUI

struct SIMProfileView: View {
    @StateObject private var viewModel = SIMProfileViewModel()
    @State private var showingDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Carrier") {
                    carrierInfoRows
                    Text("This app does not log into any Lyca account. Plan details below are entered by you.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }
                Section("Plan") {
                    TextField("Plan name", text: $viewModel.planName)
                        .accessibilityLabel("Plan name")
                    Text("Unlimited data allowance — as entered by you. The app cannot read your plan allowance from the carrier.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                    Toggle("Contract start date", isOn: $viewModel.hasContractStartDate)
                    if viewModel.hasContractStartDate {
                        DatePicker("Start date", selection: $viewModel.contractStartDate, displayedComponents: .date)
                    }
                    Toggle("Renewal date", isOn: $viewModel.hasRenewalDate)
                    if viewModel.hasRenewalDate {
                        DatePicker("Renewal date", selection: $viewModel.renewalDate, displayedComponents: .date)
                    }
                }
                Section("Phone number (optional)") {
                    TextField("Phone number", text: $viewModel.phoneNumber)
                        .keyboardType(.phonePad)
                        .accessibilityLabel("Phone number")
                    Text("Stored securely in the Keychain on this device only. Never stored in UserDefaults, never sent anywhere.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }
                Section("Notes") {
                    TextEditor(text: $viewModel.notes)
                        .frame(minHeight: 80)
                        .accessibilityLabel("Notes")
                }
                Section {
                    LCButton(title: "Save Profile", style: .primary) { viewModel.save() }
                    if let message = viewModel.savedMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(LCColors.success)
                    }
                }
                Section("Privacy") {
                    Button("Delete Profile Data", role: .destructive) {
                        showingDeleteConfirmation = true
                    }
                    .accessibilityLabel("Delete profile data")
                }
            }
            .navigationTitle("SIM Profile")
            .scrollContentBackground(.hidden)
            .background(LCColors.background)
            .onAppear { viewModel.load() }
            .confirmationDialog("Delete all profile data?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
                Button("Delete", role: .destructive) { viewModel.deleteProfile() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes your plan details, notes and stored phone number from this device.")
            }
        }
    }

    @ViewBuilder
    private var carrierInfoRows: some View {
        let info = CarrierInfoProvider().current()
        LabeledContent("Carrier", value: info.carrierName ?? "Not available")
        LabeledContent("Network", value: info.radioAccessTechnology ?? "Not available")
        LabeledContent("Signal strength", value: "Not available on iOS")
    }
}

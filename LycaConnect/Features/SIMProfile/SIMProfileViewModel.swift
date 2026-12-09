import Foundation

@MainActor
final class SIMProfileViewModel: ObservableObject {
    @Published var planName: String = SIMProfile.default.planName
    @Published var contractStartDate: Date = Date()
    @Published var hasContractStartDate = false
    @Published var renewalDate: Date = Date()
    @Published var hasRenewalDate = false
    @Published var notes: String = ""
    @Published var phoneNumber: String = ""
    @Published private(set) var savedMessage: String?

    func load() {
        let profile = ProfileStore.shared.profile
        planName = profile.planName
        notes = profile.notes
        hasContractStartDate = profile.contractStartDate != nil
        if let start = profile.contractStartDate { contractStartDate = start }
        hasRenewalDate = profile.renewalDate != nil
        if let renewal = profile.renewalDate { renewalDate = renewal }
        phoneNumber = KeychainHelper.shared.readPhoneNumber() ?? ""
    }

    func save() {
        let profile = SIMProfile(
            planName: planName.isEmpty ? SIMProfile.default.planName : planName,
            contractStartDate: hasContractStartDate ? contractStartDate : nil,
            renewalDate: hasRenewalDate ? renewalDate : nil,
            notes: notes
        )
        ProfileStore.shared.save(profile)
        if phoneNumber.isEmpty {
            KeychainHelper.shared.deletePhoneNumber()
        } else {
            KeychainHelper.shared.savePhoneNumber(phoneNumber)
        }
        savedMessage = "Profile saved on this device."
    }

    func deleteProfile() {
        ProfileStore.shared.deleteProfile()
        load()
        savedMessage = "Profile data deleted."
    }
}

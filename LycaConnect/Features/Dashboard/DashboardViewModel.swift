import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published private(set) var carrierInfo: CarrierInfo?
    @Published private(set) var lastDownload: SpeedTestResult?
    @Published private(set) var lastUpload: SpeedTestResult?

    private let carrierProvider = CarrierInfoProvider()

    func refresh() {
        carrierInfo = carrierProvider.current()
        lastDownload = TestHistoryStore.shared.lastDownload
        lastUpload = TestHistoryStore.shared.lastUpload
    }
}

import SwiftUI

@main
@MainActor
struct VIPNumberFinderApp: App {
    @StateObject private var savedStore = SavedNumberStore()
    @StateObject private var historyStore = SearchHistoryStore()
    @StateObject private var repository = NumberOfferRepository()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(savedStore)
                .environmentObject(historyStore)
                .environmentObject(repository)
                .preferredColorScheme(.dark)
        }
    }
}

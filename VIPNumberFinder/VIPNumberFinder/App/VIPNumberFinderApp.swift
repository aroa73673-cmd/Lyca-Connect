import SwiftUI

@main
struct VIPNumberFinderApp: App {
    @StateObject private var savedStore = SavedOffersStore()
    @StateObject private var historyStore = SearchHistoryStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(savedStore)
                .environmentObject(historyStore)
                .preferredColorScheme(.dark)
        }
    }
}

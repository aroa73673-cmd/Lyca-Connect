import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var repository: NumberOfferRepository
    @EnvironmentObject private var historyStore: SearchHistoryStore
    @State private var selection: Int = 0

    var body: some View {
        TabView(selection: $selection) {
            SearchView(repository: repository, history: historyStore)
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(0)
                .accessibilityIdentifier("tabSearch")

            SavedView()
                .tabItem { Label("Saved", systemImage: "bookmark.fill") }
                .tag(1)
                .accessibilityIdentifier("tabSaved")

            GuidesView()
                .tabItem { Label("Guides", systemImage: "checklist") }
                .tag(2)
                .accessibilityIdentifier("tabGuides")

            SettingsView()
                .tabItem { Label("More", systemImage: "ellipsis.circle") }
                .tag(3)
                .accessibilityIdentifier("tabMore")
        }
        .tint(VNFTheme.cyan)
    }
}

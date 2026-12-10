import SwiftUI

struct RootTabView: View {
    @State private var selection: Int = 0

    var body: some View {
        TabView(selection: $selection) {
            SearchView()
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

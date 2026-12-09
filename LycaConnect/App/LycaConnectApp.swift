import SwiftUI

@main
struct LycaConnectApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var router = AppRouter()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("appearance") private var appearanceRaw: String = AppearanceOption.system.rawValue
    @AppStorage("appLanguage") private var languageRaw: String = AppLanguage.english.rawValue

    init() {
        if ProcessInfo.processInfo.arguments.contains("--uitest-reset") {
            UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        }
    }

    private var language: AppLanguage {
        AppLanguage(rawValue: languageRaw) ?? .english
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(router)
                .environment(\.locale, language.locale)
                .environment(\.layoutDirection, language.layoutDirection)
                .preferredColorScheme(AppearanceOption(rawValue: appearanceRaw)?.colorScheme)
                .onAppear {
                    if UserDefaults.standard.object(forKey: "appearance") == nil {
                        appearanceRaw = AppearanceOption.dark.rawValue
                    }
                    router.consumePendingRoute()
                }
                .onOpenURL { url in
                    router.handle(url: url)
                }
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        router.consumePendingRoute()
                    }
                }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            } else {
                MainTabView()
            }
        }
        .background(LCColors.background.ignoresSafeArea())
        .onAppear {
            ConnectivityHistoryRecorder.shared.start()
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        TabView(selection: $router.selectedTab) {
            DashboardView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(AppTab.home)
            HotspotView()
                .tabItem { Label("Hotspot", systemImage: "personalhotspot") }
                .tag(AppTab.hotspot)
            AnalyticsView()
                .tabItem { Label("Analytics", systemImage: "chart.bar.fill") }
                .tag(AppTab.analytics)
            NetworkLabView()
                .tabItem { Label("Lab", systemImage: "flask.fill") }
                .tag(AppTab.lab)
            SettingsView()
                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
                .tag(AppTab.more)
        }
        .tint(LCColors.electricBlue)
    }
}

import SwiftUI

@main
struct LycaConnectApp: App {
    @StateObject private var appState = AppState()
    @AppStorage("appearance") private var appearanceRaw: String = AppearanceOption.system.rawValue

    init() {
        // UI-test hook: a fresh simulator state for the onboarding test.
        if ProcessInfo.processInfo.arguments.contains("--uitest-reset") {
            UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .preferredColorScheme(AppearanceOption(rawValue: appearanceRaw)?.colorScheme)
                .onAppear {
                    // Default appearance is Dark on first launch.
                    if UserDefaults.standard.object(forKey: "appearance") == nil {
                        appearanceRaw = AppearanceOption.dark.rawValue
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
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Home", systemImage: "house.fill") }
            HotspotView()
                .tabItem { Label("Hotspot", systemImage: "personalhotspot") }
            AnalyticsView()
                .tabItem { Label("Analytics", systemImage: "chart.bar.fill") }
            NetworkLabView()
                .tabItem { Label("Lab", systemImage: "flask.fill") }
            SettingsView()
                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
        }
        .tint(LCColors.electricBlue)
    }
}

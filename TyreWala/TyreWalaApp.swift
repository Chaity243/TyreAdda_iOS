import SwiftUI

@main
struct TyreWalaApp: App {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @AppStorage("isLoggedIn") private var isLoggedIn = false

    @StateObject private var demo = DemoDataSource.shared
    @StateObject private var api = APIRepository.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if !hasSeenOnboarding {
                    OnboardingView()
                } else if !isLoggedIn {
                    LoginView()
                        .environmentObject(api)
                } else {
                    MainTabView()
                        .environmentObject(demo)
                        .environmentObject(api)
                        .task { await api.loadAll() }
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}

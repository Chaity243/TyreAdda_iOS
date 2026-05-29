import SwiftUI

struct MainTabView: View {
    @StateObject private var data = DemoDataSource.shared
    @State private var selectedTab: AppTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            ZStack {
                switch selectedTab {
                case .home:
                    HomeView()
                        .environmentObject(data)
                        .transition(.opacity)
                case .garage:
                    GarageView()
                        .environmentObject(data)
                        .transition(.opacity)
                case .shop:
                    TyreShopView()
                        .environmentObject(data)
                        .transition(.opacity)
                case .history:
                    HistoryView()
                        .environmentObject(data)
                        .transition(.opacity)
                case .profile:
                    ProfileView()
                        .environmentObject(data)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: selectedTab)

            // Bottom tab bar
            BottomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    MainTabView()
}

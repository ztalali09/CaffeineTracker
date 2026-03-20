import SwiftUI

struct MainTabView: View {
    @Environment(CaffeineViewModel.self) var viewModel

    var body: some View {
        @Bindable var vm = viewModel

        TabView(selection: $vm.selectedTab) {
            Tab("Home", systemImage: "house.fill", value: 0) {
                DashboardView()
            }

            Tab("History", systemImage: "clock.fill", value: 1) {
                HistoryView()
            }

            Tab("Stats", systemImage: "chart.bar.fill", value: 2) {
                StatsView()
            }

            Tab("Settings", systemImage: "gearshape.fill", value: 3) {
                SettingsView()
            }
        }
        .tint(Color.accentColor)
        .environment(viewModel)
        .preferredColorScheme(viewModel.darkMode ? .dark : .light)
    }
}

#Preview {
    MainTabView()
        .environment(CaffeineViewModel())
}

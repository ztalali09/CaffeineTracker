import SwiftUI

@main
struct CaffeineTrackerApp: App {
    @State var viewModel = CaffeineViewModel()

    var body: some Scene {
        WindowGroup {
            if viewModel.hasOnboarded {
                MainTabView()
                    .environment(viewModel)
            } else {
                OnboardingView()
                    .environment(viewModel)
            }
        }
    }
}

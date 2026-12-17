import SwiftData
import SwiftUI

struct RootView: View {
    @Query private var profiles: [UserProfileRecord]

    private var onboarded: Bool { profiles.first?.hasCompletedOnboarding == true }

    var body: some View {
        ZStack {
            MirrieTheme.background.ignoresSafeArea()
            if onboarded {
                MainTabView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                OnboardingFlowView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: onboarded)
    }
}

struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var context

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.selectedTab) {
            HomeView()
                .tabItem { Label("Today", systemImage: "sparkles") }
                .tag(AppRouter.MainTab.today)
            VanityView()
                .tabItem { Label("Vanity", systemImage: "cabinet.fill") }
                .tag(AppRouter.MainTab.vanity)
        }
        .task {
            RoutineRepository(context: context).reconcileStreak()
        }
    }
}

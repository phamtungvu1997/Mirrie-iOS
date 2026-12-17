import SwiftData
import SwiftUI

struct RootView: View {
    @Query private var profiles: [UserProfileRecord]

    private var onboarded: Bool { profiles.first?.hasCompletedOnboarding == true }

    var body: some View {
        ZStack {
            MirrieTheme.background.ignoresSafeArea()
            if LaunchConfiguration.uiVerifyScreen == .paywall {
                OnboardingFlowView(initialStep: OnboardingModel.paywallStep)
                    .transition(.opacity)
            } else if onboarded {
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
    @Environment(StoreKitManager.self) private var store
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
        .sheet(isPresented: $router.isPaywallPresented) {
            PaywallView { unlocked in
                router.isPaywallPresented = false
                if unlocked {
                    RoutineRepository(context: context).profile().isPro = true
                    try? context.save()
                }
            }
        }
        .sheet(isPresented: $router.isScorecardPreviewPresented) {
            ScorecardPreviewSheet()
        }
        .task {
            RoutineRepository(context: context).reconcileStreak()
        }
    }
}

/// Deterministic 9:16 Glow Scorecard sheet used for Stories sharing preview and UI verification.
private struct ScorecardPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \RoutineRecord.createdAt) private var routines: [RoutineRecord]
    @Query private var profiles: [UserProfileRecord]

    private var activeRings: BeautyRings {
        let rings = RingScoreCalculator.average(routines.filter(\.isActive).map(\.rings))
        return routines.isEmpty ? BeautyRings(hydration: 0.92, activesBalance: 0.88, barrierSafety: 0.95) : rings
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    GlowScorecardView(
                        title: routines.first?.title ?? "Glass Skin AM Glow",
                        category: routines.first?.category ?? .am,
                        score: RingScoreCalculator.harmonyScore(for: activeRings),
                        rings: activeRings,
                        streak: max(1, profiles.first?.currentStreak ?? 5),
                        xp: 50,
                        steps: routines.first?.orderedSteps.map(\.title) ?? ["Gentle Cleanser", "Vitamin C Serum", "Ceramide Cream", "SPF 50"],
                        date: Date()
                    )
                    .frame(width: 280, height: 498)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(MirrieTheme.borderStrong, lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.16), radius: 18, y: 8)

                    Text("Sized 9:16 for TikTok & Instagram Stories")
                        .font(.mirrie(14, weight: .semibold))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
            }
            .background(MirrieTheme.background.ignoresSafeArea())
            .navigationTitle("Glow Scorecard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.mirrie(15, weight: .bold))
                }
            }
            .accessibilityIdentifier("screen.scorecard")
        }
    }
}

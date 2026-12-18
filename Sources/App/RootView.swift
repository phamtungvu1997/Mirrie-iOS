import SwiftData
import SwiftUI

struct RootView: View {
    @Query private var profiles: [UserProfileRecord]

    private var onboarded: Bool { profiles.first?.hasCompletedOnboarding == true }

    var body: some View {
        ZStack {
            MirrieTheme.cloudCanvas.ignoresSafeArea()
            if LaunchConfiguration.uiVerifyScreen == .paywall {
                OnboardingFlowView(initialStep: OnboardingModel.paywallStep)
                    .transition(.opacity)
            } else if LaunchConfiguration.uiVerifyScreen == .clash {
                OnboardingFlowView(initialStep: 3)
                    .transition(.opacity)
            } else if LaunchConfiguration.uiVerifyScreen == .onboarding {
                OnboardingFlowView(initialStep: 0)
                    .transition(.opacity)
            } else if LaunchConfiguration.uiVerifyScreen == .goals {
                OnboardingFlowView(initialStep: 1)
                    .transition(.opacity)
            } else if LaunchConfiguration.uiVerifyScreen == .sensitivity {
                OnboardingFlowView(initialStep: 2)
                    .transition(.opacity)
            } else if LaunchConfiguration.uiVerifyScreen == .plan {
                OnboardingFlowView(initialStep: 4)
                    .transition(.opacity)
            } else if LaunchConfiguration.uiVerifyScreen == .shareGuide {
                OnboardingFlowView(initialStep: 5)
                    .transition(.opacity)
            } else if onboarded {
                MainTabView()
                    .transition(.opacity)
            } else {
                OnboardingFlowView(initialStep: 0)
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.light)
        .animation(.easeInOut(duration: 0.25), value: onboarded)
    }
}

struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.scenePhase) private var scenePhase
    @State private var clipboardSuggestion: ClipboardLinkSuggestion = .demoFallback

    var body: some View {
        @Bindable var router = router

        ZStack(alignment: .bottom) {
            Group {
                switch router.selectedTab {
                case .today:
                    HomeView()
                case .vanity:
                    VanityView()
                case .insights:
                    InsightsHubView()
                case .profile:
                    ProfileHubView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)


            // Clean Import & Scan Launcher Sheet Overlay
            if router.isMagicLauncherPresented {
                MagicLauncherOverlay(
                    clipboardSuggestion: clipboardSuggestion,
                    onPasteClipboard: {
                        router.openImporter(prefill: clipboardSuggestion.urlString + "\n" + DemoRoutines.ahaDemoCaption)
                    },
                    onOpenCamera: {
                        withAnimation(MirrieTheme.Motion.snappy) {
                            router.isMagicLauncherPresented = false
                        }
                        router.isScannerPresented = true
                    },
                    onOpenSocialImport: {
                        router.openImporter(prefill: nil)
                    },
                    onDismiss: {
                        withAnimation(MirrieTheme.Motion.snappy) {
                            router.isMagicLauncherPresented = false
                        }
                    }
                )
                .transition(.opacity)
                .zIndex(20)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Clean 5-tab pure white bottom bar, inset so scroll content never hides beneath it
            if !router.isMagicLauncherPresented {
                MirrieTabBar(
                    selectedTab: $router.selectedTab,
                    onTapImport: {
                        clipboardSuggestion = ClipboardLinkDetector.currentSuggestion()
                        withAnimation(MirrieTheme.Motion.bouncy) {
                            router.isMagicLauncherPresented.toggle()
                        }
                    }
                )
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .fullScreenCover(isPresented: $router.isScannerPresented) {
            ScannerView()
        }
        .sheet(isPresented: $router.isImporterPresented) {
            ImportLinkView(initialText: router.importPrefill)
        }
        .sheet(isPresented: $router.isPaywallPresented) {
            PaywallView(isOnboarding: false, reminderEnabled: .constant(true)) { _ in
                router.isPaywallPresented = false
            }
        }
        .sheet(isPresented: $router.isStreakVaultPresented) {
            StreakHeatmapSheet()
        }
        .sheet(isPresented: $router.isTouchpointsPresented) {
            SystemTouchpointsShowcaseView()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                router.consumePendingShareImports()
            }
        }
        .onAppear {
            router.consumePendingShareImports()
        }
    }
}

/// Pure white 5-tab bottom bar (Today, Vanity, Import, Insights, Profile)
/// with soft rose-blush Today sunrise icon and crisp non-truncating labels.
private struct MirrieTabBar: View {
    @Binding var selectedTab: AppRouter.MainTab
    let onTapImport: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            tabItem(
                title: "Today",
                icon: selectedTab == .today ? "sunrise.fill" : "sunrise",
                activeColor: MirrieTheme.roseBlush,
                isActive: selectedTab == .today,
                id: "dock.today"
            ) {
                SoundAndHapticsEngine.shared.tap(.tick)
                withAnimation(MirrieTheme.Motion.snappy) { selectedTab = .today }
            }

            tabItem(
                title: "Vanity",
                icon: selectedTab == .vanity ? "square.grid.2x2.fill" : "square.grid.2x2",
                activeColor: MirrieTheme.iris,
                isActive: selectedTab == .vanity,
                id: "dock.vanity"
            ) {
                SoundAndHapticsEngine.shared.tap(.tick)
                withAnimation(MirrieTheme.Motion.snappy) { selectedTab = .vanity }
            }

            // Center Import / Scan action
            Button {
                SoundAndHapticsEngine.shared.tap(.pop)
                onTapImport()
            } label: {
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(MirrieTheme.iris)
                            .frame(width: 44, height: 44)
                            .shadow(color: MirrieTheme.iris.opacity(0.32), radius: 10, y: 3)
                        Image(systemName: "plus")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Text("Import")
                        .font(.system(size: 10.5, weight: .medium, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                .offset(y: -4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Import routine or scan product")
            .accessibilityIdentifier("dock.magicPlus")

            tabItem(
                title: "Insights",
                icon: selectedTab == .insights ? "chart.line.uptrend.xyaxis" : "chart.line.uptrend.xyaxis",
                activeColor: MirrieTheme.iris,
                isActive: selectedTab == .insights,
                id: "dock.insights"
            ) {
                SoundAndHapticsEngine.shared.tap(.tick)
                withAnimation(MirrieTheme.Motion.snappy) { selectedTab = .insights }
            }

            tabItem(
                title: "Profile",
                icon: selectedTab == .profile ? "person.crop.circle.fill" : "person.crop.circle",
                activeColor: MirrieTheme.iris,
                isActive: selectedTab == .profile,
                id: "dock.profile"
            ) {
                SoundAndHapticsEngine.shared.tap(.tick)
                withAnimation(MirrieTheme.Motion.snappy) { selectedTab = .profile }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background {
            Color.white
                .shadow(color: Color.black.opacity(0.05), radius: 16, y: -4)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.black.opacity(0.06))
                        .frame(height: 0.5)
                }
                .ignoresSafeArea(edges: .bottom)
        }
    }

    private func tabItem(
        title: String,
        icon: String,
        activeColor: Color,
        isActive: Bool,
        id: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isActive ? .semibold : .regular))
                    .foregroundStyle(isActive ? activeColor : MirrieTheme.inkSecondary)
                    .frame(height: 24)
                Text(title)
                    .font(.system(size: 10.5, weight: isActive ? .semibold : .medium, design: .default))
                    .foregroundStyle(isActive ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }
}

/// Clean Import & Scan bottom sheet with numbered soft-pink step cues.
struct MagicLauncherOverlay: View {
    let clipboardSuggestion: ClipboardLinkSuggestion
    let onPasteClipboard: () -> Void
    let onOpenCamera: () -> Void
    let onOpenSocialImport: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.24)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Add to Mirrie")
                            .font(.system(size: 22, weight: .semibold, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                        Text("Turn a saved clip or bottle label into a calm routine.")
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    Spacer()
                    Tactile3DCircleButton(systemImage: "xmark", size: 36, action: onDismiss)
                }

                // Clipboard quick-import row
                Button(action: onPasteClipboard) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(MirrieTheme.roseBlushTint)
                                .frame(width: 40, height: 40)
                            Text("1")
                                .font(.system(size: 15, weight: .semibold, design: .default))
                                .foregroundStyle(MirrieTheme.roseBlush)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(clipboardSuggestion.displayTitle)
                                .font(.system(size: 15, weight: .medium, design: .default))
                                .foregroundStyle(MirrieTheme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(clipboardSuggestion.urlString)
                                .font(.system(size: 13, weight: .regular, design: .default))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                                .lineLimit(2)
                                .truncationMode(.middle)
                        }
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(MirrieTheme.iris)
                    }
                    .padding(14)
                    .background(MirrieTheme.mistInset, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("launcher.clipboard")

                HStack(spacing: 12) {
                    launcherOption(
                        badge: "2",
                        icon: "camera.viewfinder",
                        title: "Scan Bottle or Barcode",
                        subtitle: "Check 60+ active clashes from INCI or EAN",
                        id: "launcher.camera",
                        action: onOpenCamera
                    )
                    launcherOption(
                        badge: "3",
                        icon: "link",
                        title: "Paste Video Link",
                        subtitle: "TikTok, Reels, or YouTube Shorts caption",
                        id: "launcher.social",
                        action: onOpenSocialImport
                    )
                }
            }
            .padding(22)
            .padding(.bottom, 16)
            .background {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.10), radius: 28, y: -4)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.launcher")
    }

    private func launcherOption(
        badge: String,
        icon: String,
        title: String,
        subtitle: String,
        id: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(MirrieTheme.roseBlushTint)
                            .frame(width: 28, height: 28)
                        Text(badge)
                            .font(.system(size: 13, weight: .semibold, design: .default))
                            .foregroundStyle(MirrieTheme.roseBlush)
                    }
                    Spacer()
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(MirrieTheme.iris)
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.system(size: 12.5, weight: .regular, design: .default))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
            .padding(14)
            .background(MirrieTheme.cloudCanvas, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.05), lineWidth: 0.75)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }
}

/// Tab 4 — Insights Hub (4-Night Skin Cycling, Harmony Rings, Glow Timelapse & Streak Calendar).
private struct InsightsHubView: View {
    @Environment(AppRouter.self) private var router
    @Query(sort: \RoutineRecord.createdAt) private var routines: [RoutineRecord]
    @Query private var profiles: [UserProfileRecord]
    @State private var showTimelapse = false

    private var pmRoutine: RoutineRecord? { routines.first(where: { $0.category == .pm && $0.isActive }) }
    private var profile: UserProfileRecord? { profiles.first }

    private let cycleNights: [(night: String, focus: String, detail: String, accent: Color)] = [
        ("Night 1", "Exfoliation", "Gentle AHA or BHA to clear dull buildup", MirrieTheme.roseBlush),
        ("Night 2", "Retinoid", "Encapsulated retinol paired with niacinamide", MirrieTheme.iris),
        ("Night 3", "Recovery", "Ceramides, centella, and barrier balm", MirrieTheme.sageFit),
        ("Night 4", "Recovery", "Deep hydration before starting the cycle again", MirrieTheme.sageFit)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Skin Insights")
                        .font(.system(size: 28, weight: .medium, design: .default))
                        .foregroundStyle(MirrieTheme.ink)
                    Text("Your 4-night cycle balance and consistency.")
                        .font(.system(size: 15, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }

                HarmonyScoreHeroCard(
                    score: pmRoutine?.harmonyScore ?? 96,
                    cycleSubtitle: "Night 2 • Retinoid",
                    rings: pmRoutine?.rings ?? BeautyRings(hydration: 0.90, activesBalance: 1.0, barrierSafety: 0.98)
                )

                // 4-Night Skin Cycling Ledger
                Tactile3DCard(cornerRadius: 22, padding: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("4-Night Skin Cycle")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .foregroundStyle(MirrieTheme.ink)

                        ForEach(Array(cycleNights.enumerated()), id: \.offset) { idx, item in
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(item.accent.opacity(0.16))
                                    .frame(width: 34, height: 34)
                                    .overlay {
                                        Text("\(idx + 1)")
                                            .font(.system(size: 14, weight: .semibold, design: .default))
                                            .monospacedDigit()
                                            .foregroundStyle(item.accent)
                                    }
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(item.night)
                                            .font(.system(size: 13, weight: .medium, design: .default))
                                            .foregroundStyle(MirrieTheme.inkSecondary)
                                        Text("· \(item.focus)")
                                            .font(.system(size: 15, weight: .semibold, design: .default))
                                            .foregroundStyle(MirrieTheme.ink)
                                    }
                                    Text(item.detail)
                                        .font(.system(size: 13, weight: .regular, design: .default))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }
                                Spacer()
                            }
                            if idx < cycleNights.count - 1 {
                                Divider().opacity(0.5)
                            }
                        }
                    }
                }

                // Quick actions: Streak Calendar & Glow Timelapse
                HStack(spacing: 12) {
                    Button {
                        router.isStreakVaultPresented = true
                    } label: {
                        Tactile3DCard(cornerRadius: 20, padding: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundStyle(MirrieTheme.iris)
                                Text("\(profile?.currentStreak ?? 14)-Day Rhythm")
                                    .font(.system(size: 15, weight: .semibold, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                Text("View streak calendar")
                                    .font(.system(size: 13, weight: .regular, design: .default))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(.plain)

                    Button {
                        showTimelapse = true
                    } label: {
                        Tactile3DCard(cornerRadius: 20, padding: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: "camera.metering.spot")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundStyle(MirrieTheme.roseBlush)
                                Text("Glow Check-In")
                                    .font(.system(size: 15, weight: .semibold, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                Text("Export 9:16 timelapse")
                                    .font(.system(size: 13, weight: .regular, design: .default))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 16)
            .padding(.bottom, 150)
        }
        .background(MirrieTheme.cloudCanvas.ignoresSafeArea())
        .sheet(isPresented: $showTimelapse) {
            GlowCheckInView(streakDays: profile?.currentStreak ?? 14, harmonyScore: pmRoutine?.harmonyScore ?? 96, routineTitle: pmRoutine?.title ?? "PM Retinol & Barrier")
        }
    }
}

/// Tab 5 — Profile Hub (Skin Profile, Widgets, Share Sheet, Pro Membership).
private struct ProfileHubView: View {
    @Environment(AppRouter.self) private var router
    @Query private var profiles: [UserProfileRecord]

    private var profile: UserProfileRecord? { profiles.first }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 16) {
                    LuminousPearlView(mode: .calm, size: 58)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Your Skin Profile")
                            .font(.system(size: 24, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                        Text("\((profile?.skinType.isEmpty == false ? profile!.skinType : "Balanced")) · \(profile?.currentStreak ?? 14)-day streak")
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    Spacer()
                }

                Tactile3DCard(cornerRadius: 22, padding: 18) {
                    VStack(spacing: 0) {
                        profileRow(
                            icon: "crown",
                            iconColor: MirrieTheme.roseBlush,
                            title: "Mirrie Pro",
                            subtitle: "Unlimited video imports & 60+ active clash checks"
                        ) {
                            router.isPaywallPresented = true
                        }
                        Divider().padding(.vertical, 12).opacity(0.5)
                        profileRow(
                            icon: "rectangle.stack",
                            iconColor: MirrieTheme.iris,
                            title: "Widgets & Live Activities",
                            subtitle: "Lock Screen countdowns and Home Screen rings"
                        ) {
                            router.isTouchpointsPresented = true
                        }
                        Divider().padding(.vertical, 12).opacity(0.5)
                        profileRow(
                            icon: "square.and.arrow.up",
                            iconColor: MirrieTheme.sageFit,
                            title: "Import from TikTok or Reels",
                            subtitle: "Paste a link or share directly from any video"
                        ) {
                            router.openImporter(prefill: nil)
                        }
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 16)
            .padding(.bottom, 150)
        }
        .background(MirrieTheme.cloudCanvas.ignoresSafeArea())
    }

    private func profileRow(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Circle()
                    .fill(iconColor.opacity(0.14))
                    .frame(width: 40, height: 40)
                    .overlay {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(iconColor)
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium, design: .default))
                        .foregroundStyle(MirrieTheme.ink)
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(MirrieTheme.inkSecondary.opacity(0.6))
            }
        }
        .buttonStyle(.plain)
    }
}

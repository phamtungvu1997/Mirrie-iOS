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
            } else if LaunchConfiguration.uiVerifyScreen == .clash {
                OnboardingFlowView(initialStep: 3)
                    .transition(.opacity)
            } else if onboarded {
                MainTabView()
                    .transition(.opacity)
            } else {
                OnboardingFlowView(initialStep: 0)
                    .transition(.opacity)
            }
        }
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
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Floating Frosted iOS 26 Liquid Glass Bottom Dock (height: 68pt, cornerRadius: 34pt, 3 items ONLY)
            LiquidGlassSpatialDock(
                selectedTab: $router.selectedTab,
                onTapMagicPlus: {
                    clipboardSuggestion = ClipboardLinkDetector.currentSuggestion()
                    withAnimation(MirrieTheme.Motion.bouncy) {
                        router.isMagicLauncherPresented.toggle()
                    }
                }
            )
            .padding(.horizontal, 28)
            .padding(.bottom, 10)

            // Screen 09 — Center '+' Magic Launcher Overlay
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
    }
}

/// Floating frosted Liquid Glass bottom dock: Today (left), Elevated 3D Sorbet-Rose '+' (center, 60x60pt), Vanity (right).
private struct LiquidGlassSpatialDock: View {
    @Binding var selectedTab: AppRouter.MainTab
    let onTapMagicPlus: () -> Void

    var body: some View {
        ZStack {
            // Frosted 68pt glass pill
            HStack {
                dockTabButton(title: "Today", icon: "sparkles", tab: .today)
                Spacer(minLength: 72)
                dockTabButton(title: "Vanity", icon: "cabinet.fill", tab: .vanity)
            }
            .padding(.horizontal, 26)
            .frame(height: 68)
            .liquidGlassChrome(cornerRadius: 34)

            // Elevated 3D Sorbet-Rose '+' Magic Button (60x60pt sticking slightly above dock)
            Button(action: onTapMagicPlus) {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)
            }
            .buttonStyle(
                Tactile3DCircleStyle(
                    fill: MirrieTheme.sorbetRose,
                    lip: MirrieTheme.sorbetRoseLip,
                    border: Color.white.opacity(0.45),
                    lipDepth: 4
                )
            )
            .offset(y: -14)
            .accessibilityLabel("Magic Lens — Scan or Import")
            .accessibilityIdentifier("dock.magicPlus")
        }
        .frame(height: 82)
    }

    private func dockTabButton(title: String, icon: String, tab: AppRouter.MainTab) -> some View {
        let active = selectedTab == tab
        return Button {
            SoundAndHapticsEngine.shared.tap(.select)
            withAnimation(MirrieTheme.Motion.snappy) { selectedTab = tab }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .bold))
                Text(title)
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
            }
            .foregroundStyle(active ? MirrieTheme.ink : MirrieTheme.inkSecondary)
            .frame(minWidth: 68, minHeight: 48)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("dock.tab.\(title.lowercased())")
    }
}

/// Screen 09 — Center '+' Magic Launcher Overlay.
private struct MagicLauncherOverlay: View {
    let clipboardSuggestion: ClipboardLinkSuggestion
    let onPasteClipboard: () -> Void
    let onOpenCamera: () -> Void
    let onOpenSocialImport: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Color.black.opacity(0.28))
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(spacing: 14) {
                // Auto-Detected Clipboard Smart Pill (Top)
                Button(action: onPasteClipboard) {
                    HStack(spacing: 10) {
                        Text("🔗")
                            .font(.system(size: 18))
                        Text(clipboardSuggestion.displayTitle)
                            .font(.system(.subheadline, design: .rounded).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Spacer()
                        Image(systemName: "arrow.up.right.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(MirrieTheme.electricMatcha)
                    }
                }
                .buttonStyle(
                    Tactile3DButtonStyle(
                        variant: .custom(fill: MirrieTheme.surface, lip: MirrieTheme.electricMatchaLip, foreground: MirrieTheme.ink),
                        cornerRadius: 22,
                        minHeight: 54
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(MirrieTheme.electricMatcha, lineWidth: 2)
                        .padding(.bottom, MirrieTheme.lipDepth)
                        .allowsHitTesting(false)
                }
                .accessibilityIdentifier("launcher.clipboardPill")

                // Two oversized tactile 3D action cards side by side
                HStack(spacing: 14) {
                    launcherCard(
                        icon: "📸",
                        token: .dropper,
                        title: "AI Shelf & Label Camera",
                        subtitle: "Point at products to build routine & spot clashes",
                        fill: MirrieTheme.mintTint,
                        lip: MirrieTheme.electricMatchaLip,
                        border: MirrieTheme.electricMatcha,
                        id: "launcher.camera",
                        action: onOpenCamera
                    )
                    launcherCard(
                        icon: "📲",
                        token: .sparkFolder,
                        title: "Import Social Video",
                        subtitle: "TikTok, IG Reel, YouTube Short, or Caption",
                        fill: MirrieTheme.blush,
                        lip: MirrieTheme.sorbetRoseLip,
                        border: MirrieTheme.sorbetRose,
                        id: "launcher.import",
                        action: onOpenSocialImport
                    )
                }

                // Close circle
                Tactile3DCircleButton(
                    systemImage: "xmark",
                    size: 52,
                    fill: MirrieTheme.surface,
                    lip: MirrieTheme.borderStrong,
                    border: MirrieTheme.border,
                    foreground: MirrieTheme.ink,
                    action: onDismiss
                )
                .padding(.top, 4)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.bottom, 26)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.launcher")
    }

    private func launcherCard(
        icon: String,
        token: GlossyBeautyToken,
        title: String,
        subtitle: String,
        fill: Color,
        lip: Color,
        border: Color,
        id: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    GlossyBeautyTokenView(token: token, size: 46)
                    Spacer()
                    Text(icon)
                        .font(.system(size: 22))
                }
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.heavy))
                    .foregroundStyle(MirrieTheme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.system(.caption2, design: .default).weight(.medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 168, alignment: .topLeading)
            .padding(.vertical, 6)
        }
        .buttonStyle(
            Tactile3DButtonStyle(
                variant: .custom(fill: fill, lip: lip, foreground: MirrieTheme.ink),
                cornerRadius: 24,
                minHeight: 176
            )
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(border, lineWidth: 2)
                .padding(.bottom, MirrieTheme.lipDepth)
                .allowsHitTesting(false)
        }
        .accessibilityIdentifier(id)
    }
}

import SwiftData
import SwiftUI

/// Flow 1 state machine covering V2 Screens 01–07 (+ 07B Exit Recovery Drawer).
@Observable
final class OnboardingModel {
    static let totalSteps = 7
    static let paywallStep = 6 // 0-indexed: Screen 07

    var step: Int = 0
    var selectedGoals: Set<String> = ["Glass Skin"]
    var sensitivityIndex: Int = 1 // 0: Resilient, 1: Balanced, 2: Sensitive / Damaged
    var timeBudgetIndex: Int = 1  // 0: 2 min Express, 1: 5 min Ritual, 2: 10+ min Spa
    var clashCaught: Bool = false
    var pledgeDays: Int = 30
    var reminderEnabled: Bool = true
    var showSignInAlert: Bool = false

    let sensitivityStops = ["Resilient", "Balanced", "Sensitive"]
    let timeBudgets = ["2 min Express", "5 min Ritual", "10+ min Spa"]

    var sensitivityLabel: String { sensitivityStops[max(0, min(2, sensitivityIndex))] }
    var timeBudgetLabel: String { timeBudgets[max(0, min(2, timeBudgetIndex))] }

    var progress: Double {
        guard step >= 1 && step <= 5 else { return 0 }
        return Double(step) / 5.0
    }
}

struct OnboardingFlowView: View {
    @Environment(\.modelContext) private var context
    @Environment(GrowthFunnelTracker.self) private var growth
    @State private var model: OnboardingModel

    init(initialStep: Int = 0) {
        let m = OnboardingModel()
        m.step = initialStep
        _model = State(initialValue: m)
    }

    var body: some View {
        ZStack {
            MirrieTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar on Screens 02–06: 40pt circular tactile back button + 12pt shimmer progress bar
                if model.step >= 1 && model.step <= 5 {
                    HStack(spacing: 14) {
                        Tactile3DCircleButton(systemImage: "chevron.left", size: 40) {
                            withAnimation(MirrieTheme.Motion.snappy) {
                                model.step = max(0, model.step - 1)
                            }
                        }
                        .accessibilityLabel("Back")

                        ShimmerProgressBar(progress: model.progress)
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                }

                // Active screen
                Group {
                    switch model.step {
                    case 0:
                        SplashMorphStepView(
                            onGetStarted: { advance() },
                            onSignIn: { model.showSignInAlert = true }
                        )
                    case 1:
                        GoalTilesStepView(selectedGoals: $model.selectedGoals) {
                            advance()
                        }
                    case 2:
                        BarrierScheduleStepView(
                            sensitivityIndex: $model.sensitivityIndex,
                            timeBudgetIndex: $model.timeBudgetIndex
                        ) {
                            advance()
                        }
                    case 3:
                        AhaDemoStepView(clashCaught: $model.clashCaught) {
                            growth.recordAhaScan()
                            advance()
                        }
                    case 4:
                        PlanLoaderStepView(pledgeDays: $model.pledgeDays) {
                            advance()
                        }
                    case 5:
                        ShareTutorialStepView {
                            advance()
                        }
                    default:
                        PaywallView(
                            isOnboarding: true,
                            reminderEnabled: $model.reminderEnabled,
                            onComplete: { subscribed in
                                finishOnboarding(isPro: subscribed)
                            }
                        )
                    }
                }
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.onboarding")
        .alert("Sign In", isPresented: $model.showSignInAlert) {
            Button("Continue as Guest") { finishOnboarding(isPro: false) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your routines sync privately via iCloud on your device. Continue to restore or start fresh.")
        }
    }

    private func advance() {
        growth.recordOnboardingStep()
        withAnimation(MirrieTheme.Motion.snappy) {
            model.step = min(OnboardingModel.paywallStep, model.step + 1)
        }
    }

    private func finishOnboarding(isPro: Bool) {
        let repo = RoutineRepository(context: context)
        let profile = repo.profile()
        profile.hasCompletedOnboarding = true
        profile.primaryGoal = model.selectedGoals.sorted().first ?? "Glass Skin"
        profile.skinType = model.sensitivityLabel
        profile.routineSize = model.timeBudgetLabel
        profile.isPro = isPro
        if repo.activeRoutines().isEmpty {
            DemoRoutines.seedDashboard(in: context)
            profile.isPro = isPro
        }
        try? context.save()
    }
}

// MARK: - Screen 01: Visual Split-Morph Splash
private struct SplashMorphStepView: View {
    let onGetStarted: () -> Void
    let onSignIn: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)

            // Brand top pill
            HStack(spacing: 8) {
                MirrieMascotView(mood: .happy, size: 32)
                Text("Mirrie")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(MirrieTheme.ink)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .liquidGlassChrome(cornerRadius: 24)

            Spacer(minLength: 20)

            // Center Hero Visual: Dynamic diagonal split morphing chaotic TikTok reel -> 3D glass prism -> organized serum cards + 98% ring
            ZStack {
                // Soft ambient halo
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [MirrieTheme.blush.opacity(0.65), MirrieTheme.mintTint.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                            .strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth)
                    }

                HStack(spacing: 0) {
                    // Left: Chaotic saved TikTok beauty reel stack
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "play.rectangle.fill")
                                .foregroundStyle(MirrieTheme.sorbetRose)
                            Text("47 Saved")
                                .font(.system(.caption, design: .rounded).weight(.heavy))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(hex: 0x151821), in: Capsule())

                        VStack(alignment: .leading, spacing: 6) {
                            chaosChip("AHA + Retinol?!", rotated: -5)
                            chaosChip("10-step glass skin", rotated: 4)
                            chaosChip("Wait 60s or 5m?", rotated: -3)
                        }

                        Text("Messy Reels")
                            .font(.system(.caption2, design: .rounded).weight(.bold))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Right: Organized stack of 3 glossy serum cards + 98% Barrier Safe ring
                    VStack(alignment: .trailing, spacing: 8) {
                        HStack(spacing: 6) {
                            SingleBeautyRing(progress: 0.98, color: MirrieTheme.electricMatcha, lineWidth: 4, size: 28)
                                .overlay {
                                    Text("98")
                                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                                        .monospacedDigit()
                                }
                            Text("Barrier Safe")
                                .font(.system(.caption2, design: .rounded).weight(.heavy))
                                .foregroundStyle(MirrieTheme.electricMatchaLip)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white, in: Capsule())
                        .overlay(Capsule().strokeBorder(MirrieTheme.electricMatcha.opacity(0.45), lineWidth: 1.5))

                        organizedSerumRow(.cleanser, "1. Cloud Cleanser")
                        organizedSerumRow(.dropper, "2. Peptide Serum")
                        organizedSerumRow(.creamJar, "3. Barrier Cream")
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }

                // Center glowing 3D Glass Prism bridging the split
                GlossyBeautyTokenView(token: .prism, size: 58)
                    .shadow(color: MirrieTheme.electricMatcha.opacity(0.35), radius: 14, y: 4)
            }
            .frame(height: 276)
            .padding(.horizontal, MirrieTheme.outerPadding)

            Spacer(minLength: 24)

            // Display Headline (34pt Heavy, 2 lines max)
            VStack(spacing: 10) {
                Text("Stop hoarding beauty TikToks. Start glowing.")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundStyle(MirrieTheme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Turn saved reels into safe, clash-free daily rituals.")
                    .font(.system(.subheadline, design: .default).weight(.medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(.horizontal, MirrieTheme.outerPadding + 4)

            Spacer(minLength: 24)

            // Bottom Thumb Zone: Full-width 3D Electric Matcha GET STARTED (58pt + 4pt lip) + Sign In
            VStack(spacing: 12) {
                Button("GET STARTED", action: onGetStarted)
                    .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                    .accessibilityIdentifier("onboarding.getStarted")

                Button(action: onSignIn) {
                    Text("Already have an account? ")
                        .foregroundStyle(MirrieTheme.inkSecondary)
                    + Text("Sign In")
                        .foregroundStyle(MirrieTheme.ink)
                        .bold()
                }
                .font(.system(.subheadline, design: .rounded))
                .frame(minHeight: 44)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.bottom, 16)
        }
    }

    private func chaosChip(_ text: String, rotated: Double) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(Color(hex: 0x151821))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(MirrieTheme.sorbetRose.opacity(0.45), lineWidth: 1.5))
            .rotationEffect(.degrees(rotated))
    }

    private func organizedSerumRow(_ token: GlossyBeautyToken, _ title: String) -> some View {
        HStack(spacing: 6) {
            GlossyBeautyTokenView(token: token, size: 26)
            Text(title)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(MirrieTheme.ink)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(MirrieTheme.coolPearl, lineWidth: 1.5))
    }
}

// MARK: - Screen 02: Tactile 2x2 Goal Tiles
private struct GoalTilesStepView: View {
    @Binding var selectedGoals: Set<String>
    let onContinue: () -> Void

    private struct GoalOption: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let token: GlossyBeautyToken
        let accent: Color
        let tint: Color
    }

    private let goals: [GoalOption] = [
        GoalOption(id: "Glass Skin", title: "Glass Skin", subtitle: "Dewy & clash-free", token: .dropper, accent: MirrieTheme.hydration, tint: MirrieTheme.frostTint),
        GoalOption(id: "Healthy Nails", title: "Healthy Nails", subtitle: "Strong gel & cuticles", token: .nailBrush, accent: MirrieTheme.sorbetRose, tint: MirrieTheme.blush),
        GoalOption(id: "Glossy Hair", title: "Glossy Hair", subtitle: "Scalp & silk shine", token: .hairComb, accent: MirrieTheme.electricMatcha, tint: MirrieTheme.mintTint),
        GoalOption(id: "Clear My Saved Videos", title: "Clear Saved Videos", subtitle: "Import TikTok & Reels", token: .sparkFolder, accent: MirrieTheme.flame, tint: MirrieTheme.flameTint)
    ]

    var body: some View {
        VStack(spacing: MirrieTheme.verticalRhythm) {
            // Header with joyful 3D mascot peeking beside title
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pick your glow priorities")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(MirrieTheme.ink)
                        .lineLimit(2)
                    Text("Select one or more to tune your cycle.")
                        .font(.system(.subheadline, design: .default).weight(.medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
                Spacer()
                MirrieMascotView(mood: .peeking, size: 58)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            // 2x2 oversized square 3D pressable tiles
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                ForEach(Array(goals.enumerated()), id: \.element.id) { idx, goal in
                    let isSelected = selectedGoals.contains(goal.id)
                    Button {
                        withAnimation(MirrieTheme.Motion.bouncy) {
                            if isSelected && selectedGoals.count > 1 {
                                selectedGoals.remove(goal.id)
                            } else {
                                selectedGoals.insert(goal.id)
                            }
                        }
                    } label: {
                        VStack(spacing: 10) {
                            GlossyBeautyTokenView(token: goal.token, size: 58)
                            Text(goal.title)
                                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                .foregroundStyle(MirrieTheme.ink)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                            Text(goal.subtitle)
                                .font(.system(.caption2, design: .default).weight(.medium))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, minHeight: 162)
                        .padding(12)
                        .overlay(alignment: .topTrailing) {
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundStyle(goal.accent)
                                    .background(Circle().fill(Color.white).padding(2))
                                    .padding(10)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                    }
                    .buttonStyle(
                        Tactile3DButtonStyle(
                            variant: .custom(
                                fill: isSelected ? goal.tint : MirrieTheme.surface,
                                lip: isSelected ? goal.accent : MirrieTheme.borderStrong,
                                foreground: MirrieTheme.ink
                            ),
                            cornerRadius: 22,
                            minHeight: 162
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(isSelected ? goal.accent : MirrieTheme.border, lineWidth: MirrieTheme.borderWidth)
                            .padding(.bottom, MirrieTheme.lipDepth)
                            .allowsHitTesting(false)
                    }
                    .accessibilityIdentifier("onboarding.option.\(idx)")
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            Spacer()

            Button("CONTINUE", action: onContinue)
                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 16)
        }
    }
}

// MARK: - Screen 03: Visual Barrier & Schedule Diagnostic
private struct BarrierScheduleStepView: View {
    @Binding var sensitivityIndex: Int
    @Binding var timeBudgetIndex: Int
    let onContinue: () -> Void

    private let sensitivityMeta: [(String, String, String)] = [
        ("Resilient", "Handles strong actives easily", "💪"),
        ("Balanced", "Steady glow with gentle cycling", "✨"),
        ("Sensitive", "Needs extra barrier cushioning", "🛡️")
    ]

    private let timeMeta: [(String, String, String)] = [
        ("2 min Express", "3 essentials, zero fluff", "⚡️"),
        ("5 min Ritual", "Guided actives + dry timers", "🫧"),
        ("10+ min Spa", "Full layering, masks & nails", "🕯️")
    ]

    var body: some View {
        VStack(spacing: MirrieTheme.verticalRhythm) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Tune your barrier & time")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(MirrieTheme.ink)
                Text("Mirrie paces actives and wait timers around your life.")
                    .font(.system(.subheadline, design: .default).weight(.medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Card 1: Tactile 3-stop Skin/Nail Sensitivity Slider
            Tactile3DCard(cornerRadius: 24, padding: 18) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Skin & Nail Sensitivity")
                            .font(.system(.headline, design: .rounded).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)
                        Spacer()
                        Text(sensitivityMeta[sensitivityIndex].2 + " " + sensitivityMeta[sensitivityIndex].0)
                            .font(.system(.caption, design: .rounded).weight(.heavy))
                            .foregroundStyle(MirrieTheme.sorbetRose)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(MirrieTheme.blush, in: Capsule())
                    }

                    // 3-stop 3D pill track
                    HStack(spacing: 8) {
                        ForEach(0..<3, id: \.self) { idx in
                            let selected = sensitivityIndex == idx
                            Button {
                                withAnimation(MirrieTheme.Motion.snappy) { sensitivityIndex = idx }
                            } label: {
                                Text(sensitivityMeta[idx].0)
                                    .font(.system(.caption, design: .rounded).weight(.heavy))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .buttonStyle(
                                Tactile3DButtonStyle(
                                    variant: selected ? .sorbetRose : .secondary,
                                    cornerRadius: 16,
                                    minHeight: 46,
                                    lipDepth: 3
                                )
                            )
                        }
                    }

                    Text(sensitivityMeta[sensitivityIndex].1)
                        .font(.system(.caption, design: .default).weight(.medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Card 2: Daily Time Budget
            Tactile3DCard(cornerRadius: 24, padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Daily Time Budget")
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(MirrieTheme.ink)

                    VStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { idx in
                            let selected = timeBudgetIndex == idx
                            Button {
                                withAnimation(MirrieTheme.Motion.snappy) { timeBudgetIndex = idx }
                            } label: {
                                HStack(spacing: 12) {
                                    Text(timeMeta[idx].2)
                                        .font(.system(size: 20))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(timeMeta[idx].0)
                                            .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                            .foregroundStyle(selected ? .white : MirrieTheme.ink)
                                        Text(timeMeta[idx].1)
                                            .font(.system(.caption2, design: .default).weight(.medium))
                                            .foregroundStyle(selected ? Color.white.opacity(0.88) : MirrieTheme.inkSecondary)
                                    }
                                    Spacer()
                                    if selected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            .buttonStyle(
                                Tactile3DButtonStyle(
                                    variant: selected ? .matcha : .secondary,
                                    cornerRadius: 18,
                                    minHeight: 54,
                                    lipDepth: 3
                                )
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            Spacer()

            Button("NEXT — TEST CLASH GUARD", action: onContinue)
                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 16)
        }
    }
}

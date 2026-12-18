import SwiftData
import SwiftUI

/// Onboarding state machine covering Welcome Video, Conversational Quiz, Live Clash Aha,
/// Tactile Slide-to-Commit, Share Sheet Guide, and Paywall.
@Observable
final class OnboardingModel {
    static let totalSteps = 7
    static let paywallStep = 6

    var step: Int = 0
    var selectedGoals: Set<String> = ["Glass Skin & Glow"]
    var sensitivityIndex: Int = 1 // 0: Resilient, 1: Balanced, 2: Sensitive
    var timeBudgetIndex: Int = 1  // 0: 2 min, 1: 5 min, 2: 10+ min
    var clashCaught: Bool = false
    var pledgeDays: Int = 30
    var reminderEnabled: Bool = true
    var showSignInAlert: Bool = false

    let sensitivityStops = ["Resilient", "Balanced", "Sensitive"]
    let timeBudgets = ["2 min Express", "5 min Ritual", "10 min Slow"]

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
            MirrieTheme.cloudCanvas.ignoresSafeArea()

            VStack(spacing: 0) {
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

                Group {
                    switch model.step {
                    case 0:
                        WelcomeVideoStepView(
                            onGetStarted: { advance() },
                            onSignIn: { model.showSignInAlert = true }
                        )
                    case 1:
                        ConversationalGoalsStepView(selectedGoals: $model.selectedGoals) {
                            advance()
                        }
                    case 2:
                        SensitivityStepView(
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
                .transition(.asymmetric(insertion: .opacity, removal: .opacity))
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.onboarding")
        .alert("Welcome Back", isPresented: $model.showSignInAlert) {
            Button("Continue to Today") {
                finishOnboarding(isPro: false)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Sign in with Apple to restore your saved routines and streak calendar.")
        }
    }

    private func advance() {
        SoundAndHapticsEngine.shared.tap(.pop)
        withAnimation(MirrieTheme.Motion.editorial) {
            model.step = min(OnboardingModel.paywallStep, model.step + 1)
        }
    }

    private func finishOnboarding(isPro: Bool) {
        let profile = (try? context.fetch(FetchDescriptor<UserProfileRecord>()).first) ?? {
            let p = UserProfileRecord()
            context.insert(p)
            return p
        }()
        profile.skinType = model.sensitivityLabel
        profile.primaryGoal = model.selectedGoals.sorted().joined(separator: ", ")
        profile.routineSize = model.timeBudgetLabel
        profile.hasCompletedOnboarding = true
        profile.isPro = isPro
        if profile.currentStreak == 0 {
            profile.currentStreak = 1
            profile.longestStreak = 1
            profile.freezeShields = 2
        }
        DemoRoutines.seedDashboard(in: context)
        try? context.save()
        if model.reminderEnabled {
            Task {
                if await NotificationScheduler.shared.requestAuthorization() {
                    NotificationScheduler.shared.scheduleDailyCues()
                }
            }
        }
    }
}

// MARK: - Step 0: Dreamy Full-Bleed Looping Ritual Video Welcome
private struct WelcomeVideoStepView: View {
    let onGetStarted: () -> Void
    let onSignIn: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            // Full-bleed looping skincare ritual video with graceful cloud-white veil
            LoopingRitualVideoCard(cornerRadius: 0)
                .ignoresSafeArea()
                .overlay {
                    LinearGradient(
                        stops: [
                            .init(color: MirrieTheme.cloudCanvas.opacity(0.18), location: 0.0),
                            .init(color: MirrieTheme.cloudCanvas.opacity(0.45), location: 0.42),
                            .init(color: MirrieTheme.cloudCanvas.opacity(0.95), location: 0.64),
                            .init(color: MirrieTheme.cloudCanvas, location: 0.80)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }

            VStack(spacing: 22) {
                Spacer()

                LuminousPearlView(mode: .calm, size: 74)

                VStack(spacing: 10) {
                    (
                        Text("Your calm ritual,\n")
                            .font(.system(size: 33, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                        +
                        Text("beautifully sequenced")
                            .font(.system(size: 33, weight: .regular, design: .default))
                            .foregroundStyle(MirrieTheme.inkMutedPeriwinkle)
                    )
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                    Text("Turn saved TikTok and Reel routines into a gentle daily plan with 60+ active clash checks.")
                        .font(.system(size: 16, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Calm feature summary strip
                HStack(spacing: 16) {
                    welcomeNote(icon: "link", text: "Video import")
                    welcomeNote(icon: "checkmark.shield", text: "Clash checks")
                    welcomeNote(icon: "moon.stars", text: "4-night cycle")
                }
                .padding(.vertical, 4)

                VStack(spacing: 12) {
                    Button("Get Started", action: onGetStarted)
                        .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                        .accessibilityIdentifier("onboarding.getStarted")

                    Button("I already have an account", action: onSignIn)
                        .font(.system(size: 15, weight: .medium, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .padding(.vertical, 6)
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.bottom, 28)
        }
    }

    private func welcomeNote(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(MirrieTheme.iris)
            Text(text)
                .font(.system(size: 13, weight: .medium, design: .default))
                .foregroundStyle(MirrieTheme.ink)
                .lineLimit(1)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(Color.white.opacity(0.92), in: Capsule())
        .overlay {
            Capsule().strokeBorder(Color.black.opacity(0.05), lineWidth: 0.75)
        }
    }
}

// MARK: - Conversational Speech Bubble Header
struct PearlSpeechHeader: View {
    let question: String
    var subtitle: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            LuminousPearlView(mode: .calm, size: 54)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(question)
                    .font(.system(size: 20, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(Color.black.opacity(0.04), lineWidth: 0.75)
                    }
                    .shadow(color: MirrieTheme.cardShadow, radius: 12, y: 4)
            }
        }
    }
}

// MARK: - Step 1: Conversational Beauty Goals
private struct ConversationalGoalsStepView: View {
    @Binding var selectedGoals: Set<String>
    let onContinue: () -> Void

    private let options: [(title: String, subtitle: String, icon: String)] = [
        ("Glass Skin & Glow", "Even texture, bounce, and daily hydration", "drop"),
        ("Calm Sensitive Barrier", "Zero irritation while layering actives", "heart"),
        ("Clear Pores & Blemishes", "Gentle BHA and retinoid spacing", "leaf"),
        ("Hair Wash-Day Ritual", "Scalp care, glossing, and heat protection", "wind"),
        ("At-Home Gel Nails", "Cuticle prep, base coat, and cure timers", "hand.raised")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    PearlSpeechHeader(
                        question: "What are your main care goals?",
                        subtitle: "Pick as many as you like."
                    )

                    VStack(spacing: 10) {
                        ForEach(Array(options.enumerated()), id: \.offset) { idx, item in
                            let selected = selectedGoals.contains(item.title)
                            Button {
                                SoundAndHapticsEngine.shared.tap(.tick)
                                withAnimation(MirrieTheme.Motion.snappy) {
                                    if selected {
                                        if selectedGoals.count > 1 { selectedGoals.remove(item.title) }
                                    } else {
                                        selectedGoals.insert(item.title)
                                    }
                                }
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(selected ? MirrieTheme.irisTint : MirrieTheme.mistInset)
                                            .frame(width: 42, height: 42)
                                        Image(systemName: item.icon)
                                            .font(.system(size: 17, weight: .medium))
                                            .foregroundStyle(selected ? MirrieTheme.iris : MirrieTheme.inkSecondary)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.title)
                                            .font(.system(size: 16.5, weight: .medium, design: .default))
                                            .foregroundStyle(MirrieTheme.ink)
                                        Text(item.subtitle)
                                            .font(.system(size: 13.5, weight: .regular, design: .default))
                                            .foregroundStyle(MirrieTheme.inkSecondary)
                                    }

                                    Spacer(minLength: 8)

                                    ZStack {
                                        Circle()
                                            .fill(selected ? MirrieTheme.iris : Color.clear)
                                            .frame(width: 24, height: 24)
                                            .overlay {
                                                Circle()
                                                    .strokeBorder(
                                                        selected ? MirrieTheme.iris : Color(hex: 0xC5C5CE),
                                                        lineWidth: 1.75
                                                    )
                                            }
                                        if selected {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                                .frame(minHeight: 70)
                                .background {
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .fill(Color.white)
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                                .strokeBorder(
                                                    selected ? MirrieTheme.iris : Color.black.opacity(0.04),
                                                    lineWidth: selected ? 1.5 : 0.75
                                                )
                                        }
                                        .shadow(color: MirrieTheme.cardShadow, radius: 12, y: 4)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("onboarding.option.\(idx)")
                        }
                    }
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }

            Button("Continue", action: onContinue)
                .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 24)
        }
    }
}

// MARK: - Step 2: Sensitivity & Ritual Length
private struct SensitivityStepView: View {
    @Binding var sensitivityIndex: Int
    @Binding var timeBudgetIndex: Int
    let onContinue: () -> Void

    private let sensitivityRows: [(title: String, detail: String, icon: String)] = [
        ("Resilient", "Rarely reacts to retinoids or exfoliating acids", "shield"),
        ("Balanced", "Tolerates actives when spaced across nights", "circle.lefthalf.filled"),
        ("Sensitive", "Reddens or stings easily, needs gentle pacing", "heart")
    ]

    private let budgets = ["2 min Express", "5 min Ritual", "10 min Slow"]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    PearlSpeechHeader(
                        question: "Would you consider your skin sensitive?",
                        subtitle: "This sets how Mirrie spaces strong actives."
                    )

                    VStack(spacing: 10) {
                        ForEach(Array(sensitivityRows.enumerated()), id: \.offset) { idx, row in
                            let selected = sensitivityIndex == idx
                            Button {
                                SoundAndHapticsEngine.shared.tap(.tick)
                                withAnimation(MirrieTheme.Motion.snappy) { sensitivityIndex = idx }
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(selected ? MirrieTheme.irisTint : MirrieTheme.mistInset)
                                            .frame(width: 42, height: 42)
                                        Image(systemName: row.icon)
                                            .font(.system(size: 17, weight: .medium))
                                            .foregroundStyle(selected ? MirrieTheme.iris : MirrieTheme.inkSecondary)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(row.title)
                                            .font(.system(size: 16.5, weight: .medium, design: .default))
                                            .foregroundStyle(MirrieTheme.ink)
                                        Text(row.detail)
                                            .font(.system(size: 13.5, weight: .regular, design: .default))
                                            .foregroundStyle(MirrieTheme.inkSecondary)
                                    }
                                    Spacer()
                                    Circle()
                                        .strokeBorder(selected ? MirrieTheme.iris : Color(hex: 0xC5C5CE), lineWidth: selected ? 6 : 1.75)
                                        .frame(width: 22, height: 22)
                                }
                                .padding(.horizontal, 16)
                                .frame(minHeight: 70)
                                .background {
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .fill(Color.white)
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                                .strokeBorder(selected ? MirrieTheme.iris : Color.black.opacity(0.04), lineWidth: selected ? 1.5 : 0.75)
                                        }
                                        .shadow(color: MirrieTheme.cardShadow, radius: 12, y: 4)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ideal evening pace")
                            .font(.system(size: 15, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .padding(.top, 4)

                        HStack(spacing: 8) {
                            ForEach(Array(budgets.enumerated()), id: \.offset) { idx, label in
                                let selected = timeBudgetIndex == idx
                                Button {
                                    SoundAndHapticsEngine.shared.tap(.tick)
                                    withAnimation(MirrieTheme.Motion.snappy) { timeBudgetIndex = idx }
                                } label: {
                                    Text(label)
                                        .font(.system(size: 13.5, weight: selected ? .semibold : .medium, design: .default))
                                        .foregroundStyle(selected ? MirrieTheme.iris : MirrieTheme.ink)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .background(selected ? MirrieTheme.irisTint : Color.white, in: Capsule())
                                        .overlay {
                                            Capsule().strokeBorder(selected ? MirrieTheme.iris : Color.black.opacity(0.06), lineWidth: selected ? 1.2 : 0.75)
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }

            Button("Continue", action: onContinue)
                .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 24)
        }
    }
}

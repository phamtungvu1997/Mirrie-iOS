import SwiftData
import SwiftUI

@MainActor
@Observable
final class OnboardingModel {
    static let quizSteps = 4
    static let paywallStep = 7

    var step: Int
    var answers = OnboardingAnswers()
    var ahaAnalysis: RoutineAnalysis?
    var movingForward = true

    init(initialStep: Int = 0) {
        self.step = min(max(0, initialStep), Self.paywallStep)
    }

    func advance() {
        movingForward = true
        withAnimation(MirrieTheme.Motion.editorial) {
            step = min(step + 1, Self.paywallStep)
        }
    }

    func back() {
        guard step > 0 else { return }
        movingForward = false
        withAnimation(MirrieTheme.Motion.editorial) {
            step -= 1
        }
    }
}

struct QuizOption: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let subtitle: String
    let symbol: String
    let reaction: String
}

struct QuizQuestion {
    let eyebrow: String
    let mascotLine: String
    let title: String
    let options: [QuizOption]
    let answer: WritableKeyPath<OnboardingAnswers, String>
}

enum OnboardingQuiz {
    static var questions: [QuizQuestion] {
        [
            QuizQuestion(
                eyebrow: "STEP 1 OF 4 · SKIN PROFILE",
                mascotLine: "Hi, I'm Mirrie. Let's build a routine that loves your skin back.",
                title: "How does your skin feel most days?",
                options: [
                    QuizOption(title: "Oily", subtitle: "Shiny T-zone by midday", symbol: "drop.fill", reaction: "Noted — lightweight layers, zero heaviness."),
                    QuizOption(title: "Dry", subtitle: "Feels tight or flaky", symbol: "leaf.fill", reaction: "Got it — barrier-first hydration is key."),
                    QuizOption(title: "Combination", subtitle: "Oily center, drier cheeks", symbol: "circle.lefthalf.filled", reaction: "Classic — we'll balance both zones cleanly."),
                    QuizOption(title: "Sensitive", subtitle: "Stings or flushes easily", symbol: "exclamationmark.shield.fill", reaction: "We'll guard your barrier from harsh clashes."),
                    QuizOption(title: "Balanced", subtitle: "Calm and steady most days", symbol: "sun.max.fill", reaction: "Love that — let's protect that glow.")
                ],
                answer: \.skinType
            ),
            QuizQuestion(
                eyebrow: "STEP 2 OF 4 · GLOW GOAL",
                mascotLine: "Nice. What's the one result you want to see in 30 days?",
                title: "Pick your #1 beauty goal",
                options: [
                    QuizOption(title: "Glass skin", subtitle: "Dewy, bouncy, even tone", symbol: "sparkles", reaction: "Dewy, bounce-back skin coming right up."),
                    QuizOption(title: "Clear breakouts", subtitle: "Calm skin, fewer blemishes", symbol: "bandage.fill", reaction: "Smart actives without stripping your barrier."),
                    QuizOption(title: "Smooth & firm", subtitle: "Soften texture & fine lines", symbol: "wand.and.stars", reaction: "We'll pace your retinoids safely."),
                    QuizOption(title: "Healthy hair", subtitle: "Glossy strands, less frizz", symbol: "comb.fill", reaction: "Wash-day rituals with heat protection locked in."),
                    QuizOption(title: "Strong nails", subtitle: "No peeling or gel lifting", symbol: "hand.raised.fingers.spread.fill", reaction: "Gentle nail prep and cure timers ready.")
                ],
                answer: \.goal
            ),
            QuizQuestion(
                eyebrow: "STEP 3 OF 4 · YOUR SHELF",
                mascotLine: "No judgment — how crowded is your bathroom shelf right now?",
                title: "How big is your routine?",
                options: [
                    QuizOption(title: "1–3 steps", subtitle: "Clean, minimal essentials", symbol: "1.circle.fill", reaction: "Minimalist and consistent — super effective."),
                    QuizOption(title: "4–6 steps", subtitle: "Cleanser, serums & SPF", symbol: "4.circle.fill", reaction: "Sweet spot — we'll make sure they layer cleanly."),
                    QuizOption(title: "7+ steps", subtitle: "Full shelf, possible clashes", symbol: "square.stack.3d.up.fill", reaction: "Ooh, Mirrie's clash detector is about to save you."),
                    QuizOption(title: "Starting fresh", subtitle: "Build a starter plan for me", symbol: "plus.circle.fill", reaction: "We'll hand-pick a calm starter lineup.")
                ],
                answer: \.routineSize
            ),
            QuizQuestion(
                eyebrow: "STEP 4 OF 4 · INSPIRATION",
                mascotLine: "Last quick one — where do you spot routines worth trying?",
                title: "Where do you save beauty inspo?",
                options: [
                    QuizOption(title: "TikTok", subtitle: "GRWM & skincare clips", symbol: "music.note", reaction: "1-tap Share Sheet import works directly from TikTok."),
                    QuizOption(title: "Instagram Reels", subtitle: "Creators & derm reels", symbol: "camera.circle.fill", reaction: "Share any Reel straight into Mirrie in 1 tap."),
                    QuizOption(title: "YouTube Shorts", subtitle: "Quick shelf breakdowns", symbol: "play.rectangle.fill", reaction: "Drop any Short link and we'll extract every step."),
                    QuizOption(title: "Friends & shelves", subtitle: "Product bottles I own", symbol: "camera.viewfinder", reaction: "Snap a shelf photo and get an instant Harmony Score.")
                ],
                answer: \.source
            )
        ]
    }
}

/// 8-step editorial onboarding: 4 zero-typing quiz taps -> Aha! 2s magic scan -> Share Sheet loop ->
/// custom plan projection -> StoreKit 2 paywall.
struct OnboardingFlowView: View {
    @Environment(\.modelContext) private var context
    @Environment(GrowthFunnelTracker.self) private var growth
    @State private var model: OnboardingModel

    init(initialStep: Int = 0) {
        _model = State(initialValue: OnboardingModel(initialStep: initialStep))
    }

    var body: some View {
        VStack(spacing: 0) {
            if model.step < OnboardingModel.paywallStep {
                OnboardingTopBar(
                    step: model.step,
                    total: OnboardingModel.paywallStep,
                    canGoBack: model.step > 0,
                    onBack: {
                        SoundAndHapticsEngine.shared.impact(.light)
                        model.back()
                    }
                )
            }

            ZStack {
                Group {
                    switch model.step {
                    case 0..<OnboardingModel.quizSteps:
                        QuizStepView(
                            question: OnboardingQuiz.questions[model.step],
                            selected: model.answers[keyPath: OnboardingQuiz.questions[model.step].answer],
                            onSelect: { choice in
                                model.answers[keyPath: OnboardingQuiz.questions[model.step].answer] = choice
                                growth.recordOnboardingStep()
                                model.advance()
                            }
                        )
                    case 4:
                        AhaDemoStepView { analysis in
                            model.ahaAnalysis = analysis
                            growth.recordAhaScan()
                            model.advance()
                        }
                    case 5:
                        ShareTutorialStepView {
                            growth.recordOnboardingStep()
                            model.advance()
                        }
                    case 6:
                        PlanLoaderStepView(answers: model.answers) {
                            growth.recordOnboardingStep()
                            model.advance()
                        }
                    default:
                        PaywallView { unlocked in
                            RoutineRepository(context: context).completeOnboarding(
                                answers: model.answers,
                                ahaAnalysis: model.ahaAnalysis,
                                isPro: unlocked
                            )
                        }
                    }
                }
                .id(model.step)
                .transition(.asymmetric(
                    insertion: .move(edge: model.movingForward ? .trailing : .leading).combined(with: .opacity),
                    removal: .move(edge: model.movingForward ? .leading : .trailing).combined(with: .opacity)
                ))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(MirrieTheme.background.ignoresSafeArea())
        .accessibilityIdentifier(model.step == OnboardingModel.paywallStep ? "screen.paywall" : "screen.onboarding")
    }
}

struct OnboardingTopBar: View {
    let step: Int
    let total: Int
    let canGoBack: Bool
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(MirrieTheme.surfaceRaised))
            }
            .opacity(canGoBack ? 1 : 0)
            .disabled(!canGoBack)
            .accessibilityLabel("Back")

            ChunkyProgressBar(
                progress: Double(step + 1) / Double(max(1, total)),
                tint: MirrieTheme.terracotta,
                milestoneTrigger: step
            )
            .frame(height: 14)

            Text("\(step + 1)/\(total)")
                .tabularRounded(13, weight: .bold)
                .foregroundStyle(MirrieTheme.inkSecondary)
                .frame(minWidth: 32, alignment: .trailing)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }
}

/// Tactile editorial progress bar with glossy highlight and celebratory scale pulse on step advance.
struct ChunkyProgressBar: View {
    var progress: Double
    var tint: Color = MirrieTheme.terracotta
    var milestoneTrigger: Int = 0

    @State private var pulse = false

    var body: some View {
        GeometryReader { geo in
            let clamped = min(1, max(0.06, progress))
            ZStack(alignment: .leading) {
                Capsule().fill(MirrieTheme.surfaceRaised)
                    .overlay(Capsule().strokeBorder(MirrieTheme.border, lineWidth: 1))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [tint, MirrieTheme.barrier],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(geo.size.height, geo.size.width * clamped))
                    .overlay(alignment: .top) {
                        Capsule()
                            .fill(.white.opacity(0.32))
                            .frame(height: geo.size.height * 0.34)
                            .padding(.horizontal, 6)
                            .padding(.top, 2)
                    }
                    .scaleEffect(y: pulse ? 1.18 : 1.0)
                    .animation(MirrieTheme.Motion.bouncy, value: progress)
                    .animation(MirrieTheme.Motion.snappy, value: pulse)
            }
        }
        .onChange(of: milestoneTrigger) { _, _ in
            pulse = true
            SoundAndHapticsEngine.shared.impact(.light, intensity: 0.7)
            Task {
                try? await Task.sleep(for: .milliseconds(200))
                pulse = false
            }
        }
    }
}

struct QuizStepView: View {
    let question: QuizQuestion
    let selected: String
    let onSelect: (String) -> Void

    @State private var picked: String?
    @State private var mascotReaction = 0
    @State private var mascotLine: String
    @State private var appeared = false

    init(question: QuizQuestion, selected: String, onSelect: @escaping (String) -> Void) {
        self.question = question
        self.selected = selected
        self.onSelect = onSelect
        _mascotLine = State(initialValue: question.mascotLine)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(question.eyebrow)
                    .font(.mirrie(11, weight: .black))
                    .tracking(1.1)
                    .foregroundStyle(MirrieTheme.terracotta)
                    .staggeredEntrance(index: 0, appeared: appeared)

                HStack(alignment: .center, spacing: 14) {
                    MirrieMascotView(
                        mood: picked == nil ? .encouragingNod : .happyBounce,
                        size: 74,
                        reactionTrigger: mascotReaction
                    )
                    .frame(width: 78, height: 84)
                    MascotSpeechBubble(text: mascotLine)
                        .id(mascotLine)
                        .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .leading)))
                }
                .staggeredEntrance(index: 1, appeared: appeared)

                Text(question.title)
                    .font(.mirrie(29, weight: .heavy))
                    .tracking(-0.4)
                    .foregroundStyle(MirrieTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .staggeredEntrance(index: 2, appeared: appeared)

                VStack(spacing: 12) {
                    ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                        let isSelected = (picked ?? selected) == option.title
                        Button {
                            guard picked == nil else { return }
                            picked = option.title
                            mascotReaction += 1
                            withAnimation(MirrieTheme.Motion.snappy) {
                                mascotLine = option.reaction
                            }
                            SoundAndHapticsEngine.shared.tap(.select)
                            Task { @MainActor in
                                try? await Task.sleep(for: .milliseconds(420))
                                onSelect(option.title)
                            }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: option.symbol)
                                    .font(.system(size: 19, weight: .bold))
                                    .foregroundStyle(isSelected ? MirrieTheme.terracotta : MirrieTheme.inkSecondary)
                                    .frame(width: 40, height: 40)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(isSelected ? MirrieTheme.terracotta.opacity(0.14) : MirrieTheme.surfaceRaised)
                                    )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(option.title)
                                        .font(.mirrie(17, weight: .heavy))
                                        .foregroundStyle(MirrieTheme.ink)
                                    Text(option.subtitle)
                                        .font(.mirrie(13, weight: .medium))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }
                                Spacer()
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundStyle(isSelected ? MirrieTheme.terracotta : MirrieTheme.borderStrong)
                                    .scaleEffect(isSelected ? 1.1 : 1.0)
                                    .animation(MirrieTheme.Motion.bouncy, value: isSelected)
                            }
                            .frame(minHeight: 44)
                        }
                        .buttonStyle(.tactileOption(selected: isSelected, tint: MirrieTheme.terracotta))
                        .accessibilityIdentifier("onboarding.option.\(index)")
                        .staggeredEntrance(index: index + 3, appeared: appeared)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .onAppear { appeared = true }
    }
}

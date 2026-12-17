import SwiftData
import SwiftUI

@MainActor
@Observable
final class OnboardingModel {
    static let quizSteps = 4
    static let paywallStep = 7

    var step = 0
    var answers = OnboardingAnswers()
    var ahaAnalysis: RoutineAnalysis?
    var movingForward = true

    func advance() {
        movingForward = true
        withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
            step = min(step + 1, Self.paywallStep)
        }
    }

    func back() {
        guard step > 0 else { return }
        movingForward = false
        withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
            step -= 1
        }
    }
}

struct QuizOption: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let subtitle: String
    let symbol: String
}

struct QuizQuestion {
    let mascotLine: String
    let title: String
    let options: [QuizOption]
    let answer: WritableKeyPath<OnboardingAnswers, String>
}

enum OnboardingQuiz {
    static var questions: [QuizQuestion] {
        [
            QuizQuestion(
                mascotLine: "Hi, I'm Mirrie! Let's build your glow plan in 60 seconds.",
                title: "What's your skin like most days?",
                options: [
                    QuizOption(title: "Oily", subtitle: "Shiny by lunch", symbol: "drop.fill"),
                    QuizOption(title: "Dry", subtitle: "Tight & flaky", symbol: "leaf.fill"),
                    QuizOption(title: "Combination", subtitle: "Oily T-zone, dry cheeks", symbol: "circle.lefthalf.filled"),
                    QuizOption(title: "Sensitive", subtitle: "Stings & turns red", symbol: "exclamationmark.shield.fill"),
                    QuizOption(title: "Balanced", subtitle: "Pretty chill", symbol: "face.smiling.inverse")
                ],
                answer: \.skinType
            ),
            QuizQuestion(
                mascotLine: "Love that. Now, what's your #1 glow goal?",
                title: "Pick your main goal",
                options: [
                    QuizOption(title: "Glass skin", subtitle: "Dewy, bouncy, even", symbol: "sparkles"),
                    QuizOption(title: "Clear breakouts", subtitle: "Calm, fewer spots", symbol: "bandage.fill"),
                    QuizOption(title: "Smooth & firm", subtitle: "Fine lines, texture", symbol: "wand.and.stars"),
                    QuizOption(title: "Healthy hair", subtitle: "Gloss, less frizz", symbol: "comb.fill"),
                    QuizOption(title: "Strong nails", subtitle: "No peeling or lifting", symbol: "hand.raised.fingers.spread.fill")
                ],
                answer: \.goal
            ),
            QuizQuestion(
                mascotLine: "Be honest — how many products are on your shelf right now?",
                title: "How big is your routine?",
                options: [
                    QuizOption(title: "1–3 steps", subtitle: "Keep it simple", symbol: "1.circle.fill"),
                    QuizOption(title: "4–6 steps", subtitle: "Serums & SPF", symbol: "4.circle.fill"),
                    QuizOption(title: "7+ steps", subtitle: "Full shelf, possible clashes", symbol: "square.stack.3d.up.fill"),
                    QuizOption(title: "Starting fresh", subtitle: "Help me build one", symbol: "plus.circle.fill")
                ],
                answer: \.routineSize
            ),
            QuizQuestion(
                mascotLine: "Last one! Where do you find new routines?",
                title: "Your routine inspo comes from…",
                options: [
                    QuizOption(title: "TikTok", subtitle: "GRWM & skincare tok", symbol: "music.note"),
                    QuizOption(title: "Instagram Reels", subtitle: "Creators I follow", symbol: "camera.circle.fill"),
                    QuizOption(title: "YouTube Shorts", subtitle: "Quick tutorials", symbol: "play.rectangle.fill"),
                    QuizOption(title: "Friends & derms", subtitle: "Word of mouth", symbol: "person.2.fill")
                ],
                answer: \.source
            )
        ]
    }
}

struct OnboardingFlowView: View {
    @State private var model = OnboardingModel()
    @Environment(\.modelContext) private var context
    @Environment(StoreKitManager.self) private var store

    var body: some View {
        VStack(spacing: 0) {
            if model.step < OnboardingModel.paywallStep {
                OnboardingTopBar(step: model.step, total: OnboardingModel.paywallStep, onBack: { model.back() })
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
            }
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(MirrieTheme.background.ignoresSafeArea())
    }

    private var transition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: model.movingForward ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: model.movingForward ? .leading : .trailing).combined(with: .opacity)
        )
    }

    @ViewBuilder
    private var content: some View {
        switch model.step {
        case 0..<OnboardingModel.quizSteps:
            let question = OnboardingQuiz.questions[model.step]
            QuizStepView(
                question: question,
                selection: model.answers[keyPath: question.answer],
                onSelect: { value in
                    model.answers[keyPath: question.answer] = value
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(380))
                        model.advance()
                    }
                }
            )
            .id(model.step)
            .transition(transition)
        case 4:
            AhaDemoStepView(model: model)
                .transition(transition)
        case 5:
            ShareTutorialStepView(onContinue: { model.advance() })
                .transition(transition)
        case 6:
            PlanLoaderStepView(answers: model.answers, onContinue: { model.advance() })
                .transition(transition)
        default:
            PaywallView(onFinish: { isPro in finish(isPro: isPro) })
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    private func finish(isPro: Bool) {
        RoutineRepository(context: context).completeOnboarding(answers: model.answers, ahaAnalysis: model.ahaAnalysis, isPro: isPro || store.isPro)
    }
}

/// Duolingo-style chunky progress bar with a glossy highlight and back chevron.
struct OnboardingTopBar: View {
    let step: Int
    let total: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundStyle(step == 0 ? MirrieTheme.border : MirrieTheme.inkSecondary)
                    .frame(width: 32, height: 32)
            }
            .disabled(step == 0)
            .accessibilityLabel("Back")

            ChunkyProgressBar(progress: Double(step + 1) / Double(total), tint: MirrieTheme.actives)
                .frame(height: 16)
        }
    }
}

struct ChunkyProgressBar: View {
    var progress: Double
    var tint: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(MirrieTheme.border)
                Capsule()
                    .fill(tint)
                    .frame(width: max(16, geo.size.width * min(1, progress)))
                    .overlay(alignment: .top) {
                        Capsule()
                            .fill(.white.opacity(0.35))
                            .frame(height: 4)
                            .padding(.horizontal, 8)
                            .padding(.top, 3)
                    }
                    .animation(.spring(response: 0.5, dampingFraction: 0.75), value: progress)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Progress \(Int(progress * 100)) percent")
    }
}

struct QuizStepView: View {
    let question: QuizQuestion
    let selection: String
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .center, spacing: 12) {
                    MirrieMascotView(mood: .idle, size: 76)
                        .frame(width: 84, height: 92)
                    MascotSpeechBubble(text: question.mascotLine)
                }
                .padding(.top, 18)

                Text(question.title)
                    .font(.mirrie(28, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 12) {
                    ForEach(question.options) { option in
                        Button {
                            onSelect(option.title)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: option.symbol)
                                    .font(.system(size: 20, weight: .bold))
                                    .frame(width: 40, height: 40)
                                    .background(Circle().fill(MirrieTheme.hydration.opacity(0.12)))
                                    .foregroundStyle(MirrieTheme.hydration)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(option.title)
                                        .font(.mirrie(17, weight: .heavy))
                                    Text(option.subtitle)
                                        .font(.mirrie(13, weight: .medium))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }
                                Spacer()
                                if selection == option.title {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundStyle(MirrieTheme.hydration)
                                        .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.tactileOption(selected: selection == option.title))
                    }
                }
                Text("Tap an answer — no typing needed")
                    .font(.mirrie(13, weight: .semibold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }
}

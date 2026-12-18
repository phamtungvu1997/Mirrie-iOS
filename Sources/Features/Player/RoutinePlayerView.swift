import Combine
import SwiftData
import SwiftUI
import UIKit

/// Guided Routine Detail & Step-by-Step Absorption Player in serene cloud-white Lovi styling.
/// Keeps screen awake during application and drives Mirrie's Live Activity countdown.
struct RoutinePlayerView: View {
    enum Phase {
        case lineup
        case playingStep
        case timer
        case victory
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let routine: RoutineRecord
    var onFinished: (() -> Void)? = nil

    @State private var phase: Phase
    @State private var currentIndex: Int = 0
    @State private var remainingSeconds: Int = 45
    @State private var totalWaitSeconds: Int = 45
    @State private var streakAfterCompletion: Int = 15

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(routine: RoutineRecord, initialPhase: Phase = .playingStep, onFinished: (() -> Void)? = nil) {
        self.routine = routine
        self.onFinished = onFinished
        _phase = State(initialValue: initialPhase)
        let steps = routine.orderedSteps
        let idx = (initialPhase == .playingStep || initialPhase == .timer) && steps.count > 1 ? 0 : 0
        _currentIndex = State(initialValue: idx)
        let wait = max(30, steps.indices.contains(idx) ? steps[idx].waitSeconds : 45)
        _totalWaitSeconds = State(initialValue: wait)
        _remainingSeconds = State(initialValue: initialPhase == .timer ? min(38, wait) : wait)
    }

    init(routine: RoutineRecord, startInTimerPreview: Bool, onFinished: (() -> Void)? = nil) {
        self.init(
            routine: routine,
            initialPhase: startInTimerPreview ? .timer : .playingStep,
            onFinished: onFinished
        )
    }

    private var steps: [RoutineStepRecord] { routine.orderedSteps }
    private var currentStep: RoutineStepRecord? { steps.indices.contains(currentIndex) ? steps[currentIndex] : steps.first }
    private var nextStep: RoutineStepRecord? { steps.indices.contains(currentIndex + 1) ? steps[currentIndex + 1] : nil }

    var body: some View {
        ZStack {
            MirrieTheme.cloudCanvas.ignoresSafeArea()

            switch phase {
            case .lineup, .playingStep:
                stepPlayerView
            case .timer:
                absorptionTimerView
            case .victory:
                CompletionView(
                    routine: routine,
                    xpEarned: 60,
                    streakCount: streakAfterCompletion,
                    onDone: {
                        onFinished?()
                        dismiss()
                    }
                )
            }
        }
        .preferredColorScheme(.light)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            MirrieLiveActivityController.shared.end()
        }
        .onReceive(ticker) { _ in
            guard phase == .timer else { return }
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                advanceAfterTimer()
            }
        }
    }

    // MARK: - Step-by-Step Guided Detail View
    private var stepPlayerView: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack(spacing: 12) {
                Tactile3DCircleButton(systemImage: "xmark", size: 40) {
                    dismiss()
                }
                .accessibilityLabel("Close routine")

                ShimmerProgressBar(
                    progress: Double(currentIndex + 1) / Double(max(1, steps.count))
                )

                Text("\(currentIndex + 1)/\(max(1, steps.count))")
                    .font(.system(size: 13.5, weight: .semibold, design: .default))
                    .monospacedDigit()
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 10)
            .padding(.bottom, 12)

            ScrollView(showsIndicators: false) {
                if let step = currentStep {
                    VStack(alignment: .leading, spacing: 18) {
                        // Clean "Step 1" dark-charcoal pill + category title
                        HStack(spacing: 10) {
                            Text("Step \(currentIndex + 1)")
                                .font(.system(size: 13, weight: .semibold, design: .default))
                                .monospacedDigit()
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(MirrieTheme.ink, in: Capsule())

                            Text(stepCategoryLabel(for: step))
                                .font(.system(size: 15, weight: .medium, design: .default))
                                .foregroundStyle(MirrieTheme.inkSecondary)

                            Spacer()

                            Text(routine.conflictTitles.isEmpty ? "Clash-Free" : "Balanced")
                                .font(.system(size: 12.5, weight: .medium, design: .default))
                                .foregroundStyle(MirrieTheme.sageFit)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(MirrieTheme.sageTint, in: Capsule())
                        }

                        // Hero pure-white step card
                        Tactile3DCard(cornerRadius: 26, padding: 22) {
                            VStack(alignment: .leading, spacing: 18) {
                                HStack(spacing: 16) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .fill(MirrieTheme.mistInset)
                                            .frame(width: 72, height: 72)
                                        GlossyBeautyTokenView(
                                            token: GlossyBeautyToken.forStep(title: step.title, family: step.ingredients.first),
                                            size: 48
                                        )
                                    }

                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(step.title)
                                            .font(.system(size: 21, weight: .semibold, design: .default))
                                            .foregroundStyle(MirrieTheme.ink)
                                            .fixedSize(horizontal: false, vertical: true)

                                        Text(step.waitSeconds > 0 ? "Wait \(step.waitSeconds)s before next layer" : "Apply evenly on clean skin")
                                            .font(.system(size: 14, weight: .regular, design: .default))
                                            .monospacedDigit()
                                            .foregroundStyle(MirrieTheme.inkSecondary)
                                    }
                                }

                                // Concentric #F3F3F6 "Why we picked it" / layering guidance inset
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("Why we picked it")
                                        .font(.system(size: 13, weight: .semibold, design: .default))
                                        .foregroundStyle(MirrieTheme.ink)
                                    Text(step.detail.isEmpty ? "Layered in optimal viscosity order so actives absorb without irritation." : step.detail)
                                        .font(.system(size: 14.5, weight: .regular, design: .default))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 14)
                                .overlay(alignment: .top) {
                                    Rectangle()
                                        .fill(Color.black.opacity(0.06))
                                        .frame(height: 0.5)
                                }

                                // Active ingredient pills if present
                                if !step.ingredients.isEmpty {
                                    HStack(spacing: 8) {
                                        ForEach(step.ingredients.prefix(3), id: \.rawValue) { ing in
                                            Text(ing.rawValue.capitalized)
                                                .font(.system(size: 12.5, weight: .medium, design: .default))
                                                .foregroundStyle(MirrieTheme.iris)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(MirrieTheme.irisTint, in: Capsule())
                                        }
                                    }
                                }
                            }
                        }

                        // Up next preview row
                        if let next = nextStep {
                            HStack(spacing: 12) {
                                Text("Up next")
                                    .font(.system(size: 13, weight: .medium, design: .default))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                                Text(next.title)
                                    .font(.system(size: 14.5, weight: .medium, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                    .lineLimit(1)
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(Color.black.opacity(0.04), lineWidth: 0.75)
                            }
                        }
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }

            // Primary soft-halo CTA
            VStack(spacing: 10) {
                Button(currentIndex + 1 < steps.count ? "Applied — Next Step" : "Finish Ritual") {
                    SoundAndHapticsEngine.shared.tap(.complete)
                    handleStepApplied()
                }
                .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                .accessibilityIdentifier("player.appliedNext")
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.bottom, 26)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.player")
    }

    // MARK: - Calm Absorption / Cure Countdown Timer
    private var absorptionTimerView: some View {
        VStack(spacing: 24) {
            HStack {
                Tactile3DCircleButton(systemImage: "xmark", size: 40) { dismiss() }
                Spacer()
                Text("Absorption Timer")
                    .font(.system(size: 15, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                Spacer()
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 10)

            Spacer()

            LuminousPearlView(mode: .breathing, size: 78)

            ZStack {
                SingleBeautyRing(
                    progress: Double(max(0, totalWaitSeconds - remainingSeconds)) / Double(max(1, totalWaitSeconds)),
                    color: MirrieTheme.iris,
                    secondaryColor: MirrieTheme.irisLight,
                    lineWidth: 10,
                    size: 188
                )
                VStack(spacing: 4) {
                    Text(formattedTime(remainingSeconds))
                        .font(.system(size: 42, weight: .semibold, design: .default))
                        .monospacedDigit()
                        .foregroundStyle(MirrieTheme.ink)
                    Text("Let it settle")
                        .font(.system(size: 14, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
            }

            if let next = nextStep {
                Text("Next: \(next.title)")
                    .font(.system(size: 16, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
            }

            HStack(spacing: 12) {
                Button("+15s") {
                    SoundAndHapticsEngine.shared.tap(.tick)
                    remainingSeconds += 15
                    totalWaitSeconds += 15
                }
                .buttonStyle(Tactile3DPillButtonStyle())

                Button("Skip Wait") {
                    SoundAndHapticsEngine.shared.tap(.pop)
                    advanceAfterTimer()
                }
                .buttonStyle(Tactile3DPillButtonStyle(fill: MirrieTheme.irisTint, border: MirrieTheme.iris.opacity(0.2), foreground: MirrieTheme.iris))
            }

            Spacer()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.timer")
    }

    private func handleStepApplied() {
        let wait = currentStep?.waitSeconds ?? 0
        if currentIndex + 1 < steps.count && wait >= 20 {
            totalWaitSeconds = wait
            remainingSeconds = wait
            MirrieLiveActivityController.shared.start(
                routineTitle: routine.title,
                emoji: routine.category == .pm ? "🌙" : "☀️",
                stepTitle: currentStep?.title ?? "Step",
                nextStepTitle: nextStep?.title ?? "Complete",
                seconds: wait
            )
            withAnimation(MirrieTheme.Motion.editorial) {
                phase = .timer
            }
        } else if currentIndex + 1 < steps.count {
            withAnimation(MirrieTheme.Motion.snappy) {
                currentIndex += 1
            }
        } else {
            completeRoutine()
        }
    }

    private func advanceAfterTimer() {
        MirrieLiveActivityController.shared.end()
        if currentIndex + 1 < steps.count {
            withAnimation(MirrieTheme.Motion.snappy) {
                currentIndex += 1
                phase = .playingStep
            }
        } else {
            completeRoutine()
        }
    }

    private func completeRoutine() {
        routine.lastCompletedAt = Date()
        routine.timesCompleted += 1
        if let profile = try? context.fetch(FetchDescriptor<UserProfileRecord>()).first {
            let result = StreakEngine().registerCompletion(profile.streakState, at: Date(), xp: 60)
            profile.streakState = result.state
            streakAfterCompletion = max(1, profile.currentStreak)
        }
        try? context.save()
        NotificationScheduler.shared.cancelTonightsStreakRescue()
        withAnimation(MirrieTheme.Motion.editorial) {
            phase = .victory
        }
    }

    private func stepCategoryLabel(for step: RoutineStepRecord) -> String {
        step.kind.title
    }

    private func formattedTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

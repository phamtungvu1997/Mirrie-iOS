import SwiftData
import SwiftUI
import UIKit

/// Flow 3: Dark-Mode-Ready Guided Player covering Screens 12 (Visual Bottle Lineup),
/// 13 (Tactile Card-Stack Player), and 14 (Breathing Absorption / Nail Cure Timer).
/// Automatically enforces Velvet Obsidian (#0B0D12 / #151821 / #252A38) for PM routines
/// and keeps the screen awake (isIdleTimerDisabled = true) for wet-hands-safe use.
struct RoutinePlayerView: View {
    enum Phase {
        case lineup      // Screen 12
        case playingStep // Screen 13
        case timer       // Screen 14
        case victory     // Screen 15
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let routine: RoutineRecord
    @State private var phase: Phase
    @State private var lineupTab: Int = 0 // 0: Step Order, 1: Ingredients & Safety
    @State private var currentIndex: Int = 0
    @State private var remainingSeconds: Int = 38
    @State private var totalWaitSeconds: Int = 45
    @State private var timerPulse = false
    @State private var addedMissingToRestock = false
    @State private var streakAfterCompletion = 15

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(routine: RoutineRecord, initialPhase: Phase = .lineup) {
        self.routine = routine
        _phase = State(initialValue: initialPhase)
        let steps = routine.orderedSteps
        if initialPhase == .playingStep || initialPhase == .timer {
            let preferredIndex = steps.count > 1 ? 1 : 0
            _currentIndex = State(initialValue: preferredIndex)
            let wait = max(30, steps[safe: preferredIndex]?.waitSeconds ?? 45)
            _totalWaitSeconds = State(initialValue: wait)
            _remainingSeconds = State(initialValue: initialPhase == .timer ? min(38, wait) : wait)
        }
    }

    private var steps: [RoutineStepRecord] { routine.orderedSteps }
    private var currentStep: RoutineStepRecord? { steps[safe: currentIndex] }
    private var nextStep: RoutineStepRecord? { steps[safe: currentIndex + 1] }
    private var isPMDark: Bool { routine.category == .pm }

    // Explicit V2 Dark-PM vs Light-AM tokens
    private var canvasBG: Color { isPMDark ? MirrieTheme.velvetObsidian : MirrieTheme.porcelain }
    private var cardBG: Color { isPMDark ? MirrieTheme.elevatedSlate : Color.white }
    private var cardBorder: Color { isPMDark ? MirrieTheme.darkBorder : MirrieTheme.coolPearl }
    private var primaryInk: Color { isPMDark ? Color.white : Color(hex: 0x111521) }
    private var secondaryInk: Color { isPMDark ? Color(hex: 0x99A3B8) : Color(hex: 0x626C82) }

    var body: some View {
        ZStack {
            canvasBG.ignoresSafeArea()

            switch phase {
            case .lineup:
                lineupScreen12
            case .playingStep:
                cardStackPlayerScreen13
            case .timer:
                breathingTimerScreen14
            case .victory:
                CompletionView(
                    routine: routine,
                    streakAfter: streakAfterCompletion,
                    xpEarned: 50,
                    onDone: { dismiss() }
                )
            }
        }
        .preferredColorScheme(isPMDark ? .dark : .light)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            MirrieLiveActivityController.shared.end()
        }
        .onReceive(ticker) { _ in
            guard phase == .timer, remainingSeconds > 0 else { return }
            remainingSeconds -= 1
            MirrieLiveActivityController.shared.update(
                stepTitle: currentStep?.title ?? "Absorbing",
                nextStepTitle: nextStep?.title ?? "Finish",
                secondsRemaining: remainingSeconds,
                totalSeconds: totalWaitSeconds,
                isPaused: false
            )
            if remainingSeconds == 0 {
                SoundAndHapticsEngine.shared.celebrate()
                advanceAfterStep()
            }
        }
    }

    // MARK: - Screen 12: Visual Bottle Lineup Overview (Pre-Start)
    private var lineupScreen12: some View {
        VStack(spacing: MirrieTheme.verticalRhythm) {
            HStack {
                Tactile3DCircleButton(
                    systemImage: "xmark",
                    size: 40,
                    fill: cardBG,
                    lip: isPMDark ? Color.black : MirrieTheme.borderStrong,
                    border: cardBorder,
                    foreground: primaryInk
                ) { dismiss() }
                Spacer()
                Text(isPMDark ? "PM DARK PLAYER" : "GUIDED PLAYER")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(secondaryInk)
                Spacer()
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 10)

            VStack(spacing: 4) {
                Text(routine.title)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(primaryInk)
                    .multilineTextAlignment(.center)
                Text("Line these up left-to-right on your sink before starting.")
                    .font(.system(.subheadline, design: .default).weight(.medium))
                    .foregroundStyle(secondaryInk)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Hero Shelf Illustration (1 -> 2 -> 3 -> 4)
            Tactile3DCard(cornerRadius: 26, padding: 18, fill: cardBG, borderColor: cardBorder) {
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        ForEach(Array(steps.prefix(4).enumerated()), id: \.element.id) { idx, step in
                            VStack(spacing: 6) {
                                GlossyBeautyTokenView(token: GlossyBeautyToken.forStep(title: step.title), size: 48)
                                Text("\(idx + 1)")
                                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(.white)
                                    .frame(width: 22, height: 22)
                                    .background(MirrieTheme.electricMatcha, in: Circle())
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    // Frosted glass shelf bar
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.45), Color.white.opacity(0.12)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 6)
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Quick Segmented Switcher: Step Order (4) | Ingredients & Safety (98%)
            HStack(spacing: 8) {
                segmentPill("Step Order (\(steps.count))", active: lineupTab == 0) { lineupTab = 0 }
                segmentPill("Ingredients & Safety (\(routine.harmonyScore)%)", active: lineupTab == 1) { lineupTab = 1 }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            ScrollView(showsIndicators: false) {
                if lineupTab == 0 {
                    VStack(spacing: 10) {
                        ForEach(Array(steps.enumerated()), id: \.element.id) { idx, step in
                            HStack(spacing: 12) {
                                Text("\(idx + 1)")
                                    .font(.system(.caption, design: .rounded).weight(.heavy))
                                    .monospacedDigit()
                                    .foregroundStyle(MirrieTheme.electricMatcha)
                                    .frame(width: 26, height: 26)
                                    .background(MirrieTheme.electricMatcha.opacity(0.16), in: Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(step.title)
                                        .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                        .foregroundStyle(primaryInk)
                                    Text(step.detail)
                                        .font(.system(.caption2, design: .default).weight(.medium))
                                        .foregroundStyle(secondaryInk)
                                        .lineLimit(1)
                                }
                                Spacer()
                                if step.waitSeconds > 0 {
                                    Text("⏱️ \(step.waitSeconds)s")
                                        .font(.system(.caption2, design: .rounded).weight(.heavy))
                                        .monospacedDigit()
                                        .foregroundStyle(MirrieTheme.hydration)
                                }
                            }
                            .padding(12)
                            .background(cardBG, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(cardBorder, lineWidth: 2))
                        }
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                } else {
                    VStack(spacing: 12) {
                        HarmonyScoreHeroCard(score: routine.harmonyScore, cycleSubtitle: "Clash-Free Verified", rings: routine.rings, compact: true)
                        Button(addedMissingToRestock ? "✓ Added to Restock List" : "+ Add missing items to Restock List") {
                            addedMissingToRestock = true
                            if let first = steps.first {
                                context.insert(ShoppingItemRecord(name: first.title, routineTitle: routine.title, note: "Added from lineup", isRestock: true))
                                try? context.save()
                            }
                        }
                        .buttonStyle(Tactile3DButtonStyle(variant: isPMDark ? .darkSurface : .secondary, minHeight: 48))
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                }
            }

            Button("LET'S GLOW — START (\(max(3, routine.estimatedMinutes)) MIN)") {
                currentIndex = 0
                withAnimation(MirrieTheme.Motion.snappy) { phase = .playingStep }
            }
            .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 60))
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.bottom, 16)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.playerLineup")
    }

    // MARK: - Screen 13: Tactile Card-Stack Player (Duolingo Focus Mode)
    private var cardStackPlayerScreen13: some View {
        VStack(spacing: 18) {
            // Top HUD: Close X, 4-segment glowing shimmer progress bar, mini cheering Mascot pill
            HStack(spacing: 12) {
                Tactile3DCircleButton(
                    systemImage: "xmark",
                    size: 40,
                    fill: cardBG,
                    lip: isPMDark ? Color.black : MirrieTheme.borderStrong,
                    border: cardBorder,
                    foreground: primaryInk
                ) { dismiss() }

                // 4-segment glowing shimmer progress bar
                HStack(spacing: 6) {
                    ForEach(0..<max(1, steps.count), id: \.self) { idx in
                        ShimmerProgressBar(
                            progress: idx <= currentIndex ? 1.0 : 0.0,
                            tint: MirrieTheme.electricMatcha,
                            trackColor: cardBorder,
                            height: 10
                        )
                    }
                }

                MirrieMascotView(mood: .cheering, size: 38)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 10)

            Spacer(minLength: 8)

            // Center Swipeable/Tactile 3D Card Stack (next step peeks subtly behind current card)
            ZStack {
                if nextStep != nil {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(cardBG.opacity(0.65))
                        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(cardBorder, lineWidth: 2))
                        .scaleEffect(0.93)
                        .offset(y: 22)
                        .frame(maxHeight: 430)
                }

                if let step = currentStep {
                    Tactile3DCard(
                        cornerRadius: 28,
                        padding: 24,
                        fill: cardBG,
                        borderColor: cardBorder,
                        showLip: true,
                        lipColor: isPMDark ? Color.black : MirrieTheme.borderStrong
                    ) {
                        VStack(spacing: 18) {
                            // Pill tag: STEP 2 OF 4 • TREATMENT
                            Text("STEP \(currentIndex + 1) OF \(max(1, steps.count)) • \(stepCategoryLabel(for: step))")
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .tracking(0.9)
                                .foregroundStyle(MirrieTheme.electricMatcha)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(MirrieTheme.electricMatcha.opacity(0.15), in: Capsule())

                            // Large glossy 3D bottle visual
                            GlossyBeautyTokenView(
                                token: GlossyBeautyToken.forStep(title: step.title),
                                size: 116
                            )
                            .padding(.vertical, 4)

                            // Product Name
                            Text(step.title)
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundStyle(primaryInk)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)

                            // Tactile Dosage Badge
                            Text(dosageBadge(for: step))
                                .font(.system(.caption, design: .rounded).weight(.heavy))
                                .foregroundStyle(MirrieTheme.sorbetRose)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(MirrieTheme.sorbetRose.opacity(0.16), in: Capsule())
                                .overlay(Capsule().strokeBorder(MirrieTheme.sorbetRose.opacity(0.45), lineWidth: 1.5))

                            // Crisp 14-word max instruction
                            Text(step.detail)
                                .font(.system(.body, design: .default).weight(.medium))
                                .foregroundStyle(secondaryInk)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            Spacer(minLength: 10)

            // Bottom Thumb Zone: Massive 3D Matcha button "APPLIED — NEXT STEP" (60pt height)
            Button("APPLIED — NEXT STEP") {
                SoundAndHapticsEngine.shared.tap(.complete)
                if let step = currentStep, step.waitSeconds > 0 {
                    totalWaitSeconds = step.waitSeconds
                    remainingSeconds = step.waitSeconds
                    MirrieLiveActivityController.shared.start(
                        routineTitle: routine.title,
                        emoji: "🧴",
                        stepTitle: "\(step.title) Absorbing",
                        nextStepTitle: nextStep?.title ?? "Finish",
                        seconds: step.waitSeconds
                    )
                    withAnimation(MirrieTheme.Motion.bouncy) { phase = .timer }
                } else {
                    advanceAfterStep()
                }
            }
            .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 60))
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.bottom, 18)
            .accessibilityIdentifier("player.appliedNext")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.player")
    }

    // MARK: - Screen 14: Breathing Absorption / Nail Cure Timer (Live Activity Synced)
    private var breathingTimerScreen14: some View {
        VStack(spacing: 18) {
            HStack {
                Tactile3DCircleButton(
                    systemImage: "xmark",
                    size: 40,
                    fill: cardBG,
                    lip: isPMDark ? Color.black : MirrieTheme.borderStrong,
                    border: cardBorder,
                    foreground: primaryInk
                ) { dismiss() }
                Spacer()
                Text("LIVE ACTIVITY SYNCED")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(MirrieTheme.hydration)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(MirrieTheme.hydration.opacity(0.16), in: Capsule())
                Spacer()
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 10)

            Spacer()

            // Center Card morph: Glowing concentric liquid ring + Mascot chilling in plush towel
            Tactile3DCard(cornerRadius: 28, padding: 26, fill: cardBG, borderColor: cardBorder, showLip: true, lipColor: isPMDark ? Color.black : MirrieTheme.borderStrong) {
                VStack(spacing: 20) {
                    Text(currentStep?.title ?? "Serum Dry-Down")
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(primaryInk)

                    ZStack {
                        // Ambient pulsing outer halo
                        Circle()
                            .fill(MirrieTheme.hydration.opacity(timerPulse ? 0.16 : 0.06))
                            .frame(width: 214, height: 214)
                            .scaleEffect(timerPulse ? 1.06 : 0.96)

                        SingleBeautyRing(
                            progress: Double(remainingSeconds) / Double(max(1, totalWaitSeconds)),
                            color: MirrieTheme.hydration,
                            lineWidth: 14,
                            size: 186
                        )

                        VStack(spacing: 8) {
                            MirrieMascotView(mood: .towelChill, size: 58)
                            Text(formattedTime(remainingSeconds))
                                .font(.system(size: 40, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(primaryInk)
                        }
                    }

                    Text("Let active absorb cleanly before \(nextStep?.title ?? "your next layer").")
                        .font(.system(.subheadline, design: .default).weight(.medium))
                        .foregroundStyle(secondaryInk)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 12) {
                        Button("+15s") {
                            remainingSeconds += 15
                            totalWaitSeconds += 15
                        }
                        .buttonStyle(
                            Tactile3DPillButtonStyle(
                                fill: MirrieTheme.hydration.opacity(0.18),
                                lip: MirrieTheme.frostLip,
                                border: MirrieTheme.hydration,
                                foreground: MirrieTheme.hydration
                            )
                        )

                        Button("Ready Early → Skip") {
                            advanceAfterStep()
                        }
                        .buttonStyle(
                            Tactile3DPillButtonStyle(
                                fill: cardBG,
                                lip: isPMDark ? Color.black : MirrieTheme.borderStrong,
                                border: cardBorder,
                                foreground: primaryInk
                            )
                        )
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    timerPulse = true
                }
            }

            Spacer()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.timer")
    }

    private func advanceAfterStep() {
        MirrieLiveActivityController.shared.end()
        if currentIndex + 1 < steps.count {
            withAnimation(MirrieTheme.Motion.snappy) {
                currentIndex += 1
                phase = .playingStep
            }
        } else {
            let repo = RoutineRepository(context: context)
            let outcome = repo.complete(routine)
            streakAfterCompletion = max(15, outcome.state.current)
            NotificationScheduler.shared.cancelTonightsStreakRescue()
            SoundAndHapticsEngine.shared.celebrate()
            withAnimation(MirrieTheme.Motion.bouncy) {
                phase = .victory
            }
        }
    }

    private func segmentPill(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(.caption, design: .rounded).weight(.heavy))
                .foregroundStyle(active ? .white : secondaryInk)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(active ? MirrieTheme.electricMatcha : cardBG, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(active ? MirrieTheme.electricMatcha : cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func stepCategoryLabel(for step: RoutineStepRecord) -> String {
        let low = step.title.lowercased()
        if low.contains("cleans") { return "CLEANSE" }
        if low.contains("retinol") || low.contains("serum") || low.contains("acid") { return "TREATMENT" }
        if low.contains("spf") { return "PROTECT" }
        return "SEAL & NOURISH"
    }

    private func dosageBadge(for step: RoutineStepRecord) -> String {
        let low = step.title.lowercased()
        if low.contains("retinol") { return "🫘 1 Pea-Size Dab" }
        if low.contains("spf") { return "✌️ Two-Finger Rule" }
        if low.contains("cleans") { return "🫧 1 Gentle Pump" }
        if low.contains("oil") { return "💧 2–3 Warm Drops" }
        return "✨ Thin Even Layer"
    }

    private func formattedTime(_ secs: Int) -> String {
        let m = secs / 60
        let s = secs % 60
        return String(format: "%02d:%02d", m, s)
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

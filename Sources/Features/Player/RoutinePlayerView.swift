import SwiftData
import SwiftUI

struct CompletionInfo: Equatable {
    var xp: Int
    var streak: Int
    var milestone: Int?
    var shieldEarned: Bool
    var shieldsUsed: Int
}

/// Duolingo-style guided routine player: shimmer segmented progress, one card per step, circular
/// absorption / dry countdown with haptic ticks, then a celebration + shareable Glow Scorecard.
struct RoutinePlayerView: View {
    let routine: RoutineRecord

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var index = 0
    @State private var remaining = 0
    @State private var timerRunning = false
    @State private var completion: CompletionInfo?
    @State private var cardID = UUID()

    private var steps: [RoutineStepRecord] { routine.orderedSteps }
    private var current: RoutineStepRecord? { steps.indices.contains(index) ? steps[index] : nil }

    var body: some View {
        ZStack {
            MirrieTheme.background.ignoresSafeArea()
            if let completion {
                CompletionView(routine: routine, info: completion) { dismiss() }
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
            } else {
                player
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: completion)
        .onAppear { loadStep() }
        .task(id: timerRunning) { await runTimer() }
    }

    private var player: some View {
        VStack(spacing: 18) {
            HStack(spacing: 14) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .frame(width: 32, height: 32)
                }
                .accessibilityLabel("Close player")
                SegmentedShimmerProgress(total: max(1, steps.count), completed: index, tint: routine.category.tint)
                    .frame(height: 14)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            if let step = current {
                ScrollView {
                    VStack(spacing: 22) {
                        StepCard(step: step, number: index + 1, total: steps.count, tint: routine.category.tint, conflictTitles: conflictTitles(for: step))
                            .id(cardID)
                            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)))

                        if step.waitSeconds > 0 {
                            CountdownRing(total: step.waitSeconds, remaining: remaining, running: timerRunning, tint: routine.category.tint)
                                .frame(width: 200, height: 200)
                            Button {
                                if remaining == 0 { remaining = step.waitSeconds }
                                timerRunning.toggle()
                            } label: {
                                Label(timerRunning ? "Pause timer" : (remaining == step.waitSeconds ? "Start \(step.kind == .baseCoat || step.kind == .color || step.kind == .topCoat ? "cure" : "absorb") timer" : "Resume"), systemImage: timerRunning ? "pause.fill" : "timer")
                            }
                            .buttonStyle(.tactileSecondary)
                            .frame(maxWidth: 260)
                        } else {
                            MirrieMascotView(mood: .timerZen, size: 110)
                                .frame(height: 140)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .scrollIndicators(.hidden)
            }

            Button {
                next()
            } label: {
                Text(index >= steps.count - 1 ? "Finish Routine" : (remaining > 0 && timerRunning ? "Skip wait · Next step" : "Done · Next step"))
            }
            .buttonStyle(.tactile(index >= steps.count - 1 ? MirrieTheme.actives : routine.category.tint, sound: index >= steps.count - 1 ? .complete : .pop))
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
    }

    private func conflictTitles(for step: RoutineStepRecord) -> [String] {
        guard !routine.conflictIDs.isEmpty else { return [] }
        let families = Set(step.ingredients)
        let risky: Set<IngredientFamily> = [.retinoid, .aha, .bha, .vitaminC, .benzoylPeroxide, .copperPeptide, .physicalExfoliant, .acetone, .nailBuffing, .heatTool]
        return families.isDisjoint(with: risky) ? [] : routine.conflictTitles
    }

    private func loadStep() {
        remaining = current?.waitSeconds ?? 0
        timerRunning = false
    }

    private func next() {
        if index >= steps.count - 1 {
            finish()
            return
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            index += 1
            cardID = UUID()
        }
        loadStep()
    }

    private func finish() {
        timerRunning = false
        let result = RoutineRepository(context: context).complete(routine)
        var milestone: Int?
        var shieldEarned = false
        var shieldsUsed = 0
        for event in result.events {
            switch event {
            case .milestone(let value): milestone = value
            case .shieldEarned: shieldEarned = true
            case .shieldsConsumed(let count): shieldsUsed = count
            default: break
            }
        }
        SoundAndHapticsEngine.shared.celebrate()
        completion = CompletionInfo(xp: StreakEngine.xpPerRoutine, streak: result.state.current, milestone: milestone, shieldEarned: shieldEarned, shieldsUsed: shieldsUsed)
    }

    private func runTimer() async {
        guard timerRunning else { return }
        while remaining > 0 {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
            remaining -= 1
            if remaining > 0 && remaining <= 5 {
                SoundAndHapticsEngine.shared.timerTick()
            }
        }
        SoundAndHapticsEngine.shared.notify(.success)
        SoundAndHapticsEngine.shared.play(.select)
        timerRunning = false
    }
}

struct StepCard: View {
    let step: RoutineStepRecord
    let number: Int
    let total: Int
    let tint: Color
    let conflictTitles: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("STEP \(number) OF \(total)")
                    .font(.mirrie(13, weight: .black))
                    .foregroundStyle(tint)
                Spacer()
                Label(step.kind.title, systemImage: step.kind.symbol)
                    .font(.mirrie(13, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            Text(step.title)
                .font(.mirrie(30, weight: .heavy))
                .foregroundStyle(MirrieTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !step.detail.isEmpty {
                Text(step.detail)
                    .font(.mirrie(17, weight: .medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !step.ingredients.isEmpty {
                HStack(spacing: 6) {
                    ForEach(step.ingredients.prefix(4), id: \.self) { family in
                        Text(family.displayName)
                            .font(.mirrie(12, weight: .bold))
                            .padding(.horizontal, 9).padding(.vertical, 4)
                            .background(Capsule().fill(tint.opacity(0.14)))
                            .foregroundStyle(tint)
                    }
                }
            }
            ForEach(conflictTitles, id: \.self) { title in
                Label("Heads up: \(title)", systemImage: "exclamationmark.triangle.fill")
                    .font(.mirrie(13, weight: .bold))
                    .foregroundStyle(MirrieTheme.danger)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .mirrieCard(padding: 20)
    }
}

/// Segmented progress bar where completed segments shimmer.
struct SegmentedShimmerProgress: View {
    let total: Int
    let completed: Int
    let tint: Color
    @State private var shimmer = false

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<total, id: \.self) { index in
                GeometryReader { geo in
                    ZStack {
                        Capsule().fill(index < completed ? tint : (index == completed ? tint.opacity(0.35) : MirrieTheme.border))
                        if index < completed {
                            LinearGradient(colors: [.white.opacity(0), .white.opacity(0.55), .white.opacity(0)], startPoint: .leading, endPoint: .trailing)
                                .frame(width: geo.size.width * 0.6)
                                .offset(x: shimmer ? geo.size.width : -geo.size.width)
                                .clipShape(Capsule())
                        }
                    }
                    .clipShape(Capsule())
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: completed)
        .onAppear {
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) { shimmer = true }
        }
    }
}

struct CountdownRing: View {
    let total: Int
    let remaining: Int
    let running: Bool
    let tint: Color

    var body: some View {
        ZStack {
            Circle().stroke(tint.opacity(0.15), lineWidth: 16)
            Circle()
                .trim(from: 0, to: total == 0 ? 0 : CGFloat(remaining) / CGFloat(total))
                .stroke(tint, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: remaining)
            VStack(spacing: 2) {
                Text(String(format: "%d:%02d", remaining / 60, remaining % 60))
                    .tabularRounded(44, weight: .black)
                    .foregroundStyle(MirrieTheme.ink)
                    .contentTransition(.numericText(countsDown: true))
                Text(running ? "absorbing…" : (remaining == 0 ? "ready!" : "wait time"))
                    .font(.mirrie(14, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
        }
        .padding(8)
    }
}

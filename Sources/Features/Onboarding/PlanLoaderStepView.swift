import Charts
import SwiftUI

/// Step 7: Cal AI "Building your custom plan…" animated checklist + 30-day projection curve.
struct PlanLoaderStepView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var percent = 0
    @State private var checked = 0
    @State private var done = false

    private var checklist: [String] {
        [
            "Reading your \(answers.skinType.isEmpty ? "skin" : answers.skinType.lowercased()) skin profile",
            "Loading 22 ingredient clash rules",
            "Building AM, PM, hair & nail routines",
            "Setting your Glow Streak goal"
        ]
    }

    struct ProjectionPoint: Identifiable {
        let id = UUID()
        let day: Int
        let score: Double
        let series: String
    }

    private var projection: [ProjectionPoint] {
        var points: [ProjectionPoint] = []
        for day in stride(from: 0, through: 30, by: 3) {
            let t = Double(day) / 30
            points.append(ProjectionPoint(day: day, score: 56 + 36 * (1 - pow(1 - t, 2.2)), series: "With Mirrie"))
            points.append(ProjectionPoint(day: day, score: 55 + 4 * sin(Double(day) / 4), series: "Guessing"))
        }
        return points
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(done ? "Your glow plan is ready" : "Building your custom plan…")
                        .font(.mirrie(28, weight: .heavy))
                        .foregroundStyle(MirrieTheme.ink)
                        .contentTransition(.opacity)

                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(percent)")
                            .tabularRounded(64, weight: .black)
                            .foregroundStyle(MirrieTheme.ink)
                            .contentTransition(.numericText(value: Double(percent)))
                        Text("%")
                            .font(.mirrie(28, weight: .heavy))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    ChunkyProgressBar(progress: Double(percent) / 100, tint: MirrieTheme.hydration)
                        .frame(height: 14)

                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(Array(checklist.enumerated()), id: \.offset) { index, item in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .strokeBorder(index < checked ? MirrieTheme.actives : MirrieTheme.border, lineWidth: 2)
                                        .background(Circle().fill(index < checked ? MirrieTheme.actives : .clear))
                                    if index < checked {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .black))
                                            .foregroundStyle(.white)
                                            .transition(.scale)
                                    }
                                }
                                .frame(width: 26, height: 26)
                                Text(item)
                                    .font(.mirrie(15, weight: .semibold))
                                    .foregroundStyle(index < checked ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                            }
                        }
                    }
                    .mirrieCard()

                    if done {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Projected Harmony Score")
                                .font(.mirrie(17, weight: .heavy))
                            Text("People with your profile reach 90+ in about 30 days when routines are clash-free.")
                                .font(.mirrie(13, weight: .medium))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                            Chart(projection) { point in
                                LineMark(
                                    x: .value("Day", point.day),
                                    y: .value("Score", point.score),
                                    series: .value("Plan", point.series)
                                )
                                .foregroundStyle(by: .value("Plan", point.series))
                                .interpolationMethod(.catmullRom)
                                .lineStyle(StrokeStyle(lineWidth: point.series == "With Mirrie" ? 4 : 2.5, lineCap: .round, dash: point.series == "With Mirrie" ? [] : [5, 5]))
                            }
                            .chartForegroundStyleScale(["With Mirrie": MirrieTheme.actives, "Guessing": MirrieTheme.inkSecondary])
                            .chartYScale(domain: 40...100)
                            .chartXAxis {
                                AxisMarks(values: [0, 10, 20, 30])
                            }
                            .frame(height: 180)
                        }
                        .mirrieCard()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            Button(done ? "See my plan" : "Building…") { onContinue() }
                .buttonStyle(.tactile(MirrieTheme.actives))
                .disabled(!done)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
        }
        .task { await runLoader() }
    }

    private func runLoader() async {
        guard !done else { return }
        for value in stride(from: 0, through: 100, by: 2) {
            try? await Task.sleep(for: .milliseconds(55))
            withAnimation(.snappy) { percent = value }
            let shouldCheck = min(checklist.count, value / 25)
            if shouldCheck > checked {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { checked = shouldCheck }
                SoundAndHapticsEngine.shared.play(.select)
                SoundAndHapticsEngine.shared.impact(.light)
            }
        }
        SoundAndHapticsEngine.shared.celebrate()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { done = true }
    }
}

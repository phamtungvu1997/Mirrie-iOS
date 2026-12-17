import Charts
import SwiftUI

/// Screen 06 — 1-Tap TikTok / IG Share-Sheet Pin Card + SwiftCharts Projection Curve.
struct ShareTutorialStepView: View {
    let onContinue: () -> Void

    private struct ProjectionPoint: Identifiable {
        let id = UUID()
        let week: Int
        let score: Double
        let series: String
    }

    private let chartData: [ProjectionPoint] = [
        ProjectionPoint(week: 1, score: 42, series: "Guided Mirrie Cycle"),
        ProjectionPoint(week: 2, score: 61, series: "Guided Mirrie Cycle"),
        ProjectionPoint(week: 3, score: 78, series: "Guided Mirrie Cycle"),
        ProjectionPoint(week: 4, score: 94, series: "Guided Mirrie Cycle"),
        ProjectionPoint(week: 1, score: 42, series: "Random Mixing"),
        ProjectionPoint(week: 2, score: 54, series: "Random Mixing"),
        ProjectionPoint(week: 3, score: 34, series: "Random Mixing"),
        ProjectionPoint(week: 4, score: 46, series: "Random Mixing")
    ]

    var body: some View {
        VStack(spacing: MirrieTheme.verticalRhythm) {
            VStack(alignment: .leading, spacing: 6) {
                Text("1-tap imports from any reel")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(MirrieTheme.ink)
                Text("Pin Mirrie in TikTok & Reels for instant clash checks.")
                    .font(.system(.subheadline, design: .default).weight(.medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Top Half: Native iOS Share-Sheet Pin Card
            Tactile3DCard(cornerRadius: 24, padding: 16) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(MirrieTheme.mintTint)
                            .frame(width: 54, height: 54)
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(MirrieTheme.electricMatchaLip)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Pin Mirrie in Share Sheet")
                            .font(.system(.subheadline, design: .rounded).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)
                        Text("Tap Share → Mirrie on TikTok, IG Reels, or YouTube Shorts.")
                            .font(.system(.caption, design: .default).weight(.medium))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .lineLimit(2)
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Bottom Half: SwiftCharts Projection Curve
            Tactile3DCard(cornerRadius: 24, padding: 18, showLip: true) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("30-Day Barrier Harmony")
                            .font(.system(.subheadline, design: .rounded).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)
                        Spacer()
                        Text("+52% Glow")
                            .font(.system(.caption2, design: .rounded).weight(.heavy))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(MirrieTheme.electricMatcha, in: Capsule())
                    }

                    Chart(chartData) { point in
                        if point.series == "Guided Mirrie Cycle" {
                            AreaMark(
                                x: .value("Week", point.week),
                                y: .value("Score", point.score)
                            )
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [MirrieTheme.electricMatcha.opacity(0.32), MirrieTheme.electricMatcha.opacity(0.02)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        }
                        LineMark(
                            x: .value("Week", point.week),
                            y: .value("Score", point.score),
                            series: .value("Series", point.series)
                        )
                        .interpolationMethod(point.series == "Guided Mirrie Cycle" ? .catmullRom : .linear)
                        .lineStyle(StrokeStyle(lineWidth: point.series == "Guided Mirrie Cycle" ? 3.5 : 2.5, dash: point.series == "Guided Mirrie Cycle" ? [] : [5, 4]))
                        .foregroundStyle(point.series == "Guided Mirrie Cycle" ? MirrieTheme.electricMatcha : MirrieTheme.barrier)
                    }
                    .chartYScale(domain: 20...100)
                    .chartXAxis {
                        AxisMarks(values: [1, 2, 3, 4]) { value in
                            AxisValueLabel {
                                if let w = value.as(Int.self) {
                                    Text("Wk \(w)")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                }
                            }
                        }
                    }
                    .chartYAxis(.hidden)
                    .frame(height: 155)

                    HStack(spacing: 16) {
                        legendDot(MirrieTheme.electricMatcha, "Guided Mirrie Cycle")
                        legendDot(MirrieTheme.barrier, "Random Product Mixing")
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            Spacer()

            Button("SEE MY FREE TRIAL", action: onContinue)
                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 16)
        }
    }

    private func legendDot(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(.system(.caption2, design: .rounded).weight(.bold))
                .foregroundStyle(MirrieTheme.inkSecondary)
        }
    }
}

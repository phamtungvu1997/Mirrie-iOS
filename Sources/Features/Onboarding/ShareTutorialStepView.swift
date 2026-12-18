import Charts
import SwiftUI

/// Step 5 — Share Sheet quick guide with soft-pink numbered badges & calm 30-day harmony curve.
struct ShareTutorialStepView: View {
    let onContinue: () -> Void

    private struct Point: Identifiable {
        let id = UUID()
        let week: String
        let score: Int
    }

    private let curve: [Point] = [
        Point(week: "Wk 1", score: 58),
        Point(week: "Wk 2", score: 74),
        Point(week: "Wk 3", score: 86),
        Point(week: "Wk 4", score: 96)
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    PearlSpeechHeader(
                        question: "Import routines right from TikTok or Reels",
                        subtitle: "Two taps whenever you save a video worth trying."
                    )

                    Tactile3DCard(cornerRadius: 22, padding: 18) {
                        VStack(alignment: .leading, spacing: 14) {
                            numberedStep(
                                number: "1",
                                title: "Tap Share on any beauty video",
                                detail: "Works with TikTok, Instagram Reels, and YouTube Shorts."
                            )
                            Divider().opacity(0.45)
                            numberedStep(
                                number: "2",
                                title: "Choose Mirrie in the Share Sheet",
                                detail: "We extract products, order each step, and flag ingredient clashes."
                            )
                        }
                    }

                    Tactile3DCard(cornerRadius: 22, padding: 18) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("30-Day Barrier Harmony")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                Spacer()
                                Text("+38% calm")
                                    .font(.system(size: 12.5, weight: .semibold, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(MirrieTheme.sageFit)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .background(MirrieTheme.sageTint, in: Capsule())
                            }

                            Chart(curve) { pt in
                                AreaMark(
                                    x: .value("Week", pt.week),
                                    yStart: .value("Min", 40),
                                    yEnd: .value("Harmony", pt.score)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [MirrieTheme.iris.opacity(0.22), MirrieTheme.iris.opacity(0.02)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )

                                LineMark(
                                    x: .value("Week", pt.week),
                                    y: .value("Harmony", pt.score)
                                )
                                .interpolationMethod(.catmullRom)
                                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                                .foregroundStyle(MirrieTheme.iris)

                                PointMark(
                                    x: .value("Week", pt.week),
                                    y: .value("Harmony", pt.score)
                                )
                                .foregroundStyle(MirrieTheme.iris)
                            }
                            .chartYScale(domain: 40...100)
                            .chartYAxis(.hidden)
                            .chartPlotStyle { plotArea in
                                plotArea.clipped()
                            }
                            .frame(height: 132)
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

    private func numberedStep(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(MirrieTheme.roseBlushTint)
                .frame(width: 30, height: 30)
                .overlay {
                    Text(number)
                        .font(.system(size: 14, weight: .semibold, design: .default))
                        .foregroundStyle(MirrieTheme.roseBlush)
                }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15.5, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                Text(detail)
                    .font(.system(size: 13.5, weight: .regular, design: .default))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

import SwiftUI

/// 9:16 vertical "receipt" scorecard built for TikTok / IG Stories. Uses static (non-animated)
/// rings so ImageRenderer captures the final state.
struct GlowScorecardView: View {
    let title: String
    let category: RoutineCategory
    let score: Int
    let rings: BeautyRings
    let streak: Int
    let xp: Int
    let steps: [String]
    let date: Date

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1CB0F6), Color(hex: 0xA560F0), Color(hex: 0xFF6B8B)], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: 14) {
                HStack {
                    Text("mirrie")
                        .font(.mirrie(30, weight: .black))
                        .foregroundStyle(.white)
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                        Text("\(streak)").monospacedDigit()
                    }
                    .font(.mirrie(20, weight: .heavy))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(Color(hex: 0xFF9600)))
                }
                VStack(spacing: 12) {
                    Text("GLOW SCORECARD")
                        .font(.mirrie(14, weight: .black))
                        .kerning(2)
                        .foregroundStyle(Color(hex: 0x6E6E78))
                    Text(title)
                        .font(.mirrie(22, weight: .heavy))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(hex: 0x14151A))
                    Text("\(category.title) · \(date.formatted(date: .abbreviated, time: .omitted))")
                        .font(.mirrie(12, weight: .bold))
                        .foregroundStyle(Color(hex: 0x6E6E78))

                    ZStack {
                        StaticRing(progress: rings.hydration, color: Color(hex: 0x1CB0F6), lineWidth: 12)
                            .frame(width: 150, height: 150)
                        StaticRing(progress: rings.activesBalance, color: Color(hex: 0x34C759), lineWidth: 12)
                            .frame(width: 120, height: 120)
                        StaticRing(progress: rings.barrierSafety, color: Color(hex: 0xFF6B8B), lineWidth: 12)
                            .frame(width: 90, height: 90)
                        Text("\(score)")
                            .font(.mirrie(30, weight: .black))
                            .monospacedDigit()
                            .foregroundStyle(Color(hex: 0x14151A))
                    }
                    .padding(.vertical, 4)

                    HStack(spacing: 14) {
                        ringLegend("Hydration", rings.hydration, Color(hex: 0x1CB0F6))
                        ringLegend("Actives", rings.activesBalance, Color(hex: 0x34C759))
                        ringLegend("Barrier", rings.barrierSafety, Color(hex: 0xFF6B8B))
                    }

                    dashed
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(steps.prefix(7).enumerated()), id: \.offset) { index, step in
                            HStack {
                                Text("\(index + 1). \(step)")
                                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                    .lineLimit(1)
                                Spacer()
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .black))
                            }
                            .foregroundStyle(Color(hex: 0x14151A))
                        }
                    }
                    dashed
                    HStack {
                        Text("TOTAL GLOW")
                            .font(.system(size: 14, weight: .black, design: .monospaced))
                        Spacer()
                        Text("+\(xp) XP")
                            .font(.system(size: 16, weight: .black, design: .monospaced))
                    }
                    .foregroundStyle(Color(hex: 0x14151A))
                }
                .padding(20)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: 0xFAFAFC)))

                Spacer(minLength: 0)
                Text("Clash-checked with Mirrie ✨")
                    .font(.mirrie(15, weight: .heavy))
                    .foregroundStyle(.white)
            }
            .padding(24)
        }
        .frame(width: 360, height: 640)
    }

    private var dashed: some View {
        Line()
            .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            .foregroundStyle(Color(hex: 0xD1D1D8))
            .frame(height: 1)
    }

    private func ringLegend(_ title: String, _ value: Double, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(Int((value * 100).rounded()))%")
                .font(.mirrie(15, weight: .heavy))
                .monospacedDigit()
                .foregroundStyle(color)
            Text(title)
                .font(.mirrie(10, weight: .bold))
                .foregroundStyle(Color(hex: 0x6E6E78))
        }
    }
}

struct StaticRing: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
    }
}

private struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.width, y: rect.midY))
        return p
    }
}

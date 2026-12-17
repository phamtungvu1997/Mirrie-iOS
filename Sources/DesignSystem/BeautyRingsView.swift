import SwiftUI

/// Apple Fitness-inspired luminous gradient circular ring gauge with strict monospacedDigit numerals.
struct SingleBeautyRing: View {
    let progress: Double
    let color: Color
    var secondaryColor: Color? = nil
    var lineWidth: CGFloat = 10
    var size: CGFloat = 56
    var trackOpacity: Double = 0.16

    private var ringGradient: LinearGradient {
        LinearGradient(
            colors: [color, secondaryColor ?? color.opacity(0.72)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(trackOpacity), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.04, min(1, progress)))
                .stroke(
                    ringGradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(0.28), radius: 5, y: 1)
        }
        .frame(width: size, height: size)
    }
}

/// Hero Cal AI / Apple Fitness "Harmony Score & 3 Rings" card with 28pt continuous squircle geometry.
struct HarmonyScoreHeroCard: View {
    let score: Int
    let cycleSubtitle: String
    let rings: BeautyRings
    var compact: Bool = false

    var body: some View {
        Tactile3DCard(cornerRadius: MirrieTheme.heroCardCorner, padding: compact ? 16 : 20) {
            HStack(spacing: compact ? 14 : 18) {
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(MirrieTheme.botanicalMint.opacity(0.08))
                            .frame(width: compact ? 98 : 112, height: compact ? 98 : 112)
                        SingleBeautyRing(
                            progress: Double(score) / 100.0,
                            color: MirrieTheme.botanicalMint,
                            secondaryColor: MirrieTheme.botanicalMintLight,
                            lineWidth: compact ? 10 : 12,
                            size: compact ? 96 : 110
                        )
                        VStack(spacing: 0) {
                            Text("\(score)")
                                .font(.system(size: compact ? 30 : 34, weight: .bold, design: .rounded))
                                .monospacedDigit()
                                .contentTransition(.numericText())
                                .foregroundStyle(MirrieTheme.ink)
                            Text("HARMONY")
                                .font(.system(size: 9, weight: .bold, design: .default))
                                .tracking(0.8)
                                .foregroundStyle(MirrieTheme.inkSecondary)
                        }
                    }
                    Text(cycleSubtitle)
                        .font(.system(.caption2, design: .default).weight(.semibold))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: compact ? 110 : 124)

                VStack(spacing: 12) {
                    HarmonyMetricRow(
                        symbol: "drop.fill",
                        label: "Hydration",
                        value: rings.hydration,
                        color: MirrieTheme.aquaDew,
                        secondaryColor: MirrieTheme.aquaDewLight
                    )
                    HarmonyMetricRow(
                        symbol: "sparkles",
                        label: "Actives",
                        value: rings.activesBalance,
                        color: MirrieTheme.botanicalMint,
                        secondaryColor: MirrieTheme.botanicalMintLight
                    )
                    HarmonyMetricRow(
                        symbol: "shield.fill",
                        label: "Barrier",
                        value: rings.barrierSafety,
                        color: MirrieTheme.roseQuartz,
                        secondaryColor: MirrieTheme.roseQuartzLight
                    )
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Harmony score \(score) out of 100. \(cycleSubtitle). Hydration \(Int(rings.hydration * 100)) percent, Actives \(Int(rings.activesBalance * 100)) percent, Barrier \(Int(rings.barrierSafety * 100)) percent.")
    }
}

struct HarmonyMetricRow: View {
    let symbol: String
    let label: String
    let value: Double
    let color: Color
    let secondaryColor: Color

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                SingleBeautyRing(progress: value, color: color, secondaryColor: secondaryColor, lineWidth: 4, size: 34)
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(label)
                        .font(.system(.caption, design: .default).weight(.semibold))
                        .foregroundStyle(MirrieTheme.ink)
                    Spacer()
                    Text("\(Int(round(value * 100)))%")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .foregroundStyle(color)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(color.opacity(0.14))
                        Capsule()
                            .fill(LinearGradient(colors: [color, secondaryColor], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(8, geo.size.width * max(0.05, min(1, value))))
                    }
                }
                .frame(height: 5.5)
            }
        }
    }
}

struct ThreeHarmonyRingsRow: View {
    let rings: BeautyRings
    var ringSize: CGFloat = 52
    var lineWidth: CGFloat = 5.5
    var textColor: Color = MirrieTheme.ink

    var body: some View {
        HStack(spacing: 18) {
            ringItem("Hydration", rings.hydration, MirrieTheme.aquaDew, MirrieTheme.aquaDewLight)
            ringItem("Actives", rings.activesBalance, MirrieTheme.botanicalMint, MirrieTheme.botanicalMintLight)
            ringItem("Barrier", rings.barrierSafety, MirrieTheme.roseQuartz, MirrieTheme.roseQuartzLight)
        }
    }

    private func ringItem(_ title: String, _ value: Double, _ color: Color, _ secondary: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                SingleBeautyRing(progress: value, color: color, secondaryColor: secondary, lineWidth: lineWidth, size: ringSize)
                Text("\(Int(round(value * 100)))%")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(textColor)
            }
            Text(title)
                .font(.system(size: 10, weight: .semibold, design: .default))
                .foregroundStyle(textColor.opacity(0.72))
                .lineLimit(1)
        }
    }
}

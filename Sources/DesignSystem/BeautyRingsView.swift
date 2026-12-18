import SwiftUI

/// Serene circular ring gauge with monospacedDigit numerals.
struct SingleBeautyRing: View {
    let progress: Double
    let color: Color
    var secondaryColor: Color? = nil
    var lineWidth: CGFloat = 9
    var size: CGFloat = 56
    var trackOpacity: Double = 0.14

    private var ringGradient: LinearGradient {
        LinearGradient(
            colors: [color, secondaryColor ?? color.opacity(0.75)],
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
        }
        .frame(width: size, height: size)
    }
}

/// Calm Harmony Score & 3 Rings summary card.
struct HarmonyScoreHeroCard: View {
    let score: Int
    let cycleSubtitle: String
    let rings: BeautyRings
    var compact: Bool = false

    var body: some View {
        Tactile3DCard(cornerRadius: MirrieTheme.cardCorner, padding: compact ? 16 : 20) {
            HStack(spacing: compact ? 14 : 18) {
                VStack(spacing: 8) {
                    ZStack {
                        SingleBeautyRing(
                            progress: Double(score) / 100.0,
                            color: MirrieTheme.sageFit,
                            secondaryColor: MirrieTheme.botanicalMintLight,
                            lineWidth: compact ? 9 : 10,
                            size: compact ? 88 : 102
                        )
                        VStack(spacing: 1) {
                            Text("\(score)")
                                .font(.system(size: compact ? 28 : 32, weight: .semibold, design: .default))
                                .monospacedDigit()
                                .contentTransition(.numericText())
                                .foregroundStyle(MirrieTheme.ink)
                            Text("Harmony")
                                .font(.system(size: 11, weight: .medium, design: .default))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                        }
                    }
                    Text(cycleSubtitle)
                        .font(.system(size: 12, weight: .medium, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: compact ? 106 : 118)

                VStack(spacing: 12) {
                    HarmonyMetricRow(
                        symbol: "drop.fill",
                        label: "Hydration",
                        value: rings.hydration,
                        color: MirrieTheme.iris,
                        secondaryColor: MirrieTheme.irisLight
                    )
                    HarmonyMetricRow(
                        symbol: "leaf.fill",
                        label: "Actives",
                        value: rings.activesBalance,
                        color: MirrieTheme.sageFit,
                        secondaryColor: MirrieTheme.botanicalMintLight
                    )
                    HarmonyMetricRow(
                        symbol: "shield.fill",
                        label: "Barrier",
                        value: rings.barrierSafety,
                        color: MirrieTheme.roseBlush,
                        secondaryColor: MirrieTheme.roseBlushLight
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
                SingleBeautyRing(progress: value, color: color, secondaryColor: secondaryColor, lineWidth: 3.5, size: 32)
                Image(systemName: symbol)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(label)
                        .font(.system(size: 13, weight: .medium, design: .default))
                        .foregroundStyle(MirrieTheme.ink)
                    Spacer()
                    Text("\(Int(round(value * 100)))%")
                        .font(.system(size: 13, weight: .semibold, design: .default))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(color.opacity(0.13))
                        Capsule()
                            .fill(LinearGradient(colors: [color, secondaryColor], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(8, geo.size.width * max(0.05, min(1, value))))
                    }
                }
                .frame(height: 5)
            }
        }
    }
}

struct ThreeHarmonyRingsRow: View {
    let rings: BeautyRings
    var ringSize: CGFloat = 52
    var lineWidth: CGFloat = 5
    var textColor: Color = MirrieTheme.ink

    var body: some View {
        HStack(spacing: 18) {
            ringItem("Hydration", rings.hydration, MirrieTheme.iris, MirrieTheme.irisLight)
            ringItem("Actives", rings.activesBalance, MirrieTheme.sageFit, MirrieTheme.botanicalMintLight)
            ringItem("Barrier", rings.barrierSafety, MirrieTheme.roseBlush, MirrieTheme.roseBlushLight)
        }
    }

    private func ringItem(_ title: String, _ value: Double, _ color: Color, _ secondary: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                SingleBeautyRing(progress: value, color: color, secondaryColor: secondary, lineWidth: lineWidth, size: ringSize)
                Text("\(Int(round(value * 100)))%")
                    .font(.system(size: 12, weight: .semibold, design: .default))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(textColor)
            }
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .default))
                .foregroundStyle(textColor.opacity(0.72))
                .lineLimit(1)
        }
    }
}

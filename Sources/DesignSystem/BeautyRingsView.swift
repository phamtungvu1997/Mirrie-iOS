import SwiftUI

/// A single spring-animated progress ring.
struct ProgressRing: View {
    var progress: Double
    var color: Color
    var lineWidth: CGFloat = 10
    var delay: Double = 0
    @State private var animated: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.16), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, animated)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.72).delay(delay)) {
                animated = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
                animated = newValue
            }
        }
    }
}

enum BeautyRingKind: String, CaseIterable, Identifiable, Sendable {
    case hydration
    case actives
    case barrier

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hydration: return "Hydration"
        case .actives: return "Actives Balance"
        case .barrier: return "Barrier Safety"
        }
    }

    var shortTitle: String {
        switch self {
        case .hydration: return "Hydration"
        case .actives: return "Actives"
        case .barrier: return "Barrier"
        }
    }

    var color: Color {
        switch self {
        case .hydration: return MirrieTheme.hydration
        case .actives: return MirrieTheme.actives
        case .barrier: return MirrieTheme.barrier
        }
    }

    var symbol: String {
        switch self {
        case .hydration: return "drop.fill"
        case .actives: return "flask.fill"
        case .barrier: return "shield.lefthalf.filled"
        }
    }

    func value(in rings: BeautyRings) -> Double {
        switch self {
        case .hydration: return rings.hydration
        case .actives: return rings.activesBalance
        case .barrier: return rings.barrierSafety
        }
    }
}

/// Apple-Fitness style concentric rings (Hydration outer, Actives middle, Barrier inner).
struct ConcentricBeautyRings: View {
    var rings: BeautyRings
    var lineWidth: CGFloat = 12
    var spacing: CGFloat = 3

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                ForEach(Array(BeautyRingKind.allCases.enumerated()), id: \.element) { index, kind in
                    let inset = CGFloat(index) * (lineWidth + spacing)
                    ProgressRing(progress: kind.value(in: rings), color: kind.color, lineWidth: lineWidth, delay: Double(index) * 0.12)
                        .frame(width: side - inset * 2, height: side - inset * 2)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

/// Cal AI "macro" card: one ring with an icon inside and the percentage below.
struct MacroRingTile: View {
    var kind: BeautyRingKind
    var value: Double
    var delay: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(Int((value * 100).rounded()))")
                    .tabularRounded(22)
                    .foregroundStyle(MirrieTheme.ink)
                    .contentTransition(.numericText(value: value))
                Text("%")
                    .font(.mirrie(13, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            Text(kind.shortTitle)
                .font(.mirrie(13, weight: .semibold))
                .foregroundStyle(MirrieTheme.inkSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            ZStack {
                ProgressRing(progress: value, color: kind.color, lineWidth: 7, delay: delay)
                Image(systemName: kind.symbol)
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundStyle(kind.color)
            }
            .frame(width: 58, height: 58)
            .frame(maxWidth: .infinity)
        }
        .mirrieCard(padding: 12, corner: 18)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(kind.title) \(Int(value * 100)) percent")
    }
}

/// Big hero 0–100 Routine Harmony Score ring.
struct HarmonyScoreRing: View {
    var score: Int
    var size: CGFloat = 132
    var lineWidth: CGFloat = 13

    var tint: Color {
        switch score {
        case 80...: return MirrieTheme.actives
        case 60..<80: return MirrieTheme.flame
        default: return MirrieTheme.danger
        }
    }

    var body: some View {
        ZStack {
            ProgressRing(progress: Double(score) / 100, color: tint, lineWidth: lineWidth)
            VStack(spacing: 0) {
                Text("\(score)")
                    .tabularRounded(size * 0.32, weight: .black)
                    .foregroundStyle(MirrieTheme.ink)
                    .contentTransition(.numericText(value: Double(score)))
                Text("Harmony")
                    .font(.mirrie(size * 0.095, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Routine Harmony Score \(score) out of 100")
    }
}

/// Hero card: Harmony score + the three Beauty Rings, Cal AI dashboard style.
struct BeautyRingsCard: View {
    var score: Int
    var rings: BeautyRings
    var subtitle: String

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 18) {
                HarmonyScoreRing(score: score)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Glow Score")
                        .font(.mirrie(22, weight: .heavy))
                        .foregroundStyle(MirrieTheme.ink)
                    Text(subtitle)
                        .font(.mirrie(14, weight: .medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(BeautyRingKind.allCases) { kind in
                        HStack(spacing: 6) {
                            Circle().fill(kind.color).frame(width: 8, height: 8)
                            Text(kind.title)
                                .font(.mirrie(12, weight: .semibold))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .mirrieCard()
            HStack(spacing: 10) {
                ForEach(Array(BeautyRingKind.allCases.enumerated()), id: \.element) { index, kind in
                    MacroRingTile(kind: kind, value: kind.value(in: rings), delay: 0.1 * Double(index))
                }
            }
        }
    }
}

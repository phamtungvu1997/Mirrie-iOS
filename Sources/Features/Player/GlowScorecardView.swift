import SwiftUI

/// Clean pure-white shareable routine receipt card.
struct GlowScorecardView: View {
    let routineTitle: String
    let score: Int
    let streak: Int
    let rings: BeautyRings
    let products: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                HStack(spacing: 8) {
                    LuminousPearlView(mode: .calm, size: 28)
                    Text("Mirrie")
                        .font(.system(size: 15, weight: .semibold, design: .default))
                        .foregroundStyle(MirrieTheme.ink)
                }
                Spacer()
                Text("\(streak)-day rhythm")
                    .font(.system(size: 12.5, weight: .semibold, design: .default))
                    .monospacedDigit()
                    .foregroundStyle(MirrieTheme.roseBlush)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(MirrieTheme.roseBlushTint, in: Capsule())
            }

            HStack(alignment: .firstTextBaseline) {
                Text(routineTitle)
                    .font(.system(size: 20, weight: .semibold, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                    .lineLimit(2)
                Spacer()
                Text("\(score)%")
                    .font(.system(size: 22, weight: .semibold, design: .default))
                    .monospacedDigit()
                    .foregroundStyle(MirrieTheme.sageFit)
            }

            ThreeHarmonyRingsRow(rings: rings, ringSize: 52, lineWidth: 5, textColor: MirrieTheme.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(products.prefix(4).enumerated()), id: \.offset) { idx, name in
                    HStack(spacing: 10) {
                        Text("0\(idx + 1)")
                            .font(.system(size: 12, weight: .medium, design: .default))
                            .monospacedDigit()
                            .foregroundStyle(MirrieTheme.inkSecondary)
                        Text(name)
                            .font(.system(size: 14, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(MirrieTheme.iris)
                    }
                    if idx < min(products.count, 4) - 1 {
                        Divider().opacity(0.45)
                    }
                }
            }
            .padding(14)
            .background(MirrieTheme.mistInset, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.05), lineWidth: 0.75)
                }
                .shadow(color: MirrieTheme.cardShadow, radius: 16, y: 5)
        }
    }
}

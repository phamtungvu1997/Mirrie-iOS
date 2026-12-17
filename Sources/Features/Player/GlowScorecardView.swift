import SwiftUI

/// Center Exportable 9:16 Vertical Story Card ("The Glow Receipt") — Spotify Wrapped / Strava Run overlay style.
struct GlowScorecardView: View {
    enum Style: String, CaseIterable, Identifiable {
        case editorialCream = "Editorial Cream"
        case transparentOverlay = "Selfie Glass"
        case velvetDark = "PM Velvet"
        var id: String { rawValue }
    }

    let routineTitle: String
    let score: Int
    let rings: BeautyRings
    let streak: Int
    let products: [String]
    var style: Style = .editorialCream

    private var isDarkCard: Bool { style == .velvetDark }
    private var ink: Color { isDarkCard ? .white : Color(hex: 0x111521) }
    private var subInk: Color { isDarkCard ? Color(hex: 0x99A3B8) : Color(hex: 0x626C82) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Top Receipt Header
            HStack {
                HStack(spacing: 6) {
                    MirrieMascotView(mood: .celebrating, size: 28)
                    Text("MIRRIE GLOW RECEIPT")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .tracking(1.0)
                        .foregroundStyle(subInk)
                }
                Spacer()
                Text("🔥 \(streak)-DAY STREAK")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(MirrieTheme.flame)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(MirrieTheme.flame.opacity(0.16), in: Capsule())
            }

            // Routine Title + Score Pill
            HStack(alignment: .center) {
                Text(routineTitle)
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundStyle(ink)
                    .lineLimit(2)
                Spacer()
                Text("\(score)%")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(MirrieTheme.electricMatcha)
            }

            // 3 Filled Harmony Rings
            ThreeHarmonyRingsRow(rings: rings, ringSize: 50, lineWidth: 5.5, textColor: ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)

            // Aesthetic Stacked Product List
            VStack(alignment: .leading, spacing: 7) {
                ForEach(Array(products.prefix(4).enumerated()), id: \.offset) { idx, name in
                    HStack(spacing: 8) {
                        Text("0\(idx + 1)")
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(MirrieTheme.sorbetRose)
                        Text(name)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(ink)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(MirrieTheme.electricMatcha)
                    }
                }
            }
            .padding(12)
            .background((isDarkCard ? Color.white.opacity(0.06) : Color.black.opacity(0.035)), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            // Footer watermark
            HStack {
                Text("Clash-Free ✓ • Skin Cycling")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(subInk)
                Spacer()
                Text("mirrie.app")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(MirrieTheme.sorbetRose)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background {
            switch style {
            case .editorialCream:
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color(hex: 0xFFFDF8))
            case .transparentOverlay:
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xFFEAF0).opacity(0.92), Color(hex: 0xE8F7FE).opacity(0.92)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            case .velvetDark:
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(MirrieTheme.elevatedSlate)
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(isDarkCard ? MirrieTheme.darkBorder : MirrieTheme.coolPearl, lineWidth: 2)
        }
    }
}

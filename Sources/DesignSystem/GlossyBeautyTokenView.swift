import SwiftUI

/// Glossy 3D miniature beauty tokens replacing generic flat line icons across all 18 screens.
enum GlossyBeautyToken: String, CaseIterable, Sendable {
    case dropper       // Frosted serum dropper bottle
    case creamJar      // Pearl barrier cream jar
    case nailBrush     // Glossy gel nail polish brush
    case hairComb      // Silk hair comb & oil drop
    case sparkFolder   // Sparkling TikTok / Reel folder
    case cleanser      // Foaming pump cleanser bottle
    case retinol       // Encapsulated retinol amber/slate bottle
    case spfTube       // Dewy SPF tube
    case flame         // Glowing 3D solar flame
    case iceShield     // Frosted crystal ice shield
    case chest         // Golden 3-day streak bonus chest
    case prism         // Glowing 3D glass prism

    static func forStep(title: String, family: IngredientFamily? = nil) -> GlossyBeautyToken {
        let low = title.lowercased()
        if low.contains("cleans") || low.contains("wash") || low.contains("foam") { return .cleanser }
        if low.contains("retinol") || low.contains("retinoid") || low.contains("tret") { return .retinol }
        if low.contains("spf") || low.contains("sunscreen") { return .spfTube }
        if low.contains("nail") || low.contains("cuticle") || low.contains("gel") || low.contains("polish") { return .nailBrush }
        if low.contains("hair") || low.contains("scalp") || low.contains("mask") || low.contains("gloss") || low.contains("shampoo") { return .hairComb }
        if low.contains("cream") || low.contains("moistur") || low.contains("barrier") || low.contains("balm") { return .creamJar }
        if let family {
            switch family {
            case .retinoid: return .retinol
            case .spf: return .spfTube
            case .ceramide, .squalane, .centella: return .creamJar
            case .gelPolish, .cuticleOil, .baseCoat, .topCoat, .uvCure: return .nailBrush
            case .hairOil, .bondBuilder, .heatProtectant: return .hairComb
            default: return .dropper
            }
        }
        return .dropper
    }
}

struct GlossyBeautyTokenView: View {
    let token: GlossyBeautyToken
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            switch token {
            case .dropper: dropperView
            case .creamJar: creamJarView
            case .nailBrush: nailBrushView
            case .hairComb: hairCombView
            case .sparkFolder: sparkFolderView
            case .cleanser: cleanserView
            case .retinol: retinolView
            case .spfTube: spfTubeView
            case .flame: flameView
            case .iceShield: iceShieldView
            case .chest: chestView
            case .prism: prismView
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    // MARK: - 1. Frosted Dropper Bottle
    private var dropperView: some View {
        let s = size
        return ZStack {
            // Soft base shadow
            Ellipse()
                .fill(MirrieTheme.hydration.opacity(0.22))
                .frame(width: s * 0.62, height: s * 0.14)
                .offset(y: s * 0.42)
            // Pipette bulb
            Capsule()
                .fill(LinearGradient(colors: [Color(hex: 0xFFFFFF), Color(hex: 0xD8E1EE)], startPoint: .top, endPoint: .bottom))
                .frame(width: s * 0.18, height: s * 0.24)
                .offset(y: -s * 0.34)
            // Collar
            RoundedRectangle(cornerRadius: s * 0.06, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0xF3F6FA), Color(hex: 0xB8C4D6)], startPoint: .leading, endPoint: .trailing))
                .frame(width: s * 0.30, height: s * 0.11)
                .offset(y: -s * 0.18)
            // Frosted cyan-mint glass body
            RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x8BE4FF), MirrieTheme.hydration, Color(hex: 0x0A7EC2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.50, height: s * 0.54)
                .offset(y: s * 0.12)
                .overlay {
                    // Inner label
                    RoundedRectangle(cornerRadius: s * 0.08, style: .continuous)
                        .fill(Color.white.opacity(0.86))
                        .frame(width: s * 0.34, height: s * 0.22)
                        .offset(y: s * 0.14)
                }
                .overlay {
                    // Glossy vertical specular highlight
                    Capsule()
                        .fill(Color.white.opacity(0.55))
                        .frame(width: s * 0.08, height: s * 0.36)
                        .offset(x: -s * 0.14, y: s * 0.10)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.55), lineWidth: 1.2)
                        .frame(width: s * 0.50, height: s * 0.54)
                        .offset(y: s * 0.12)
                }
        }
    }

    // MARK: - 2. Pearl Barrier Cream Jar
    private var creamJarView: some View {
        let s = size
        return ZStack {
            Ellipse()
                .fill(MirrieTheme.barrier.opacity(0.20))
                .frame(width: s * 0.72, height: s * 0.14)
                .offset(y: s * 0.36)
            // Pearl jar body
            RoundedRectangle(cornerRadius: s * 0.18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFFF5F8), Color(hex: 0xFFD6E2), Color(hex: 0xF3A6BD)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.72, height: s * 0.44)
                .offset(y: s * 0.12)
                .overlay {
                    RoundedRectangle(cornerRadius: s * 0.18, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.8), lineWidth: 1.2)
                        .frame(width: s * 0.72, height: s * 0.44)
                        .offset(y: s * 0.12)
                }
            // Glossy rose-gold cap
            RoundedRectangle(cornerRadius: s * 0.12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFF8AA8), MirrieTheme.sorbetRose, MirrieTheme.sorbetRoseLip],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.76, height: s * 0.22)
                .offset(y: -s * 0.14)
                .overlay {
                    Capsule()
                        .fill(Color.white.opacity(0.55))
                        .frame(width: s * 0.44, height: s * 0.05)
                        .offset(y: -s * 0.20)
                }
        }
    }

    // MARK: - 3. Glossy Gel Nail Polish Brush
    private var nailBrushView: some View {
        let s = size
        return ZStack {
            Ellipse()
                .fill(MirrieTheme.sorbetRose.opacity(0.22))
                .frame(width: s * 0.58, height: s * 0.14)
                .offset(y: s * 0.42)
            // Tall cap
            RoundedRectangle(cornerRadius: s * 0.08, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0x3A4154), Color(hex: 0x151821)], startPoint: .leading, endPoint: .trailing))
                .frame(width: s * 0.22, height: s * 0.34)
                .offset(y: -s * 0.24)
            // Glossy sorbet-rose glass bottle
            RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFF88A6), MirrieTheme.sorbetRose, MirrieTheme.sorbetRoseLip],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.54, height: s * 0.46)
                .offset(y: s * 0.16)
                .overlay {
                    Capsule()
                        .fill(Color.white.opacity(0.55))
                        .frame(width: s * 0.09, height: s * 0.28)
                        .offset(x: -s * 0.15, y: s * 0.14)
                }
                .overlay {
                    // Sparkle glint
                    Image(systemName: "sparkle")
                        .font(.system(size: s * 0.22, weight: .bold))
                        .foregroundStyle(.white)
                        .offset(x: s * 0.18, y: -s * 0.08)
                }
        }
    }

    // MARK: - 4. Silk Hair Comb & Oil Drop
    private var hairCombView: some View {
        let s = size
        return ZStack {
            // Golden oil drop behind
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFFE580), MirrieTheme.gold, MirrieTheme.flame],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.44, height: s * 0.44)
                .offset(x: s * 0.16, y: -s * 0.14)
                .overlay {
                    Circle()
                        .fill(Color.white.opacity(0.6))
                        .frame(width: s * 0.12, height: s * 0.12)
                        .offset(x: s * 0.08, y: -s * 0.22)
                }
            // Glossy mint-emerald comb icon pill
            RoundedRectangle(cornerRadius: s * 0.18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x6EF285), MirrieTheme.electricMatcha, MirrieTheme.electricMatchaLip],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.58, height: s * 0.58)
                .offset(x: -s * 0.08, y: s * 0.10)
                .overlay {
                    Image(systemName: "comb.fill")
                        .font(.system(size: s * 0.30, weight: .bold))
                        .foregroundStyle(.white)
                        .offset(x: -s * 0.08, y: s * 0.10)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: s * 0.18, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.6), lineWidth: 1.2)
                        .frame(width: s * 0.58, height: s * 0.58)
                        .offset(x: -s * 0.08, y: s * 0.10)
                }
        }
    }

    // MARK: - 5. Sparkling TikTok / Reel Folder
    private var sparkFolderView: some View {
        let s = size
        return ZStack {
            RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0x262C3D), Color(hex: 0x111521)], startPoint: .top, endPoint: .bottom))
                .frame(width: s * 0.76, height: s * 0.56)
                .offset(y: s * 0.06)
                .overlay {
                    Image(systemName: "play.fill")
                        .font(.system(size: s * 0.24, weight: .bold))
                        .foregroundStyle(MirrieTheme.electricMatcha)
                        .offset(y: s * 0.06)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.28), lineWidth: 1.2)
                        .frame(width: s * 0.76, height: s * 0.56)
                        .offset(y: s * 0.06)
                }
            Image(systemName: "sparkles")
                .font(.system(size: s * 0.28, weight: .bold))
                .foregroundStyle(MirrieTheme.sorbetRose)
                .offset(x: s * 0.24, y: -s * 0.24)
        }
    }

    // MARK: - 6. Foaming Pump Cleanser
    private var cleanserView: some View {
        let s = size
        return ZStack {
            // Pump nozzle
            RoundedRectangle(cornerRadius: s * 0.04)
                .fill(Color.white)
                .frame(width: s * 0.28, height: s * 0.08)
                .offset(x: s * 0.06, y: -s * 0.36)
            Rectangle()
                .fill(Color(hex: 0xDCE3EE))
                .frame(width: s * 0.10, height: s * 0.16)
                .offset(y: -s * 0.26)
            // Body
            RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xA2F5B2), MirrieTheme.electricMatcha, MirrieTheme.electricMatchaLip],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.52, height: s * 0.56)
                .offset(y: s * 0.12)
                .overlay {
                    Capsule()
                        .fill(Color.white.opacity(0.5))
                        .frame(width: s * 0.08, height: s * 0.34)
                        .offset(x: -s * 0.14, y: s * 0.10)
                }
        }
    }

    // MARK: - 7. Encapsulated Retinol Bottle
    private var retinolView: some View {
        let s = size
        return ZStack {
            RoundedRectangle(cornerRadius: s * 0.06)
                .fill(Color(hex: 0x2A3142))
                .frame(width: s * 0.26, height: s * 0.18)
                .offset(y: -s * 0.28)
            RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFFB366), MirrieTheme.flame, Color(hex: 0xB85600)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.50, height: s * 0.56)
                .offset(y: s * 0.12)
                .overlay {
                    Text("0.5%")
                        .font(.system(size: s * 0.17, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .offset(y: s * 0.12)
                }
                .overlay {
                    Capsule()
                        .fill(Color.white.opacity(0.45))
                        .frame(width: s * 0.07, height: s * 0.32)
                        .offset(x: -s * 0.16, y: s * 0.10)
                }
        }
    }

    // MARK: - 8. Dewy SPF Tube
    private var spfTubeView: some View {
        let s = size
        return ZStack {
            RoundedRectangle(cornerRadius: s * 0.12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFFF2A6), MirrieTheme.gold, MirrieTheme.flame],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.48, height: s * 0.62)
                .offset(y: -s * 0.04)
                .overlay {
                    Text("SPF")
                        .font(.system(size: s * 0.18, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(hex: 0x4A2600))
                        .offset(y: -s * 0.04)
                }
            RoundedRectangle(cornerRadius: s * 0.06)
                .fill(Color.white)
                .frame(width: s * 0.30, height: s * 0.16)
                .offset(y: s * 0.34)
        }
    }

    // MARK: - 9. Glowing 3D Solar Flame
    private var flameView: some View {
        let s = size
        return ZStack {
            Circle()
                .fill(MirrieTheme.flame.opacity(0.22))
                .frame(width: s * 0.92, height: s * 0.92)
            Image(systemName: "flame.fill")
                .font(.system(size: s * 0.66, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: 0xFFE566), MirrieTheme.flame, Color(hex: 0xFF4D2E)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: MirrieTheme.flame.opacity(0.45), radius: 6, y: 2)
        }
    }

    // MARK: - 10. Frosted Crystal Ice Shield
    private var iceShieldView: some View {
        let s = size
        return ZStack {
            Circle()
                .fill(MirrieTheme.frost.opacity(0.20))
                .frame(width: s * 0.92, height: s * 0.92)
            Image(systemName: "shield.fill")
                .font(.system(size: s * 0.64, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: 0xBAE6FD), MirrieTheme.frost, MirrieTheme.frostLip],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    Image(systemName: "snowflake")
                        .font(.system(size: s * 0.28, weight: .heavy))
                        .foregroundStyle(.white)
                }
        }
    }

    // MARK: - 11. Golden Bonus Chest
    private var chestView: some View {
        let s = size
        return ZStack {
            RoundedRectangle(cornerRadius: s * 0.16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFFE875), MirrieTheme.gold, MirrieTheme.goldLip],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.78, height: s * 0.62)
                .overlay {
                    Rectangle()
                        .fill(Color.white.opacity(0.45))
                        .frame(height: s * 0.08)
                }
                .overlay {
                    Circle()
                        .fill(Color.white)
                        .frame(width: s * 0.18, height: s * 0.18)
                }
        }
    }

    // MARK: - 12. Glowing 3D Glass Prism
    private var prismView: some View {
        let s = size
        return ZStack {
            RoundedRectangle(cornerRadius: s * 0.22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [MirrieTheme.hydration, MirrieTheme.electricMatcha, MirrieTheme.sorbetRose],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 0.76, height: s * 0.76)
                .rotationEffect(.degrees(12))
                .overlay {
                    RoundedRectangle(cornerRadius: s * 0.22, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.85), lineWidth: 1.8)
                        .frame(width: s * 0.76, height: s * 0.76)
                        .rotationEffect(.degrees(12))
                }
            Image(systemName: "sparkles")
                .font(.system(size: s * 0.34, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

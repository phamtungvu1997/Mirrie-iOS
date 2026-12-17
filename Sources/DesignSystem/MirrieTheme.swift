import SwiftUI
import UIKit

/// Mirrie design tokens: Warm Editorial Ivory / Blush / Coral / Terracotta / Sage / Obsidian.
/// Crisp 1.5–2pt borders, bold tabular SF Pro Rounded numerals, and deliberate tactile warmth
/// with zero generic AI gradients or purple defaults.
enum MirrieTheme {
    // MARK: Brand & Beauty Ring accents
    /// Ring 1: Hydration clarity (crisp sky blue).
    static let hydration = Color(hex: 0x2D8CFF)
    /// Ring 2: Actives Balance (botanical sage green).
    static let actives = Color(hex: 0x2FA36B)
    /// Ring 3: Barrier Safety (warm coral rose).
    static let barrier = Color(hex: 0xE85D75)

    // MARK: Editorial accents
    /// Warm terracotta for primary highlights, editorial ribbons, and milestones.
    static let terracotta = Color(hex: 0xD96B43)
    /// Soft blush tint for warm editorial pill backgrounds & mascot cheeks.
    static let blush = Color(light: 0xFCE8EC, dark: 0x352026)
    /// Solar amber-terracotta for Glow Streaks and urgency badges.
    static let flame = Color(hex: 0xE87424)
    /// Cool frost blue for Freeze Shields.
    static let frost = Color(hex: 0x3B9ED8)
    /// Warm gold for Milestone Chests & XP rewards.
    static let gold = Color(hex: 0xE5A91A)
    /// Unmistakable crimson for Clash Alert callouts.
    static let danger = Color(hex: 0xD93B3B)

    // MARK: Adaptive surfaces (Warm Ivory / Velvet Obsidian)
    static let ivory = Color(hex: 0xFAF7F2)
    static let alabaster = ivory
    static let obsidian = Color(hex: 0x111010)
    static let background = Color(light: 0xFAF7F2, dark: 0x111010)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1A1818)
    static let surfaceRaised = Color(light: 0xF3EDE4, dark: 0x242120)
    static let border = Color(light: 0xE7DFD3, dark: 0x2F2B28)
    static let borderStrong = Color(light: 0xD5C9B8, dark: 0x423D39)
    static let ink = Color(light: 0x1C1917, dark: 0xF6F2EB)
    static let inkSecondary = Color(light: 0x6D635B, dark: 0xA89E94)

    // MARK: Metrics & Spacing
    static let borderWidth: CGFloat = 2
    static let hairline: CGFloat = 1.5
    static let controlCorner: CGFloat = 16
    static let cardCorner: CGFloat = 22
    static let lipDepth: CGFloat = 4

    enum Spacing {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Motion {
        static let snappy: Animation = .spring(response: 0.28, dampingFraction: 0.72)
        static let bouncy: Animation = .spring(response: 0.38, dampingFraction: 0.62)
        static let editorial: Animation = .spring(response: 0.46, dampingFraction: 0.84)
        static func stagger(_ index: Int, base: Double = 0.04) -> Animation {
            .spring(response: 0.42, dampingFraction: 0.78).delay(Double(index) * base)
        }
    }

    /// Deliberate warm editorial accent gradient (Terracotta -> Coral). Zero purple.
    static let editorialWarmGradient = LinearGradient(
        colors: [Color(hex: 0xD96B43), Color(hex: 0xE85D75)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }

    /// Returns a darker shade used for the solid 3D "lip" under tactile controls.
    func darker(by amount: CGFloat = 0.2) -> Color {
        let ui = UIColor(self)
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getHue(&h, saturation: &s, brightness: &b, alpha: &a) else { return self }
        return Color(uiColor: UIColor(hue: h, saturation: min(1, s * 1.06), brightness: max(0, b - amount), alpha: a))
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

extension Font {
    /// Bold SF Pro Rounded, the Mirrie voice.
    static func mirrie(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

struct MirrieCardModifier: ViewModifier {
    var padding: CGFloat = 16
    var corner: CGFloat = MirrieTheme.cardCorner
    var lip: Bool = true

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(MirrieTheme.surface)
            }
            .overlay {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth)
            }
            .background {
                if lip {
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(MirrieTheme.border)
                        .offset(y: 3)
                }
            }
    }
}

struct StaggeredEntranceModifier: ViewModifier {
    let index: Int
    let appeared: Bool

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 14)
            .animation(MirrieTheme.Motion.stagger(index), value: appeared)
    }
}

extension View {
    func mirrieCard(padding: CGFloat = 16, corner: CGFloat = MirrieTheme.cardCorner, lip: Bool = true) -> some View {
        modifier(MirrieCardModifier(padding: padding, corner: corner, lip: lip))
    }

    /// Staggered Duolingo-style spring entrance for screen items.
    func staggeredEntrance(index: Int, appeared: Bool) -> some View {
        modifier(StaggeredEntranceModifier(index: index, appeared: appeared))
    }

    /// Bold, tabular rounded numerals that never jitter while animating.
    func tabularRounded(_ size: CGFloat, weight: Font.Weight = .heavy) -> some View {
        font(.mirrie(size, weight: weight)).monospacedDigit()
    }
}

struct MirriePill: View {
    let systemImage: String
    let text: String
    let tint: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .heavy))
            Text(text)
                .tabularRounded(15)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(Capsule().fill(tint.opacity(0.12)))
        .overlay(Capsule().strokeBorder(tint.opacity(0.32), lineWidth: MirrieTheme.hairline))
    }
}

struct MirrieWordmark: View {
    var size: CGFloat = 26
    var body: some View {
        Text("mirrie")
            .font(.mirrie(size, weight: .black))
            .tracking(-0.6)
            .foregroundStyle(MirrieTheme.editorialWarmGradient)
            .accessibilityLabel("Mirrie")
    }
}

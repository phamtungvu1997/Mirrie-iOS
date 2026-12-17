import SwiftUI
import UIKit

/// Mirrie Design System: "Apple Design Award — Liquid Glass & Tactile Precision".
/// Light Mode: Pure Warm Porcelain (#F5F5F7), Pure White (#FFFFFF) cards, 0.5pt inner specular border, whisper-soft shadow.
/// Night / PM Routine Auto-Dark: Deep OLED Obsidian (#000000 / #0C0D10), Charcoal Glass (#1C1C1E / #2C2C2E), 0.5pt top-lit rim.
enum MirrieTheme {
    // MARK: - Apple Fitness Luminous Accent Palette
    /// Primary Brand & Barrier Ring — Rose Quartz (#FF375F -> #FF6482)
    static let roseQuartz = Color(hex: 0xFF375F)
    static let roseQuartzLight = Color(hex: 0xFF6482)
    static let barrier = roseQuartz

    /// Hydration Ring — Aqua Dew (#0A84FF -> #5AC8FA)
    static let aquaDew = Color(hex: 0x0A84FF)
    static let aquaDewLight = Color(hex: 0x5AC8FA)
    static let hydration = aquaDew

    /// Actives Balance Ring & Hero Action — Botanical Mint (#30D158 -> #63E6BE)
    static let botanicalMint = Color(hex: 0x30D158)
    static let botanicalMintLight = Color(hex: 0x63E6BE)
    static let actives = botanicalMint

    /// Streak Flame & Freeze Shield
    static let flame = Color(hex: 0xFF9F0A)
    static let flameLip = Color(hex: 0xD97B00)
    static let frost = Color(hex: 0x64D2FF)
    static let frostLip = Color(hex: 0x0A84FF)
    static let gold = Color(hex: 0xFFD60A)
    static let goldLip = Color(hex: 0xCC9E00)
    static let danger = Color(hex: 0xFF375F)

    // Semantic action aliases (preserving existing references across all 18 screens)
    static let electricMatcha = botanicalMint
    static let electricMatchaLip = Color(hex: 0x24A846)
    static let sorbetRose = roseQuartz
    static let sorbetRoseLip = Color(hex: 0xD62448)
    static let terracotta = roseQuartz

    // Soft adaptive tints
    static let blush = Color(light: 0xFFF0F3, dark: 0x2E161D)
    static let mintTint = Color(light: 0xEDFBF2, dark: 0x132B1B)
    static let frostTint = Color(light: 0xEDF7FF, dark: 0x122636)
    static let flameTint = Color(light: 0xFFF6E8, dark: 0x2E200C)

    // MARK: - Apple HIG Surface Hierarchy
    static let porcelain = Color(hex: 0xF5F5F7)
    static let coolPearl = Color(hex: 0xE5E5EA)
    static let velvetObsidian = Color(hex: 0x000000)
    static let deepObsidian = Color(hex: 0x0C0D10)
    static let elevatedSlate = Color(hex: 0x1C1C1E)
    static let elevatedSlateSecondary = Color(hex: 0x2C2C2E)
    static let darkBorder = Color.white.opacity(0.14)

    static let ivory = porcelain
    static let alabaster = porcelain
    static let obsidian = velvetObsidian
    static let background = Color(light: 0xF5F5F7, dark: 0x000000)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1C1C1E)
    static let surfaceRaised = Color(light: 0xF2F2F7, dark: 0x2C2C2E)
    static let border = Color(light: 0xE5E5EA, dark: 0x2C2C2E)
    static let borderStrong = Color(light: 0xD1D1D6, dark: 0x3A3A3C)
    static let ink = Color(light: 0x111113, dark: 0xFFFFFF)
    static let inkSecondary = Color(light: 0x6E6E73, dark: 0x98989D)

    // MARK: - Apple HIG Concentric Continuous Squircle Metrics
    static let outerPadding: CGFloat = 20
    static let verticalRhythm: CGFloat = 16
    static let borderWidth: CGFloat = 0.5
    static let hairline: CGFloat = 0.5
    static let controlCorner: CGFloat = 14
    static let cardCorner: CGFloat = 20
    static let heroCardCorner: CGFloat = 28
    static let lipDepth: CGFloat = 0

    // MARK: - Luminous Gradients
    static let roseGradient = LinearGradient(
        colors: [roseQuartz, roseQuartzLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let hydrationGradient = LinearGradient(
        colors: [aquaDew, aquaDewLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let activesGradient = LinearGradient(
        colors: [botanicalMint, botanicalMintLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let editorialWarmGradient = roseGradient

    static let guiltAmberGradient = LinearGradient(
        colors: [Color(hex: 0xFF9F0A), Color(hex: 0xFF375F)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func specularRim(isDark: Bool) -> LinearGradient {
        if isDark {
            return LinearGradient(
                colors: [Color.white.opacity(0.18), Color.white.opacity(0.03)],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            return LinearGradient(
                colors: [Color.black.opacity(0.06), Color.black.opacity(0.03)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 28
    }

    enum Motion {
        static let snappy: Animation = .spring(response: 0.28, dampingFraction: 0.72)
        static let bouncy: Animation = .spring(response: 0.34, dampingFraction: 0.70)
        static let editorial: Animation = .spring(response: 0.42, dampingFraction: 0.84)
        static func stagger(_ index: Int, base: Double = 0.04) -> Animation {
            .spring(response: 0.38, dampingFraction: 0.78).delay(Double(index) * base)
        }
    }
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
}

private extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

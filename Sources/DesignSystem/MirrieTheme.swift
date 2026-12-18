import SwiftUI
import UIKit

/// Mirrie Design System — Serene Cloud-White, Soft Mist & Feminine Editorial Craft.
/// High-craft Apple-native aesthetic with zero eye strain, generous breathing room,
/// and effortless legibility across every screen.
enum MirrieTheme {
    // MARK: - Core Serene Cloud-White Surfaces
    /// App Canvas — Soft Cloud-White (#F7F7FA)
    static let cloudCanvas = Color(hex: 0xF7F7FA)
    /// Card Surface — Pure White (#FFFFFF)
    static let cardSurface = Color(hex: 0xFFFFFF)
    /// Soft Inset / Note Surface — Warm Mist (#F3F3F6)
    static let mistInset = Color(hex: 0xF3F3F6)

    // MARK: - Ambient Top Header Aura (AM / PM)
    static let sunriseCream = Color(hex: 0xFBF1DC)
    static let mistLavender = Color(hex: 0xE7E5FA)
    static let eveningMist = Color(hex: 0xE4E6FA)
    static let eveningBlush = Color(hex: 0xF6E8F0)

    // MARK: - Typography Ink Hierarchy
    /// Primary Ink — Crisp Soft Charcoal (#17171B)
    static let ink = Color(hex: 0x17171B)
    /// Secondary Ink — Calm Cool Taupe (#7D7D8A)
    static let inkSecondary = Color(hex: 0x7D7D8A)
    /// Muted Periwinkle-Grey for editorial second-word greetings (#9096B5)
    static let inkMutedPeriwinkle = Color(hex: 0x9096B5)

    // MARK: - Signature Accents
    /// Signature Primary Accent — Soft Luminous Periwinkle-Iris (#5965E8)
    static let iris = Color(hex: 0x5965E8)
    static let irisLight = Color(hex: 0x7A84F2)
    static let irisTint = Color(hex: 0xECEEFF)

    /// Feminine Blush Accent — Soft Rose-Blush (#F08EB0)
    static let roseBlush = Color(hex: 0xF08EB0)
    static let roseBlushLight = Color(hex: 0xF7B2CB)
    static let roseBlushTint = Color(hex: 0xFFF0F5)

    /// Fit / Safe Badge — Soft Sage-Emerald (#4BB577)
    static let sageFit = Color(hex: 0x4BB577)
    static let sageTint = Color(hex: 0xEDF8F1)

    /// Clash / Caution Badge — Soft Warm Coral (#E87A6A) on #FFF1EE
    static let coralCaution = Color(hex: 0xE87A6A)
    static let coralTint = Color(hex: 0xFFF1EE)

    /// Warm Sunlight Accent (Streaks & Achievements)
    static let warmSunlight = Color(hex: 0xE5A44D)
    static let warmSunlightTint = Color(hex: 0xFDF6E8)

    // MARK: - Semantic Surface Aliases
    static let background = cloudCanvas
    static let surface = cardSurface
    static let surfaceRaised = mistInset
    static let border = Color.black.opacity(0.05)
    static let borderStrong = Color.black.opacity(0.10)
    static let cardShadow = Color.black.opacity(0.04)

    // MARK: - Compatibility Aliases (Preserving all existing models, widgets & tests)
    static let roseQuartz = roseBlush
    static let roseQuartzLight = roseBlushLight
    static let barrier = roseBlush

    static let aquaDew = iris
    static let aquaDewLight = irisLight
    static let hydration = iris

    static let botanicalMint = sageFit
    static let botanicalMintLight = Color(hex: 0x76CE9A)
    static let actives = sageFit

    static let flame = warmSunlight
    static let flameLip = Color(hex: 0xC8862E)
    static let frost = irisLight
    static let frostLip = iris
    static let gold = warmSunlight
    static let goldLip = Color(hex: 0xC8862E)
    static let danger = coralCaution

    static let electricMatcha = iris
    static let electricMatchaLip = Color(hex: 0x4551D1)
    static let sorbetRose = roseBlush
    static let sorbetRoseLip = Color(hex: 0xD97296)
    static let terracotta = coralCaution

    static let blush = roseBlushTint
    static let mintTint = sageTint
    static let frostTint = irisTint
    static let flameTint = warmSunlightTint

    static let porcelain = cloudCanvas
    static let coolPearl = Color(hex: 0xE6E6EE)
    static let velvetObsidian = ink
    static let deepObsidian = Color(hex: 0x1F1F26)
    static let elevatedSlate = Color(hex: 0x262630)
    static let elevatedSlateSecondary = Color(hex: 0x32323F)
    static let darkBorder = Color.white.opacity(0.12)
    static let ivory = cloudCanvas
    static let alabaster = cloudCanvas
    static let obsidian = ink

    // MARK: - Layout & Concentric Corner Metrics
    static let outerPadding: CGFloat = 20
    static let verticalRhythm: CGFloat = 16
    static let borderWidth: CGFloat = 0.75
    static let hairline: CGFloat = 0.5
    static let controlCorner: CGFloat = 16
    static let cardCorner: CGFloat = 22
    static let heroCardCorner: CGFloat = 26
    static let lipDepth: CGFloat = 0

    // MARK: - Soft Editorial Gradients
    static let irisGradient = LinearGradient(
        colors: [iris, irisLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let roseGradient = LinearGradient(
        colors: [roseBlush, roseBlushLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let hydrationGradient = LinearGradient(
        colors: [iris, irisLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let activesGradient = LinearGradient(
        colors: [sageFit, Color(hex: 0x76CE9A)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let editorialWarmGradient = roseGradient

    static let guiltAmberGradient = LinearGradient(
        colors: [warmSunlight, coralCaution],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Gentle, airy top-edge wash fading seamlessly into #F7F7FA.
    static func ambientHeaderAura(isEvening: Bool) -> LinearGradient {
        if isEvening {
            return LinearGradient(
                stops: [
                    .init(color: eveningBlush.opacity(0.85), location: 0.0),
                    .init(color: eveningMist.opacity(0.70), location: 0.42),
                    .init(color: cloudCanvas.opacity(0.0), location: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                stops: [
                    .init(color: sunriseCream.opacity(0.92), location: 0.0),
                    .init(color: mistLavender.opacity(0.65), location: 0.45),
                    .init(color: cloudCanvas.opacity(0.0), location: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    static func specularRim(isDark: Bool) -> LinearGradient {
        if isDark {
            return LinearGradient(
                colors: [Color.white.opacity(0.16), Color.white.opacity(0.03)],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            return LinearGradient(
                colors: [Color.black.opacity(0.045), Color.black.opacity(0.025)],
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
        static let snappy: Animation = .spring(response: 0.30, dampingFraction: 0.78)
        static let bouncy: Animation = .spring(response: 0.36, dampingFraction: 0.74)
        static let editorial: Animation = .spring(response: 0.46, dampingFraction: 0.86)
        static func stagger(_ index: Int, base: Double = 0.04) -> Animation {
            .spring(response: 0.40, dampingFraction: 0.82).delay(Double(index) * base)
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
        self.init(hex: light)
    }
}

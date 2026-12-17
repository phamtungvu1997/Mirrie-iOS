import SwiftUI
import UIKit

/// Mirrie design tokens. Pure Alabaster / Obsidian adaptive surfaces, crisp 1.5–2pt borders,
/// bold tabular SF Pro Rounded numerals and the three Beauty Ring accents.
enum MirrieTheme {
    // MARK: Brand accents
    static let hydration = Color(hex: 0x1CB0F6)
    static let actives = Color(hex: 0x34C759)
    static let barrier = Color(hex: 0xFF6B8B)
    static let flame = Color(hex: 0xFF9600)
    static let frost = Color(hex: 0x32ADE6)
    static let gold = Color(hex: 0xFFC800)
    static let grape = Color(hex: 0xA560F0)
    static let danger = Color(hex: 0xFF4B4B)

    // MARK: Adaptive surfaces
    static let alabaster = Color(hex: 0xFAFAFC)
    static let obsidian = Color(hex: 0x0E0F12)
    static let background = Color(light: 0xFAFAFC, dark: 0x0E0F12)
    static let surface = Color(light: 0xFFFFFF, dark: 0x17181D)
    static let surfaceRaised = Color(light: 0xF2F2F7, dark: 0x202128)
    static let border = Color(light: 0xE5E5EA, dark: 0x2C2D35)
    static let borderStrong = Color(light: 0xD1D1D8, dark: 0x3A3B45)
    static let ink = Color(light: 0x14151A, dark: 0xF5F5F7)
    static let inkSecondary = Color(light: 0x6E6E78, dark: 0x9A9AA5)

    // MARK: Metrics
    static let borderWidth: CGFloat = 2
    static let hairline: CGFloat = 1.5
    static let controlCorner: CGFloat = 16
    static let cardCorner: CGFloat = 22
    static let lipDepth: CGFloat = 4

    static let glowGradient = LinearGradient(
        colors: [Color(hex: 0x1CB0F6), Color(hex: 0xA560F0), Color(hex: 0xFF6B8B)],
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
        return Color(uiColor: UIColor(hue: h, saturation: min(1, s * 1.05), brightness: max(0, b - amount), alpha: a))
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

extension View {
    func mirrieCard(padding: CGFloat = 16, corner: CGFloat = MirrieTheme.cardCorner, lip: Bool = true) -> some View {
        modifier(MirrieCardModifier(padding: padding, corner: corner, lip: lip))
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
        .overlay(Capsule().strokeBorder(tint.opacity(0.35), lineWidth: MirrieTheme.hairline))
    }
}

struct MirrieWordmark: View {
    var size: CGFloat = 26
    var body: some View {
        Text("mirrie")
            .font(.mirrie(size, weight: .black))
            .foregroundStyle(MirrieTheme.glowGradient)
            .accessibilityLabel("Mirrie")
    }
}

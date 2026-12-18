import SwiftUI

public enum PeachGlazePalette: Sendable {
    /// Primärfarbe — Pfirsich-Rosé-Glasur (#E89382)
    public static let peachRoseGlaze = Color(hex: "#E89382")
    /// Akzent — Sanftes Glanzlicht-Rosé (#FAD4C8)
    public static let softSpecularRose = Color(hex: "#FAD4C8")
    /// Hintergrund — Tiefes Pfläumenviolett (#3A1045)
    public static let deepPlumViolet = Color(hex: "#3A1045")
    /// Sekundärfarbe — Dunkle Aubergine (#1C0626)
    public static let darkAubergine = Color(hex: "#1C0626")

    /// Mid-velvet anchor for 120Hz MeshGradient drift (#2A0B34)
    public static let velvetMidPlum = Color(hex: "#2A0B34")
    /// Deep studio shadow core (#0B0110)
    public static let studioShadowCore = Color(hex: "#0B0110")
    /// Iridescent plum-orchid rim accent (#7A3B7E)
    public static let iridescentOrchid = Color(hex: "#7A3B7E")

    /// Harmonized Functional Tokens
    public static let pearlPrimaryInk = Color(hex: "#FFF6F3")
    public static let plumSecondaryInk = Color(hex: "#CBB2CE")
    public static let glazeAmberCaution = Color(hex: "#F4AE78")
    public static let glazeIridescentSafe = Color(hex: "#B8EAD8")
}

public enum PeachGlazeTypography: Sendable {
    public static func editorialHeadline(_ size: CGFloat = 30) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }

    public static func editorialTitle(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }

    public static func controlLabel(_ size: CGFloat = 15, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    public static func bodyCopy(_ size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }

    public static func monoMetric(_ size: CGFloat = 13, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

public extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b, a) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF, 255)
        case 8:
            (r, g, b, a) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (0x3A, 0x10, 0x45, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: Double(a) / 255.0
        )
    }
}

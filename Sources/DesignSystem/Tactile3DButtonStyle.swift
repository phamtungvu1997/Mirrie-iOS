import SwiftUI

/// Apple HIG Weighted Physical Press Button Style (AppleTactileButtonStyle / Tactile3DButtonStyle).
/// Scale 0.965 on touch-down, subtle -0.03 brightness compression, 0.5pt top-lit specular rim,
/// whisper-soft ambient shadow, crisp haptics, and .spring(response: 0.28, dampingFraction: 0.72).
typealias AppleTactileButtonStyle = Tactile3DButtonStyle

struct Tactile3DButtonStyle: ButtonStyle {
    enum Variant {
        case primary
        case matcha
        case sorbetRose
        case secondary
        case frost
        case flame
        case gold
        case darkSurface
        case custom(fill: Color, lip: Color, foreground: Color)

        var fillStyle: AnyShapeStyle {
            switch self {
            case .primary, .matcha:
                return AnyShapeStyle(LinearGradient(colors: [MirrieTheme.botanicalMint, Color(hex: 0x26B94B)], startPoint: .top, endPoint: .bottom))
            case .sorbetRose:
                return AnyShapeStyle(MirrieTheme.roseGradient)
            case .secondary:
                return AnyShapeStyle(MirrieTheme.surface)
            case .frost:
                return AnyShapeStyle(MirrieTheme.hydrationGradient)
            case .flame:
                return AnyShapeStyle(LinearGradient(colors: [MirrieTheme.flame, Color(hex: 0xFF7A00)], startPoint: .top, endPoint: .bottom))
            case .gold:
                return AnyShapeStyle(LinearGradient(colors: [Color(hex: 0xFFD60A), Color(hex: 0xFFB800)], startPoint: .top, endPoint: .bottom))
            case .darkSurface:
                return AnyShapeStyle(MirrieTheme.elevatedSlate)
            case .custom(let fill, _, _):
                return AnyShapeStyle(fill)
            }
        }

        var shadowColor: Color {
            switch self {
            case .primary, .matcha: return MirrieTheme.botanicalMint.opacity(0.28)
            case .sorbetRose: return MirrieTheme.roseQuartz.opacity(0.28)
            case .frost: return MirrieTheme.aquaDew.opacity(0.25)
            case .flame: return MirrieTheme.flame.opacity(0.25)
            case .gold: return MirrieTheme.gold.opacity(0.25)
            default: return Color.black.opacity(0.05)
            }
        }

        var foreground: Color {
            switch self {
            case .secondary: return MirrieTheme.ink
            case .darkSurface: return .white
            case .gold: return Color(hex: 0x1A1200)
            case .custom(_, _, let fg): return fg
            default: return .white
            }
        }

        var isLightNeutral: Bool {
            if case .secondary = self { return true }
            return false
        }
    }

    var variant: Variant = .matcha
    var cornerRadius: CGFloat = 18
    var minHeight: CGFloat = 54
    var lipDepth: CGFloat = 0

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(.system(.headline, design: .default).weight(.semibold))
            .foregroundStyle(variant.foreground)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .padding(.horizontal, 16)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(variant.fillStyle)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: variant.isLightNeutral
                                        ? [Color.black.opacity(0.07), Color.black.opacity(0.04)]
                                        : [Color.white.opacity(0.38), Color.white.opacity(0.06)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.75
                            )
                    }
                    .shadow(
                        color: variant.shadowColor,
                        radius: pressed ? 4 : 14,
                        y: pressed ? 2 : 6
                    )
            }
            .scaleEffect(pressed ? 0.965 : 1.0)
            .brightness(pressed ? -0.03 : 0)
            .animation(MirrieTheme.Motion.snappy, value: pressed)
            .onChange(of: pressed) { _, isDown in
                if isDown { SoundAndHapticsEngine.shared.tap(.pop) }
            }
    }
}

/// Sleek Apple HIG Tactile Pill Button (used in top HUD pills, streak shields, +15s timer pills).
struct Tactile3DPillButtonStyle: ButtonStyle {
    var fill: Color = MirrieTheme.surface
    var lip: Color = .clear
    var border: Color = Color.black.opacity(0.07)
    var foreground: Color = MirrieTheme.ink
    var lipDepth: CGFloat = 0

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.bold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background {
                Capsule(style: .continuous)
                    .fill(fill)
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(border.opacity(0.45), lineWidth: 0.75)
                    }
                    .shadow(color: Color.black.opacity(0.04), radius: pressed ? 2 : 8, y: pressed ? 1 : 3)
            }
            .scaleEffect(pressed ? 0.955 : 1.0)
            .brightness(pressed ? -0.03 : 0)
            .animation(MirrieTheme.Motion.snappy, value: pressed)
            .onChange(of: pressed) { _, isDown in
                if isDown { SoundAndHapticsEngine.shared.tap(.pop) }
            }
    }
}

/// Circular 40pt Apple HIG tactile button (Back, Close X, Shutter).
struct Tactile3DCircleButton: View {
    let systemImage: String
    var size: CGFloat = 40
    var fill: Color = MirrieTheme.surface
    var lip: Color = .clear
    var border: Color = Color.black.opacity(0.07)
    var foreground: Color = MirrieTheme.ink
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: size, height: size)
        }
        .buttonStyle(Tactile3DCircleStyle(fill: fill, lip: lip, border: border))
    }
}

struct Tactile3DCircleStyle: ButtonStyle {
    var fill: Color = MirrieTheme.surface
    var lip: Color = .clear
    var border: Color = Color.black.opacity(0.07)
    var lipDepth: CGFloat = 0

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .background {
                Circle()
                    .fill(fill)
                    .overlay(Circle().strokeBorder(border.opacity(0.55), lineWidth: 0.75))
                    .shadow(color: Color.black.opacity(0.10), radius: pressed ? 3 : 12, y: pressed ? 2 : 5)
            }
            .scaleEffect(pressed ? 0.94 : 1.0)
            .brightness(pressed ? -0.03 : 0)
            .animation(MirrieTheme.Motion.snappy, value: pressed)
            .onChange(of: pressed) { _, isDown in
                if isDown { SoundAndHapticsEngine.shared.tap(.pop) }
            }
    }
}

/// Apple HIG Continuous Squircle Surface Card: Pure White (Light) / Charcoal Glass (Dark),
/// 0.5pt hairline specular border, and whisper-soft ambient shadow.
struct Tactile3DCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    var cornerRadius: CGFloat = MirrieTheme.cardCorner
    var padding: CGFloat = 20
    var fill: Color = MirrieTheme.surface
    var borderColor: Color? = nil
    var showLip: Bool = false
    var lipColor: Color = .clear
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
                    .overlay {
                        if let borderColor {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .strokeBorder(borderColor.opacity(0.45), lineWidth: 0.75)
                        } else {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .strokeBorder(MirrieTheme.specularRim(isDark: colorScheme == .dark), lineWidth: 0.75)
                        }
                    }
                    .shadow(
                        color: colorScheme == .dark ? Color.clear : Color.black.opacity(0.045),
                        radius: 16,
                        y: 6
                    )
            }
    }
}

/// Frosted iOS 26 Liquid Glass Chrome with 0.5pt top-lit specular inner rim.
struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 34
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.65), Color.white.opacity(0.10)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.75
                    )
            }
            .shadow(color: Color.black.opacity(0.07), radius: 18, y: 8)
    }
}

extension View {
    func liquidGlassChrome(cornerRadius: CGFloat = 34) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius))
    }
}

/// Refined luminous pill progress bar with subtle specular shimmer.
struct ShimmerProgressBar: View {
    let progress: Double
    var tint: Color = MirrieTheme.botanicalMint
    var trackColor: Color = MirrieTheme.border
    var height: CGFloat = 8
    @State private var shimmerPhase: CGFloat = -0.6

    var body: some View {
        GeometryReader { geo in
            let clamped = max(0.05, min(1.0, progress))
            let width = geo.size.width * clamped
            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(trackColor.opacity(0.55))
                Capsule(style: .continuous)
                    .fill(LinearGradient(colors: [tint, tint.opacity(0.82)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: width)
                    .overlay {
                        Capsule(style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.clear, Color.white.opacity(0.40), .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: 40)
                            .offset(x: shimmerPhase * max(width, 60))
                    }
                    .clipShape(Capsule(style: .continuous))
                    .animation(MirrieTheme.Motion.snappy, value: progress)
            }
        }
        .frame(height: height)
        .onAppear {
            withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) {
                shimmerPhase = 1.4
            }
        }
    }
}

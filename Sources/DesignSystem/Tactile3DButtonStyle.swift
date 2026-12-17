import SwiftUI

/// Duolingo-style tactile 3D control: a rounded-16 face sitting on a solid, darker 4pt lip.
/// On touch-down the face physically drops 4pt (the lip collapses to 0), fires a rigid impact
/// plus a synthesized marimba / bubble pop, and rebounds with a snappy spring.
struct Tactile3DButtonStyle: ButtonStyle {
    var fill: Color = MirrieTheme.hydration
    var lip: Color? = nil
    var foreground: Color = .white
    var bordered: Bool = false
    var cornerRadius: CGFloat = MirrieTheme.controlCorner
    var depth: CGFloat = MirrieTheme.lipDepth
    var sound: MirrieSound = .pop
    var fullWidth: Bool = true
    var verticalPadding: CGFloat = 15

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        TactileButtonBody(configuration: configuration, style: self)
    }
}

private struct TactileButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let style: Tactile3DButtonStyle
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let pressed = configuration.isPressed
        let face = isEnabled ? style.fill : MirrieTheme.surfaceRaised
        let lipColor = isEnabled ? (style.lip ?? style.fill.darker(by: 0.18)) : MirrieTheme.border
        let shape = RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)

        configuration.label
            .font(.mirrie(17, weight: .heavy))
            .foregroundStyle(isEnabled ? style.foreground : MirrieTheme.inkSecondary)
            .multilineTextAlignment(.center)
            .padding(.vertical, style.verticalPadding)
            .padding(.horizontal, 18)
            .frame(maxWidth: style.fullWidth ? .infinity : nil)
            .background(shape.fill(face))
            .overlay {
                if style.bordered {
                    shape.strokeBorder(MirrieTheme.borderStrong, lineWidth: MirrieTheme.borderWidth)
                }
            }
            .contentShape(shape)
            .offset(y: pressed ? style.depth : 0)
            .background {
                shape
                    .fill(lipColor)
                    .offset(y: style.depth)
            }
            .padding(.bottom, style.depth)
            .animation(.spring(response: 0.25, dampingFraction: 0.64), value: pressed)
            .onChange(of: pressed) { _, isDown in
                if isDown && isEnabled {
                    SoundAndHapticsEngine.shared.tap(style.sound)
                }
            }
    }
}

extension ButtonStyle where Self == Tactile3DButtonStyle {
    static var tactile: Tactile3DButtonStyle { Tactile3DButtonStyle() }

    static func tactile(
        _ fill: Color,
        foreground: Color = .white,
        sound: MirrieSound = .pop,
        fullWidth: Bool = true
    ) -> Tactile3DButtonStyle {
        Tactile3DButtonStyle(fill: fill, foreground: foreground, sound: sound, fullWidth: fullWidth)
    }

    /// White/obsidian bordered secondary control with a neutral lip.
    static var tactileSecondary: Tactile3DButtonStyle {
        Tactile3DButtonStyle(
            fill: MirrieTheme.surface,
            lip: MirrieTheme.borderStrong,
            foreground: MirrieTheme.ink,
            bordered: true,
            sound: .select
        )
    }

    static func tactileOption(selected: Bool, tint: Color = MirrieTheme.hydration) -> Tactile3DButtonStyle {
        Tactile3DButtonStyle(
            fill: selected ? tint.opacity(0.14) : MirrieTheme.surface,
            lip: selected ? tint : MirrieTheme.borderStrong,
            foreground: selected ? tint : MirrieTheme.ink,
            bordered: !selected,
            sound: .select,
            verticalPadding: 16
        )
    }
}

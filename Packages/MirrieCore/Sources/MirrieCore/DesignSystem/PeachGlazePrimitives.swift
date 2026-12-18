import SwiftUI

/// Primitive 1: VelvetStudioScreen<Content>
/// Full-bleed #3A1045 -> #1C0626 Metal velvet backdrop + subtle 120Hz MeshGradient ambient drift.
public struct VelvetStudioScreen<Content: View>: View {
    public let warmth: Float
    public let animateDrift: Bool
    private let content: () -> Content

    public init(
        warmth: Float = 0.11,
        animateDrift: Bool = true,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.warmth = warmth
        self.animateDrift = animateDrift
        self.content = content
    }

    public var body: some View {
        ZStack {
            VelvetBackdropShaderLayer(warmth: warmth)

            if animateDrift {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let dx = Float(sin(t * 0.35) * 0.04)
                    let dy = Float(cos(t * 0.28) * 0.04)
                    meshOverlay(dx: dx, dy: dy)
                }
            } else {
                meshOverlay(dx: 0, dy: 0)
            }

            content()
        }
        .preferredColorScheme(.dark)
    }

    private func meshOverlay(dx: Float, dy: Float) -> some View {
        MeshGradient(
            width: 3,
            height: 3,
            points: [
                .init(0.0, 0.0), .init(0.5, 0.0), .init(1.0, 0.0),
                .init(0.0, 0.5), .init(0.45 + dx, 0.42 + dy), .init(1.0, 0.5),
                .init(0.0, 1.0), .init(0.5, 1.0), .init(1.0, 1.0)
            ],
            colors: [
                PeachGlazePalette.deepPlumViolet.opacity(0.65),
                PeachGlazePalette.velvetMidPlum.opacity(0.45),
                PeachGlazePalette.darkAubergine.opacity(0.70),
                PeachGlazePalette.peachRoseGlaze.opacity(Double(warmth) * 1.15),
                PeachGlazePalette.velvetMidPlum.opacity(0.50),
                PeachGlazePalette.darkAubergine.opacity(0.85),
                PeachGlazePalette.darkAubergine.opacity(0.92),
                PeachGlazePalette.darkAubergine.opacity(0.95),
                PeachGlazePalette.studioShadowCore.opacity(0.85)
            ]
        )
        .opacity(0.48)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// Primitive 2: FrostedIridescentCard
/// .ultraThinMaterial + #1C0626@0.58 + internal top-left #E89382@0.18 glow + 1.25pt frostedIridescentRim + directional shadow.
public struct FrostedIridescentCard<Content: View>: View {
    public let cornerRadius: CGFloat
    public let padding: CGFloat
    private let content: () -> Content

    public init(
        cornerRadius: CGFloat = 26,
        padding: CGFloat = 18,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.content = content
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content()
            .padding(padding)
            .background {
                ZStack {
                    // Deterministic frosted velvet base. The bare .ultraThinMaterial layer
                    // rendered as bright pastel glass in the Xcode 26 CI screenshots and washed
                    // the cards into pale pastel panels).
                    shape.fill(
                        LinearGradient(
                            colors: [
                                PeachGlazePalette.deepPlumViolet.opacity(0.94),
                                PeachGlazePalette.darkAubergine.opacity(0.96)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    shape.fill(.ultraThinMaterial.opacity(0.12))
                    shape.fill(PeachGlazePalette.darkAubergine.opacity(0.58))
                    Circle()
                        .fill(PeachGlazePalette.peachRoseGlaze.opacity(0.18))
                        .frame(width: 180, height: 180)
                        .blur(radius: 22)
                        .offset(x: -18, y: -18)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .clipShape(shape)
                }
            }
            .overlay {
                FrostedIridescentRimStroke(cornerRadius: cornerRadius, lineWidth: 1.25)
            }
            .clipShape(shape)
            .shadow(color: PeachGlazePalette.studioShadowCore.opacity(0.62), radius: 24, x: 7, y: 14)
    }
}

/// Primitive 3a: SculptedPeachGlazeButton
/// Glossy 3D semi-transparent #E89382 glaze pill with curved #FAD4C8 top-left specular arc and soft haptics.
public struct SculptedPeachGlazeButton: View {
    public let title: String
    public let systemImage: String?
    public let action: () -> Void

    @State private var isPressed = false
    @State private var hapticCount = 0

    public init(
        _ title: String,
        systemImage: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    public var body: some View {
        Button {
            hapticCount += 1
            action()
        } label: {
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(PeachGlazeTypography.controlLabel(16, weight: .semibold))
            }
            .foregroundStyle(PeachGlazePalette.darkAubergine)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background {
                ZStack {
                    SubsurfaceGlazeSurface(cornerRadius: 24, isPressed: isPressed)
                    // Curved top-left #FAD4C8 specular highlight arc
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                stops: [
                                    .init(color: PeachGlazePalette.softSpecularRose.opacity(0.95), location: 0.0),
                                    .init(color: PeachGlazePalette.softSpecularRose.opacity(0.20), location: 0.38),
                                    .init(color: PeachGlazePalette.darkAubergine.opacity(0.35), location: 1.0)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                    // Sculptural bottom-edge depth lip
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [.clear, PeachGlazePalette.darkAubergine.opacity(0.24)],
                                startPoint: .center,
                                endPoint: .bottom
                            )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: PeachGlazePalette.peachRoseGlaze.opacity(0.36), radius: 18, x: 0, y: 10)
            .shadow(color: PeachGlazePalette.studioShadowCore.opacity(0.55), radius: 16, x: 4, y: 10)
            .scaleEffect(isPressed ? 0.968 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: isPressed)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .sensoryFeedback(.impact(flexibility: .soft), trigger: hapticCount)
    }
}

/// Primitive 3b: SculptedGlazePill
/// Reusable 3D glazed capsule for badges, active tab indicators, and filter pills.
public struct SculptedGlazePill<Content: View>: View {
    public let isSelected: Bool
    private let content: () -> Content

    public init(isSelected: Bool = true, @ViewBuilder content: @escaping () -> Content) {
        self.isSelected = isSelected
        self.content = content
    }

    public var body: some View {
        content()
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background {
                if isSelected {
                    SubsurfaceGlazeSurface(cornerRadius: 18, isPressed: false)
                        .overlay(
                            Capsule()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [
                                            PeachGlazePalette.softSpecularRose.opacity(0.88),
                                            PeachGlazePalette.peachRoseGlaze.opacity(0.30)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.0
                                )
                        )
                } else {
                    Capsule()
                        .fill(PeachGlazePalette.darkAubergine.opacity(0.55))
                        .overlay(
                            Capsule()
                                .strokeBorder(PeachGlazePalette.softSpecularRose.opacity(0.22), lineWidth: 1.0)
                        )
                }
            }
            .clipShape(Capsule())
    }
}

/// Primitive 4: Sculpted3DIconOrb
/// Procedural 3D glazed droplet, serum bottle, hair-wash wave, and nail-cure dome (with Assets.xcassets override).
public enum SculptedOrbGlyph: String, Sendable, CaseIterable {
    case droplet = "hero-droplet-3d"
    case bottle = "vanity-bottle-3d"
    case hairWave = "hair-wave-3d"
    case nailDome = "nail-dome-3d"
    case shieldOrb = "shield-orb-3d"
    case monogramM = "monogram-m-3d"

    public var fallbackSymbol: String {
        switch self {
        case .droplet: return "drop.fill"
        case .bottle: return "flask.fill"
        case .hairWave: return "wind"
        case .nailDome: return "sparkles"
        case .shieldOrb: return "shield.lefthalf.filled"
        case .monogramM: return "m.circle.fill"
        }
    }
}

public struct Sculpted3DIconOrb: View {
    public let glyph: SculptedOrbGlyph
    public let size: CGFloat
    public let accent: Color

    public init(
        glyph: SculptedOrbGlyph,
        size: CGFloat = 52,
        accent: Color = PeachGlazePalette.peachRoseGlaze
    ) {
        self.glyph = glyph
        self.size = size
        self.accent = accent
    }

    public var body: some View {
        ZStack {
            // Outer subsurface aura
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            accent.opacity(0.42),
                            PeachGlazePalette.deepPlumViolet.opacity(0.25),
                            .clear
                        ],
                        center: .center,
                        startRadius: size * 0.1,
                        endRadius: size * 0.65
                    )
                )
                .frame(width: size * 1.18, height: size * 1.18)

            // 3D glazed orb body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            PeachGlazePalette.softSpecularRose,
                            accent,
                            PeachGlazePalette.deepPlumViolet.opacity(0.92),
                            PeachGlazePalette.darkAubergine
                        ],
                        center: UnitPoint(x: 0.28, y: 0.22),
                        startRadius: size * 0.04,
                        endRadius: size * 0.62
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    // Top-left studio specular crescent
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [PeachGlazePalette.pearlPrimaryInk.opacity(0.75), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: size * 0.44, height: size * 0.24)
                        .rotationEffect(.degrees(-28))
                        .offset(x: -size * 0.16, y: -size * 0.24)
                )
                .overlay(
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    PeachGlazePalette.softSpecularRose.opacity(0.85),
                                    accent.opacity(0.30),
                                    PeachGlazePalette.darkAubergine.opacity(0.40)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.25
                        )
                )
                .shadow(color: PeachGlazePalette.studioShadowCore.opacity(0.60), radius: 14, x: 4, y: 8)

            if glyph == .monogramM {
                Text("M")
                    .font(.system(size: size * 0.52, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                PeachGlazePalette.pearlPrimaryInk,
                                PeachGlazePalette.softSpecularRose,
                                PeachGlazePalette.peachRoseGlaze
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: PeachGlazePalette.darkAubergine.opacity(0.65), radius: 6, x: 2, y: 4)
            } else {
                Image(systemName: glyph.fallbackSymbol)
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                    .shadow(color: PeachGlazePalette.darkAubergine.opacity(0.55), radius: 4, x: 1, y: 3)
            }
        }
        .frame(width: size, height: size)
    }
}

import SwiftUI

private struct PeachGlazeMetalEnabledKey: EnvironmentKey {
    static let defaultValue: Bool = true
}

public extension EnvironmentValues {
    var peachGlazeMetalEnabled: Bool {
        get { self[PeachGlazeMetalEnabledKey.self] }
        set { self[PeachGlazeMetalEnabledKey.self] = newValue }
    }
}

public enum PeachGlazeShaderSupport: Sendable {
    /// Disabled: the rim colorEffect floods the card interior on the iOS 26 simulator.
    public static let useMetalRimShader = false

    public static func hasDefaultMetalLibrary(in bundle: Bundle = .main) -> Bool {
        bundle.url(forResource: "default", withExtension: "metallib") != nil
    }
}

public struct VelvetBackdropShaderLayer: View {
    public let warmth: Float
    @Environment(\.peachGlazeMetalEnabled) private var metalEnabled

    public init(warmth: Float = 0.11) {
        self.warmth = warmth
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            if metalEnabled && PeachGlazeShaderSupport.hasDefaultMetalLibrary() {
                Rectangle()
                    .fill(PeachGlazePalette.darkAubergine)
                    .colorEffect(
                        ShaderLibrary.bundle(.main).velvetStudioBackdrop(
                            .float2(Float(max(size.width, 1)), Float(max(size.height, 1))),
                            .float(warmth)
                        )
                    )
            } else {
                fallbackGradient
            }
        }
        .ignoresSafeArea()
    }

    private var fallbackGradient: some View {
        ZStack {
            LinearGradient(
                colors: [
                    PeachGlazePalette.deepPlumViolet,
                    PeachGlazePalette.velvetMidPlum,
                    PeachGlazePalette.darkAubergine
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [
                    PeachGlazePalette.peachRoseGlaze.opacity(Double(warmth) * 1.45),
                    PeachGlazePalette.softSpecularRose.opacity(Double(warmth) * 0.45),
                    .clear
                ],
                center: UnitPoint(x: 0.16, y: 0.12),
                startRadius: 12,
                endRadius: 380
            )
        }
    }
}

public struct SubsurfaceGlazeSurface: View {
    public let cornerRadius: CGFloat
    public let isPressed: Bool
    @Environment(\.peachGlazeMetalEnabled) private var metalEnabled

    public init(cornerRadius: CGFloat = 24, isPressed: Bool = false) {
        self.cornerRadius = cornerRadius
        self.isPressed = isPressed
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            if metalEnabled && PeachGlazeShaderSupport.hasDefaultMetalLibrary() {
                shape
                    .fill(PeachGlazePalette.peachRoseGlaze)
                    .colorEffect(
                        ShaderLibrary.bundle(.main).subsurfacePeachGlaze(
                            .float2(Float(max(size.width, 1)), Float(max(size.height, 1))),
                            .float(isPressed ? 0.85 : 1.0)
                        )
                    )
            } else {
                shape
                    .fill(
                        LinearGradient(
                            colors: [
                                PeachGlazePalette.softSpecularRose.opacity(0.95),
                                PeachGlazePalette.peachRoseGlaze,
                                PeachGlazePalette.peachRoseGlaze.opacity(0.84)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RadialGradient(
                            colors: [
                                PeachGlazePalette.softSpecularRose.opacity(0.55),
                                .clear
                            ],
                            center: UnitPoint(x: 0.22, y: 0.18),
                            startRadius: 4,
                            endRadius: 160
                        )
                        .clipShape(shape)
                    )
            }
        }
    }
}

public struct FrostedIridescentRimStroke: View {
    public let cornerRadius: CGFloat
    public let lineWidth: CGFloat
    @Environment(\.peachGlazeMetalEnabled) private var metalEnabled

    public init(cornerRadius: CGFloat = 26, lineWidth: CGFloat = 1.25) {
        self.cornerRadius = cornerRadius
        self.lineWidth = lineWidth
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            // The frostedIridescentRim colorEffect is intentionally not applied to this stroke:
            // in the Xcode 26 CI screenshots it shaded the stroke's full rectangular layer,
            // flooding every FrostedIridescentCard with an opaque pastel pink gradient.
            // The gradient strokeBorder below draws the same -45 degree
            // #FAD4C8 -> #E89382 -> #7A3B7E -> #1C0626 rim on a transparent interior.
            if PeachGlazeShaderSupport.useMetalRimShader && metalEnabled {
                shape
                    .strokeBorder(.white, lineWidth: lineWidth)
                    .colorEffect(
                        ShaderLibrary.bundle(.main).frostedIridescentRim(
                            .float2(Float(max(size.width, 1)), Float(max(size.height, 1)))
                        )
                    )
            } else {
                shape
                    .strokeBorder(
                        LinearGradient(
                            stops: [
                                .init(color: PeachGlazePalette.softSpecularRose.opacity(0.62), location: 0.0),
                                .init(color: PeachGlazePalette.peachRoseGlaze.opacity(0.24), location: 0.45),
                                .init(color: PeachGlazePalette.iridescentOrchid.opacity(0.28), location: 0.78),
                                .init(color: PeachGlazePalette.darkAubergine.opacity(0.15), location: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: lineWidth
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

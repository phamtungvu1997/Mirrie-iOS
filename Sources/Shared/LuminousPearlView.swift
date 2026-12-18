import SwiftUI

/// Mirrie's minimal white floating Pearl Orb companion.
/// Softly lit with pastel lavender & rose-blush ambient aura, gentle breathing float,
/// and subtle reactive expressions (calm, happy, glowing, celebrating, alert).
struct LuminousPearlView: View {
    enum StateMode: Sendable {
        case calm
        case breathing
        case scanning
        case celebrating
        case urgentAmber
        case peeking
    }

    var mode: StateMode = .calm
    var size: CGFloat = 64

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let breath = sin(t * pulseSpeed)
            let floatY = CGFloat(sin(t * 1.4)) * (size * 0.035)
            let scale = 1.0 + CGFloat(breath) * 0.028

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                primaryAura.opacity(0.38),
                                secondaryAura.opacity(0.18),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: size * 0.10,
                            endRadius: size * 0.72
                        )
                    )
                    .frame(width: size * 1.42, height: size * 1.42)
                    .blur(radius: size * 0.14)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white,
                                Color(red: 0.985, green: 0.98, blue: 1.0),
                                rimTint.opacity(0.30)
                            ],
                            center: UnitPoint(x: 0.34, y: 0.28),
                            startRadius: size * 0.05,
                            endRadius: size * 0.56
                        )
                    )
                    .frame(width: size, height: size)
                    .overlay {
                        Ellipse()
                            .fill(Color.white.opacity(0.85))
                            .frame(width: size * 0.36, height: size * 0.20)
                            .rotationEffect(.degrees(-26))
                            .offset(x: -size * 0.14, y: -size * 0.24)
                            .blur(radius: size * 0.02)
                    }
                    .overlay {
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.95),
                                        primaryAura.opacity(0.24)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: max(1, size * 0.02)
                            )
                    }
                    .shadow(color: primaryAura.opacity(0.20), radius: size * 0.18, y: size * 0.10)
                    .shadow(color: Color.black.opacity(0.04), radius: size * 0.08, y: size * 0.04)

                pearlFace
                    .offset(y: size * 0.02)
            }
            .scaleEffect(scale)
            .offset(y: floatY)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var pearlFace: some View {
        let eyeSize = max(3.0, size * 0.085)
        let eyeSpacing = size * 0.20
        let inkColor = Color(red: 0.14, green: 0.14, blue: 0.18)

        VStack(spacing: size * 0.055) {
            HStack(spacing: eyeSpacing) {
                if mode == .celebrating {
                    PearlArcEye()
                        .stroke(inkColor, style: StrokeStyle(lineWidth: max(1.6, size * 0.036), lineCap: .round))
                        .frame(width: eyeSize * 1.4, height: eyeSize * 0.75)
                    PearlArcEye()
                        .stroke(inkColor, style: StrokeStyle(lineWidth: max(1.6, size * 0.036), lineCap: .round))
                        .frame(width: eyeSize * 1.4, height: eyeSize * 0.75)
                } else {
                    Circle().fill(inkColor).frame(width: eyeSize, height: eyeSize)
                    Circle().fill(inkColor).frame(width: eyeSize, height: eyeSize)
                }
            }

            PearlSmile(isOpen: mode == .celebrating)
                .stroke(inkColor, style: StrokeStyle(lineWidth: max(1.5, size * 0.032), lineCap: .round))
                .frame(width: size * 0.22, height: size * 0.09)
        }
        .overlay {
            HStack(spacing: size * 0.34) {
                Circle()
                    .fill(Color(red: 0.94, green: 0.56, blue: 0.69).opacity(0.30))
                    .frame(width: size * 0.14, height: size * 0.09)
                    .blur(radius: size * 0.025)
                Circle()
                    .fill(Color(red: 0.94, green: 0.56, blue: 0.69).opacity(0.30))
                    .frame(width: size * 0.14, height: size * 0.09)
                    .blur(radius: size * 0.025)
            }
            .offset(y: size * 0.05)
        }
    }

    private var pulseSpeed: Double {
        switch mode {
        case .breathing: return 1.1
        case .scanning: return 2.2
        case .celebrating: return 2.1
        case .urgentAmber: return 2.4
        default: return 1.45
        }
    }

    private var primaryAura: Color {
        switch mode {
        case .breathing: return Color(red: 0.35, green: 0.40, blue: 0.91)
        case .scanning: return Color(red: 0.29, green: 0.71, blue: 0.47)
        case .celebrating: return Color(red: 0.94, green: 0.56, blue: 0.69)
        case .urgentAmber: return Color(red: 0.91, green: 0.48, blue: 0.42)
        default: return Color(red: 0.35, green: 0.40, blue: 0.91)
        }
    }

    private var secondaryAura: Color {
        switch mode {
        case .breathing: return Color(red: 0.91, green: 0.90, blue: 0.98)
        case .scanning: return Color(red: 0.78, green: 0.94, blue: 0.85)
        case .celebrating: return Color(red: 0.98, green: 0.92, blue: 0.78)
        case .urgentAmber: return Color(red: 1.0, green: 0.90, blue: 0.88)
        default: return Color(red: 0.94, green: 0.56, blue: 0.69)
        }
    }

    private var rimTint: Color {
        switch mode {
        case .celebrating: return Color(red: 0.94, green: 0.56, blue: 0.69)
        case .urgentAmber: return Color(red: 0.91, green: 0.48, blue: 0.42)
        case .scanning: return Color(red: 0.29, green: 0.71, blue: 0.47)
        default: return Color(red: 0.75, green: 0.77, blue: 0.96)
        }
    }
}

private struct PearlSmile: Shape {
    var isOpen: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * (isOpen ? 1.45 : 1.15))
        )
        return p
    }
}

private struct PearlArcEye: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        return p
    }
}

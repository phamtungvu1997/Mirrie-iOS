import SwiftUI

/// Sculptural pure-SwiftUI Canvas + TimelineView iridescent 3D liquid-glass orb/pearl companion
/// inspired by Apple Siri / Journal luminescence. Breathes softly during wait timers, shimmers
/// during AI scanning, and flares warmly on streak milestones.
struct LuminousPearlView: View {
    enum StateMode: Sendable {
        case calm
        case peeking
        case scanning
        case breathing
        case celebrating
        case urgentAmber
    }

    var mode: StateMode = .calm
    var size: CGFloat = 64

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let breath = sin(t * breathSpeed) * 0.045
            let driftX = cos(t * 1.1) * size * 0.06
            let driftY = sin(t * 0.9) * size * 0.06

            Canvas { context, canvasSize in
                let rect = CGRect(origin: .zero, size: canvasSize)
                let center = CGPoint(x: rect.midX, y: rect.midY)
                let radius = min(rect.width, rect.height) * (0.43 + breath)

                // Soft ambient luminous halo
                let haloRect = CGRect(
                    x: center.x - radius * 1.15,
                    y: center.y - radius * 1.15,
                    width: radius * 2.3,
                    height: radius * 2.3
                )
                context.fill(
                    Path(ellipseIn: haloRect),
                    with: .radialGradient(
                        Gradient(colors: [primaryGlow.opacity(0.32), .clear]),
                        center: center,
                        startRadius: radius * 0.2,
                        endRadius: radius * 1.15
                    )
                )

                // Core iridescent glass sphere
                let orbRect = CGRect(
                    x: center.x - radius,
                    y: center.y - radius,
                    width: radius * 2,
                    height: radius * 2
                )
                let orbPath = Path(ellipseIn: orbRect)
                context.fill(
                    orbPath,
                    with: .radialGradient(
                        Gradient(colors: palette),
                        center: CGPoint(x: center.x - radius * 0.25 + driftX * 0.4, y: center.y - radius * 0.28 + driftY * 0.4),
                        startRadius: radius * 0.05,
                        endRadius: radius * 1.18
                    )
                )

                // Secondary internal liquid caustic ribbon
                let causticCenter = CGPoint(x: center.x + driftX, y: center.y + radius * 0.22 + driftY * 0.6)
                let causticRect = CGRect(
                    x: causticCenter.x - radius * 0.68,
                    y: causticCenter.y - radius * 0.42,
                    width: radius * 1.36,
                    height: radius * 0.84
                )
                context.fill(
                    Path(ellipseIn: causticRect),
                    with: .radialGradient(
                        Gradient(colors: [secondaryGlow.opacity(0.55), .clear]),
                        center: causticCenter,
                        startRadius: 1,
                        endRadius: radius * 0.68
                    )
                )

                // Crisp top-left liquid glass specular highlight
                let specRect = CGRect(
                    x: center.x - radius * 0.56,
                    y: center.y - radius * 0.64,
                    width: radius * 0.62,
                    height: radius * 0.30
                )
                context.fill(
                    Path(ellipseIn: specRect),
                    with: .linearGradient(
                        Gradient(colors: [Color.white.opacity(0.85), Color.white.opacity(0.05)]),
                        startPoint: CGPoint(x: specRect.minX, y: specRect.minY),
                        endPoint: CGPoint(x: specRect.maxX, y: specRect.maxY)
                    )
                )

                // Hairline 0.75pt top-lit glass rim
                context.stroke(
                    orbPath,
                    with: .linearGradient(
                        Gradient(colors: [Color.white.opacity(0.75), Color.white.opacity(0.10)]),
                        startPoint: CGPoint(x: orbRect.midX, y: orbRect.minY),
                        endPoint: CGPoint(x: orbRect.midX, y: orbRect.maxY)
                    ),
                    lineWidth: max(0.75, size * 0.018)
                )
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var breathSpeed: Double {
        switch mode {
        case .breathing: return 1.4
        case .scanning: return 3.2
        case .celebrating: return 2.8
        case .urgentAmber: return 3.6
        default: return 1.8
        }
    }

    private var primaryGlow: Color {
        switch mode {
        case .breathing: return Color(red: 0.039, green: 0.518, blue: 1.0)     // Aqua Dew
        case .scanning: return Color(red: 0.188, green: 0.820, blue: 0.345)     // Botanical Mint
        case .celebrating: return Color(red: 1.0, green: 0.624, blue: 0.039)    // Warm Amber
        case .urgentAmber: return Color(red: 1.0, green: 0.420, blue: 0.0)      // Fiery Amber
        default: return Color(red: 1.0, green: 0.216, blue: 0.373)              // Rose Quartz
        }
    }

    private var secondaryGlow: Color {
        switch mode {
        case .breathing: return Color(red: 0.353, green: 0.784, blue: 0.980)
        case .scanning: return Color(red: 0.388, green: 0.902, blue: 0.745)
        case .celebrating: return Color(red: 1.0, green: 0.392, blue: 0.510)
        case .urgentAmber: return Color(red: 1.0, green: 0.231, blue: 0.188)
        default: return Color(red: 0.353, green: 0.784, blue: 0.980)
        }
    }

    private var palette: [Color] {
        switch mode {
        case .breathing:
            return [Color.white, Color(red: 0.56, green: 0.86, blue: 1.0), Color(red: 0.04, green: 0.52, blue: 1.0)]
        case .scanning:
            return [Color.white, Color(red: 0.62, green: 0.96, blue: 0.78), Color(red: 0.19, green: 0.82, blue: 0.35)]
        case .celebrating:
            return [Color.white, Color(red: 1.0, green: 0.85, blue: 0.55), Color(red: 1.0, green: 0.22, blue: 0.37)]
        case .urgentAmber:
            return [Color(red: 1.0, green: 0.92, blue: 0.78), Color(red: 1.0, green: 0.62, blue: 0.04), Color(red: 1.0, green: 0.23, blue: 0.19)]
        default:
            return [Color.white, Color(red: 1.0, green: 0.78, blue: 0.85), Color(red: 1.0, green: 0.22, blue: 0.37)]
        }
    }
}

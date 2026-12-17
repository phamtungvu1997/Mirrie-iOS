import SwiftUI

enum MascotMood: String, CaseIterable, Sendable {
    case idle
    case scanningLaser
    case timerZen
    case celebratingJump
    case streakDanger
}

struct MascotPose {
    var lift: Double = 0
    var squashX: Double = 1
    var squashY: Double = 1
    var tilt: Double = 0
    var blink: Double = 1
}

private struct MascotMotion {
    var crouch: Double
    var peak: Double
    var squash: Double
    var stretch: Double
    var upTime: Double
    var downTime: Double
    var rest: Double
    var tilt: Double
    var shakeTime: Double
    var tiltRest: Double

    static func motion(for mood: MascotMood) -> MascotMotion {
        switch mood {
        case .idle:
            return MascotMotion(crouch: 1, peak: -7, squash: 0.98, stretch: 1.02, upTime: 0.9, downTime: 0.9, rest: 0.2, tilt: 2, shakeTime: 0.9, tiltRest: 0.4)
        case .scanningLaser:
            return MascotMotion(crouch: 0, peak: -4, squash: 0.99, stretch: 1.01, upTime: 0.35, downTime: 0.35, rest: 0.05, tilt: 7, shakeTime: 0.3, tiltRest: 0.05)
        case .timerZen:
            return MascotMotion(crouch: 0, peak: -10, squash: 1, stretch: 1.02, upTime: 1.8, downTime: 1.8, rest: 0.3, tilt: 0.5, shakeTime: 1.8, tiltRest: 0.3)
        case .celebratingJump:
            return MascotMotion(crouch: 6, peak: -46, squash: 0.84, stretch: 1.12, upTime: 0.28, downTime: 0.3, rest: 0.25, tilt: 10, shakeTime: 0.14, tiltRest: 0.5)
        case .streakDanger:
            return MascotMotion(crouch: 0, peak: -3, squash: 0.97, stretch: 1.0, upTime: 0.2, downTime: 0.2, rest: 0.8, tilt: 9, shakeTime: 0.07, tiltRest: 0.9)
        }
    }
}

/// The Mirrie mascot: a glowing mirror-droplet drawn entirely with Canvas and animated with
/// KeyframeAnimator (squash & stretch, tilt shakes, blinks). No bitmap assets.
struct MirrieMascotView: View {
    var mood: MascotMood = .idle
    var size: CGFloat = 120

    var body: some View {
        let m = MascotMotion.motion(for: mood)
        KeyframeAnimator(initialValue: MascotPose(), repeating: true) { pose in
            MascotFigure(mood: mood, blink: pose.blink)
                .frame(width: size, height: size * 1.12)
                .scaleEffect(x: pose.squashX, y: pose.squashY, anchor: .bottom)
                .rotationEffect(.degrees(pose.tilt), anchor: .bottom)
                .offset(y: pose.lift)
        } keyframes: { _ in
            KeyframeTrack(\MascotPose.lift) {
                CubicKeyframe(m.crouch, duration: 0.12)
                SpringKeyframe(m.peak, duration: m.upTime, spring: .snappy)
                CubicKeyframe(0, duration: m.downTime)
                LinearKeyframe(0, duration: m.rest)
            }
            KeyframeTrack(\MascotPose.squashY) {
                CubicKeyframe(m.squash, duration: 0.12)
                CubicKeyframe(m.stretch, duration: m.upTime)
                CubicKeyframe(1, duration: m.downTime)
                LinearKeyframe(1, duration: m.rest)
            }
            KeyframeTrack(\MascotPose.squashX) {
                CubicKeyframe(2 - m.squash, duration: 0.12)
                CubicKeyframe(2 - m.stretch, duration: m.upTime)
                CubicKeyframe(1, duration: m.downTime)
                LinearKeyframe(1, duration: m.rest)
            }
            KeyframeTrack(\MascotPose.tilt) {
                CubicKeyframe(m.tilt, duration: m.shakeTime)
                CubicKeyframe(-m.tilt, duration: m.shakeTime)
                CubicKeyframe(m.tilt * 0.5, duration: m.shakeTime)
                CubicKeyframe(0, duration: m.shakeTime)
                LinearKeyframe(0, duration: m.tiltRest)
            }
            KeyframeTrack(\MascotPose.blink) {
                LinearKeyframe(1, duration: 2.2)
                LinearKeyframe(0.1, duration: 0.07)
                LinearKeyframe(1, duration: 0.09)
            }
        }
        .id(mood)
        .accessibilityHidden(true)
    }
}

struct MascotFigure: View {
    var mood: MascotMood
    var blink: Double

    private var palette: (Color, Color, Color) {
        switch mood {
        case .streakDanger: return (Color(hex: 0xFFC46B), Color(hex: 0xFF9600), Color(hex: 0xFF9600))
        case .celebratingJump: return (Color(hex: 0xFFD6E0), Color(hex: 0xFF6B8B), Color(hex: 0xFFC800))
        case .timerZen: return (Color(hex: 0xC9F2D4), Color(hex: 0x34C759), Color(hex: 0x34C759))
        case .idle, .scanningLaser: return (Color(hex: 0xA8E4FF), Color(hex: 0x1CB0F6), Color(hex: 0x1CB0F6))
        }
    }

    var body: some View {
        let colors = palette
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let drop = Self.dropletPath(in: CGRect(x: w * 0.08, y: 0, width: w * 0.84, height: h * 0.96))

            // Soft glow halo
            var glow = context
            glow.addFilter(.blur(radius: w * 0.07))
            glow.fill(drop, with: .color(colors.2.opacity(0.45)))

            // Body gradient
            context.fill(drop, with: .linearGradient(
                Gradient(colors: [colors.0, colors.1]),
                startPoint: CGPoint(x: w * 0.3, y: 0),
                endPoint: CGPoint(x: w * 0.7, y: h)
            ))
            context.stroke(drop, with: .color(colors.1.darker(by: 0.12)), lineWidth: max(2, w * 0.025))

            // Mirror face
            let face = CGRect(x: w * 0.26, y: h * 0.42, width: w * 0.48, height: h * 0.42)
            context.fill(Path(ellipseIn: face), with: .color(.white.opacity(0.92)))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.3, y: h * 0.45, width: w * 0.12, height: h * 0.07)), with: .color(.white))

            // Shine streak
            var shine = Path()
            shine.move(to: CGPoint(x: w * 0.34, y: h * 0.2))
            shine.addQuadCurve(to: CGPoint(x: w * 0.26, y: h * 0.4), control: CGPoint(x: w * 0.27, y: h * 0.27))
            context.stroke(shine, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: w * 0.04, lineCap: .round))

            let ink = Color(hex: 0x14151A)
            let eyeY = h * 0.56
            let eyeW = w * 0.075
            let eyeH = h * 0.085 * max(0.1, blink)
            if mood == .timerZen {
                for x in [w * 0.41, w * 0.59] {
                    var lid = Path()
                    lid.addArc(center: CGPoint(x: x, y: eyeY), radius: eyeW * 0.7, startAngle: .degrees(20), endAngle: .degrees(160), clockwise: false)
                    context.stroke(lid, with: .color(ink), style: StrokeStyle(lineWidth: w * 0.025, lineCap: .round))
                }
            } else {
                for x in [w * 0.41, w * 0.59] {
                    let rect = CGRect(x: x - eyeW / 2, y: eyeY - eyeH / 2, width: eyeW, height: eyeH)
                    context.fill(Path(ellipseIn: rect), with: .color(ink))
                    if blink > 0.5 {
                        context.fill(Path(ellipseIn: CGRect(x: x - eyeW * 0.1, y: eyeY - eyeH * 0.35, width: eyeW * 0.35, height: eyeW * 0.35)), with: .color(.white))
                    }
                }
            }

            // Mouth
            var mouth = Path()
            let mouthY = h * 0.69
            switch mood {
            case .streakDanger:
                mouth.move(to: CGPoint(x: w * 0.44, y: mouthY + h * 0.02))
                mouth.addQuadCurve(to: CGPoint(x: w * 0.56, y: mouthY + h * 0.02), control: CGPoint(x: w * 0.5, y: mouthY - h * 0.03))
                context.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: w * 0.025, lineCap: .round))
            case .celebratingJump:
                mouth.move(to: CGPoint(x: w * 0.42, y: mouthY - h * 0.01))
                mouth.addQuadCurve(to: CGPoint(x: w * 0.58, y: mouthY - h * 0.01), control: CGPoint(x: w * 0.5, y: mouthY + h * 0.09))
                mouth.closeSubpath()
                context.fill(mouth, with: .color(ink))
            default:
                mouth.move(to: CGPoint(x: w * 0.44, y: mouthY))
                mouth.addQuadCurve(to: CGPoint(x: w * 0.56, y: mouthY), control: CGPoint(x: w * 0.5, y: mouthY + h * 0.045))
                context.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: w * 0.025, lineCap: .round))
            }

            // Cheeks
            for x in [w * 0.33, w * 0.67] {
                context.fill(Path(ellipseIn: CGRect(x: x - w * 0.045, y: h * 0.64, width: w * 0.09, height: h * 0.04)), with: .color(Color(hex: 0xFF6B8B).opacity(0.45)))
            }

            // Mood accessories
            switch mood {
            case .scanningLaser:
                var beam = Path()
                beam.addRoundedRect(in: CGRect(x: 0, y: h * 0.5, width: w, height: h * 0.025), cornerSize: CGSize(width: 4, height: 4))
                context.fill(beam, with: .color(Color(hex: 0xFF4B4B).opacity(0.8)))
            case .celebratingJump:
                for (x, y, r) in [(w * 0.08, h * 0.18, w * 0.07), (w * 0.92, h * 0.28, w * 0.06), (w * 0.85, h * 0.04, w * 0.045)] {
                    context.fill(Self.sparkle(center: CGPoint(x: x, y: y), radius: r), with: .color(Color(hex: 0xFFC800)))
                }
            case .streakDanger:
                var sweat = Path()
                sweat.move(to: CGPoint(x: w * 0.8, y: h * 0.3))
                sweat.addQuadCurve(to: CGPoint(x: w * 0.8, y: h * 0.42), control: CGPoint(x: w * 0.88, y: h * 0.4))
                sweat.addQuadCurve(to: CGPoint(x: w * 0.8, y: h * 0.3), control: CGPoint(x: w * 0.72, y: h * 0.4))
                context.fill(sweat, with: .color(Color(hex: 0x32ADE6)))
            case .timerZen:
                context.fill(Self.sparkle(center: CGPoint(x: w * 0.88, y: h * 0.16), radius: w * 0.05), with: .color(.white))
            case .idle:
                context.fill(Self.sparkle(center: CGPoint(x: w * 0.86, y: h * 0.12), radius: w * 0.055), with: .color(.white))
            }
        }
        .shadow(color: colors.2.opacity(0.35), radius: 14, y: 6)
    }

    static func dropletPath(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height, x = rect.minX, y = rect.minY
        var p = Path()
        p.move(to: CGPoint(x: x + w / 2, y: y))
        p.addCurve(to: CGPoint(x: x + w * 0.97, y: y + h * 0.64), control1: CGPoint(x: x + w * 0.64, y: y + h * 0.2), control2: CGPoint(x: x + w * 0.97, y: y + h * 0.4))
        p.addCurve(to: CGPoint(x: x + w / 2, y: y + h), control1: CGPoint(x: x + w * 0.97, y: y + h * 0.86), control2: CGPoint(x: x + w * 0.76, y: y + h))
        p.addCurve(to: CGPoint(x: x + w * 0.03, y: y + h * 0.64), control1: CGPoint(x: x + w * 0.24, y: y + h), control2: CGPoint(x: x + w * 0.03, y: y + h * 0.86))
        p.addCurve(to: CGPoint(x: x + w / 2, y: y), control1: CGPoint(x: x + w * 0.03, y: y + h * 0.4), control2: CGPoint(x: x + w * 0.36, y: y + h * 0.2))
        p.closeSubpath()
        return p
    }

    static func sparkle(center c: CGPoint, radius r: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: c.x, y: c.y - r))
        p.addQuadCurve(to: CGPoint(x: c.x + r, y: c.y), control: CGPoint(x: c.x + r * 0.15, y: c.y - r * 0.15))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y + r), control: CGPoint(x: c.x + r * 0.15, y: c.y + r * 0.15))
        p.addQuadCurve(to: CGPoint(x: c.x - r, y: c.y), control: CGPoint(x: c.x - r * 0.15, y: c.y + r * 0.15))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y - r), control: CGPoint(x: c.x - r * 0.15, y: c.y - r * 0.15))
        p.closeSubpath()
        return p
    }
}

/// Duolingo-style speech bubble that sits next to the mascot.
struct MascotSpeechBubble: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.mirrie(16, weight: .semibold))
            .foregroundStyle(MirrieTheme.ink)
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(MirrieTheme.surface))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth))
    }
}

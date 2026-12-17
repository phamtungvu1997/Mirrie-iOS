import SwiftUI

enum MascotMood: String, CaseIterable, Sendable {
    case idle
    case scanningLaser
    case timerZen
    case celebratingJump
    case streakDanger
    case happyBounce
    case encouragingNod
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
            return MascotMotion(crouch: 1, peak: -6, squash: 0.98, stretch: 1.02, upTime: 0.9, downTime: 0.9, rest: 0.2, tilt: 2, shakeTime: 0.9, tiltRest: 0.4)
        case .scanningLaser:
            return MascotMotion(crouch: 0, peak: -4, squash: 0.99, stretch: 1.01, upTime: 0.35, downTime: 0.35, rest: 0.05, tilt: 6, shakeTime: 0.3, tiltRest: 0.05)
        case .timerZen:
            return MascotMotion(crouch: 0, peak: -9, squash: 1, stretch: 1.02, upTime: 1.8, downTime: 1.8, rest: 0.3, tilt: 0.5, shakeTime: 1.8, tiltRest: 0.3)
        case .celebratingJump:
            return MascotMotion(crouch: 6, peak: -42, squash: 0.84, stretch: 1.12, upTime: 0.28, downTime: 0.3, rest: 0.25, tilt: 10, shakeTime: 0.14, tiltRest: 0.5)
        case .streakDanger:
            return MascotMotion(crouch: 0, peak: -3, squash: 0.97, stretch: 1.0, upTime: 0.2, downTime: 0.2, rest: 0.8, tilt: 9, shakeTime: 0.07, tiltRest: 0.9)
        case .happyBounce:
            return MascotMotion(crouch: 5, peak: -24, squash: 0.88, stretch: 1.09, upTime: 0.22, downTime: 0.26, rest: 0.35, tilt: 7, shakeTime: 0.16, tiltRest: 0.4)
        case .encouragingNod:
            return MascotMotion(crouch: 2, peak: -10, squash: 0.95, stretch: 1.04, upTime: 0.35, downTime: 0.35, rest: 0.35, tilt: 4, shakeTime: 0.3, tiltRest: 0.35)
        }
    }
}

/// The Mirrie mascot: a warm editorial mirror-droplet drawn with Canvas and animated with
/// KeyframeAnimator + reactive spring bounce when users select options or hit milestones.
struct MirrieMascotView: View {
    var mood: MascotMood = .idle
    var size: CGFloat = 120
    var reactionTrigger: Int = 0

    @State private var reactPop = false

    var body: some View {
        let m = MascotMotion.motion(for: mood)
        KeyframeAnimator(initialValue: MascotPose(), repeating: true) { pose in
            MascotFigure(mood: mood, blink: pose.blink)
                .frame(width: size, height: size * 1.12)
                .scaleEffect(x: pose.squashX * (reactPop ? 1.12 : 1.0), y: pose.squashY * (reactPop ? 1.12 : 1.0), anchor: .bottom)
                .rotationEffect(.degrees(pose.tilt + (reactPop ? -6 : 0)), anchor: .bottom)
                .offset(y: pose.lift + (reactPop ? -12 : 0))
        } keyframes: { _ in
            KeyframeTrack(MascotPose.lift) {
                CubicKeyframe(m.crouch, duration: 0.12)
                SpringKeyframe(m.peak, duration: m.upTime, spring: .snappy)
                CubicKeyframe(0, duration: m.downTime)
                LinearKeyframe(0, duration: m.rest)
            }
            KeyframeTrack(MascotPose.squashY) {
                CubicKeyframe(m.squash, duration: 0.12)
                CubicKeyframe(m.stretch, duration: m.upTime)
                CubicKeyframe(1, duration: m.downTime)
                LinearKeyframe(1, duration: m.rest)
            }
            KeyframeTrack(MascotPose.squashX) {
                CubicKeyframe(2 - m.squash, duration: 0.12)
                CubicKeyframe(2 - m.stretch, duration: m.upTime)
                CubicKeyframe(1, duration: m.downTime)
                LinearKeyframe(1, duration: m.rest)
            }
            KeyframeTrack(MascotPose.tilt) {
                CubicKeyframe(m.tilt, duration: m.shakeTime)
                CubicKeyframe(-m.tilt, duration: m.shakeTime)
                CubicKeyframe(m.tilt * 0.5, duration: m.shakeTime)
                CubicKeyframe(0, duration: m.shakeTime)
                LinearKeyframe(0, duration: m.tiltRest)
            }
            KeyframeTrack(MascotPose.blink) {
                LinearKeyframe(1, duration: 2.2)
                LinearKeyframe(0.1, duration: 0.07)
                LinearKeyframe(1, duration: 0.09)
            }
        }
        .id(mood)
        .onChange(of: reactionTrigger) { _, _ in
            withAnimation(MirrieTheme.Motion.bouncy) { reactPop = true }
            Task {
                try? await Task.sleep(for: .milliseconds(220))
                withAnimation(MirrieTheme.Motion.snappy) { reactPop = false }
            }
        }
        .accessibilityHidden(true)
    }
}

struct MascotFigure: View {
    let mood: MascotMood
    let blink: Double

    private var colors: (Color, Color, Color) {
        switch mood {
        case .idle, .encouragingNod:
            return (Color(hex: 0xFAD3C8), Color(hex: 0xE85D75), Color(hex: 0xD96B43))
        case .scanningLaser:
            return (Color(hex: 0xC6E8FF), Color(hex: 0x2D8CFF), Color(hex: 0x1B69CC))
        case .timerZen:
            return (Color(hex: 0xC8F0DA), Color(hex: 0x2FA36B), Color(hex: 0x1E7B4E))
        case .celebratingJump, .happyBounce:
            return (Color(hex: 0xFFE5A3), Color(hex: 0xE87424), Color(hex: 0xE85D75))
        case .streakDanger:
            return (Color(hex: 0xFFD0C4), Color(hex: 0xD93B3B), Color(hex: 0xA82424))
        }
    }

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height

            let drop = Self.dropletPath(in: CGRect(x: w * 0.08, y: h * 0.06, width: w * 0.84, height: h * 0.88))
            context.fill(
                drop,
                with: .linearGradient(
                    Gradient(colors: [colors.0, colors.1, colors.2]),
                    startPoint: CGPoint(x: w * 0.25, y: 0),
                    endPoint: CGPoint(x: w * 0.8, y: h)
                )
            )
            context.stroke(drop, with: .color(.white.opacity(0.65)), lineWidth: max(1.5, w * 0.024))

            let sheen = Path(ellipseIn: CGRect(x: w * 0.24, y: h * 0.26, width: w * 0.14, height: h * 0.22))
            context.fill(sheen, with: .color(.white.opacity(0.45)))

            let eyeY = h * 0.56
            let eyeR = w * 0.065
            let leftEye = CGPoint(x: w * 0.40, y: eyeY)
            let rightEye = CGPoint(x: w * 0.60, y: eyeY)
            let eyeColor = Color(hex: 0x1C1917)

            switch mood {
            case .timerZen:
                for pt in [leftEye, rightEye] {
                    var arc = Path()
                    arc.move(to: CGPoint(x: pt.x - eyeR, y: pt.y))
                    arc.addQuadCurve(to: CGPoint(x: pt.x + eyeR, y: pt.y), control: CGPoint(x: pt.x, y: pt.y + eyeR * 1.1))
                    context.stroke(arc, with: .color(eyeColor), style: StrokeStyle(lineWidth: max(2, w * 0.03), lineCap: .round))
                }
            case .celebratingJump, .happyBounce:
                for pt in [leftEye, rightEye] {
                    var arc = Path()
                    arc.move(to: CGPoint(x: pt.x - eyeR, y: pt.y + eyeR * 0.3))
                    arc.addQuadCurve(to: CGPoint(x: pt.x + eyeR, y: pt.y + eyeR * 0.3), control: CGPoint(x: pt.x, y: pt.y - eyeR * 1.1))
                    context.stroke(arc, with: .color(eyeColor), style: StrokeStyle(lineWidth: max(2.2, w * 0.032), lineCap: .round))
                }
            default:
                let bh = max(2, eyeR * 2 * blink)
                for pt in [leftEye, rightEye] {
                    let rect = CGRect(x: pt.x - eyeR, y: pt.y - bh / 2, width: eyeR * 2, height: bh)
                    context.fill(Path(ellipseIn: rect), with: .color(eyeColor))
                    if blink > 0.5 {
                        let dot = CGRect(x: pt.x - eyeR * 0.35, y: pt.y - eyeR * 0.55, width: eyeR * 0.65, height: eyeR * 0.65)
                        context.fill(Path(ellipseIn: dot), with: .color(.white))
                    }
                }
            }

            var mouth = Path()
            switch mood {
            case .streakDanger:
                mouth.move(to: CGPoint(x: w * 0.44, y: h * 0.72))
                mouth.addQuadCurve(to: CGPoint(x: w * 0.56, y: h * 0.72), control: CGPoint(x: w * 0.5, y: h * 0.66))
            case .celebratingJump, .happyBounce:
                mouth.move(to: CGPoint(x: w * 0.41, y: h * 0.66))
                mouth.addQuadCurve(to: CGPoint(x: w * 0.59, y: h * 0.66), control: CGPoint(x: w * 0.5, y: h * 0.78))
            default:
                mouth.move(to: CGPoint(x: w * 0.44, y: h * 0.67))
                mouth.addQuadCurve(to: CGPoint(x: w * 0.56, y: h * 0.67), control: CGPoint(x: w * 0.5, y: h * 0.74))
            }
            context.stroke(mouth, with: .color(eyeColor), style: StrokeStyle(lineWidth: max(2, w * 0.028), lineCap: .round))

            // Warm blush cheeks
            for x in [w * 0.33, w * 0.67] {
                context.fill(Path(ellipseIn: CGRect(x: x - w * 0.05, y: h * 0.64, width: w * 0.10, height: h * 0.044)), with: .color(Color(hex: 0xE85D75).opacity(0.45)))
            }

            // Mood accessories
            switch mood {
            case .scanningLaser:
                var beam = Path()
                beam.addRoundedRect(in: CGRect(x: 0, y: h * 0.5, width: w, height: h * 0.025), cornerSize: CGSize(width: 4, height: 4))
                context.fill(beam, with: .color(Color(hex: 0xD93B3B).opacity(0.85)))
            case .celebratingJump, .happyBounce:
                for (x, y, r) in [(w * 0.08, h * 0.18, w * 0.07), (w * 0.92, h * 0.28, w * 0.06), (w * 0.85, h * 0.04, w * 0.045)] {
                    context.fill(Self.sparkle(center: CGPoint(x: x, y: y), radius: r), with: .color(Color(hex: 0xE5A91A)))
                }
            case .streakDanger:
                var sweat = Path()
                sweat.move(to: CGPoint(x: w * 0.8, y: h * 0.3))
                sweat.addQuadCurve(to: CGPoint(x: w * 0.8, y: h * 0.42), control: CGPoint(x: w * 0.88, y: h * 0.4))
                sweat.addQuadCurve(to: CGPoint(x: w * 0.8, y: h * 0.3), control: CGPoint(x: w * 0.72, y: h * 0.4))
                context.fill(sweat, with: .color(Color(hex: 0x3B9ED8)))
            case .timerZen, .encouragingNod:
                context.fill(Self.sparkle(center: CGPoint(x: w * 0.88, y: h * 0.16), radius: w * 0.055), with: .color(.white))
            case .idle:
                context.fill(Self.sparkle(center: CGPoint(x: w * 0.86, y: h * 0.12), radius: w * 0.055), with: .color(.white))
            }
        }
        .shadow(color: colors.2.opacity(0.28), radius: 12, y: 5)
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

/// Duolingo-style speech bubble that sits next to the mascot with warm editorial framing.
struct MascotSpeechBubble: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.mirrie(15, weight: .semibold))
            .foregroundStyle(MirrieTheme.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(MirrieTheme.surface))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth))
    }
}

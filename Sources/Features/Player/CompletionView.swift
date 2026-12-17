import SwiftUI
import UIKit

/// Celebration screen: mascot jump, confetti burst, rolling +50 XP, streak ignition and a 1-tap
/// 9:16 shareable Glow Scorecard rendered with ImageRenderer.
struct CompletionView: View {
    let routine: RoutineRecord
    let info: CompletionInfo
    let onContinue: () -> Void

    @State private var displayedXP = 0
    @State private var flameLit = false
    @State private var scorecard: UIImage?

    var body: some View {
        ZStack {
            ConfettiView()
                .ignoresSafeArea()
                .allowsHitTesting(false)
            VStack(spacing: 18) {
                Spacer(minLength: 10)
                MirrieMascotView(mood: .celebratingJump, size: 130)
                    .frame(height: 170)
                Text("Routine complete!")
                    .font(.mirrie(32, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)
                Text(routine.title)
                    .font(.mirrie(17, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)

                HStack(spacing: 12) {
                    StatTile(title: "XP EARNED", value: "+\(displayedXP)", tint: MirrieTheme.gold, symbol: "bolt.fill")
                    StatTile(title: "GLOW STREAK", value: "\(info.streak)", tint: MirrieTheme.flame, symbol: "flame.fill")
                        .scaleEffect(flameLit ? 1 : 0.6)
                        .opacity(flameLit ? 1 : 0.3)
                    StatTile(title: "HARMONY", value: "\(routine.harmonyScore)", tint: MirrieTheme.actives, symbol: "sparkles")
                }

                if let milestone = info.milestone {
                    Label("\(milestone)-day milestone unlocked!", systemImage: "gift.fill")
                        .font(.mirrie(15, weight: .heavy))
                        .foregroundStyle(MirrieTheme.terracotta)
                }
                if info.shieldEarned {
                    Label("You earned a Freeze Shield", systemImage: "snowflake")
                        .font(.mirrie(15, weight: .heavy))
                        .foregroundStyle(MirrieTheme.frost)
                }
                if info.shieldsUsed > 0 {
                    Label("\(info.shieldsUsed) Freeze Shield\(info.shieldsUsed == 1 ? "" : "s") saved your streak", systemImage: "shield.lefthalf.filled")
                        .font(.mirrie(15, weight: .heavy))
                        .foregroundStyle(MirrieTheme.frost)
                }
                Spacer()

                if let scorecard {
                    ShareLink(
                        item: Image(uiImage: scorecard),
                        preview: SharePreview("My Mirrie Glow Scorecard", image: Image(uiImage: scorecard))
                    ) {
                        Label("Share Glow Scorecard", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.tactile(MirrieTheme.barrier, sound: .select))
                }
                Button("Continue") { onContinue() }
                    .buttonStyle(.tactile(MirrieTheme.actives))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .onAppear {
            renderScorecard()
            Task { @MainActor in
                for value in stride(from: 0, through: info.xp, by: 5) {
                    try? await Task.sleep(for: .milliseconds(28))
                    withAnimation(.snappy) { displayedXP = value }
                    if value % 10 == 0 { SoundAndHapticsEngine.shared.play(.tick) }
                }
                SoundAndHapticsEngine.shared.impact(.heavy)
                withAnimation(.spring(response: 0.45, dampingFraction: 0.5)) { flameLit = true }
            }
        }
    }

    private func renderScorecard() {
        let card = GlowScorecardView(
            title: routine.title,
            category: routine.category,
            score: routine.harmonyScore,
            rings: routine.rings,
            streak: info.streak,
            xp: info.xp,
            steps: routine.orderedSteps.map(\.title),
            date: Date()
        )
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        scorecard = renderer.uiImage
    }
}

private struct StatTile: View {
    let title: String
    let value: String
    let tint: Color
    let symbol: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.mirrie(10, weight: .black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
                .background(tint)
            HStack(spacing: 4) {
                Image(systemName: symbol).foregroundStyle(tint)
                Text(value)
                    .tabularRounded(22, weight: .black)
                    .foregroundStyle(MirrieTheme.ink)
                    .contentTransition(.numericText())
            }
            .padding(.bottom, 8)
        }
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(MirrieTheme.surface))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(tint, lineWidth: 2))
    }
}

/// Physics confetti burst drawn in a Canvas driven by TimelineView.
struct ConfettiView: View {
    struct Particle {
        var x: Double
        var vx: Double
        var vy: Double
        var spin: Double
        var size: Double
        var color: Color
        var delay: Double
    }

    @State private var start = Date()
    @State private var particles: [Particle] = (0..<90).map { _ in
        Particle(
            x: Double.random(in: 0.2...0.8),
            vx: Double.random(in: -0.35...0.35),
            vy: Double.random(in: -1.25 ... -0.6),
            spin: Double.random(in: -8...8),
            size: Double.random(in: 6...12),
            color: [MirrieTheme.hydration, MirrieTheme.actives, MirrieTheme.barrier, MirrieTheme.gold, MirrieTheme.terracotta, MirrieTheme.flame].randomElement() ?? MirrieTheme.gold,
            delay: Double.random(in: 0...0.25)
        )
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let elapsed = timeline.date.timeIntervalSince(start)
                guard elapsed < 4 else { return }
                for particle in particles {
                    let t = max(0, elapsed - particle.delay)
                    let x = (particle.x + particle.vx * t) * size.width
                    let y = size.height * 0.45 + (particle.vy * t + 0.9 * t * t) * size.height * 0.5
                    let opacity = max(0, 1 - t / 3.5)
                    var ctx = context
                    ctx.opacity = opacity
                    ctx.translateBy(x: x, y: y)
                    ctx.rotate(by: .radians(particle.spin * t))
                    let rect = CGRect(x: -particle.size / 2, y: -particle.size / 4, width: particle.size, height: particle.size / 2)
                    ctx.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(particle.color))
                }
            }
        }
        .onAppear { start = Date() }
    }
}

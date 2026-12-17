import SwiftUI

/// Screen 04 — THE HOOK: Interactive "Tap to Catch the Clash" Sandbox.
/// Displays "Viral TikTok Glass Skin Routine" with 4 bottle pills. Tapping SCAN sweeps a glowing
/// mint scanner beam, shakes AHA Toner + 0.5% Retinol with a coral alert spark, and bursts +25 GLOW XP!
struct AhaDemoStepView: View {
    @Binding var clashCaught: Bool
    let onContinue: () -> Void

    @State private var isScanning = false
    @State private var beamProgress: CGFloat = 0
    @State private var shakeOffset: CGFloat = 0

    private let bottles: [(String, GlossyBeautyToken, Bool)] = [
        ("Cleanser", .cleanser, false),
        ("AHA Toner", .dropper, true),
        ("0.5% Retinol", .retinol, true),
        ("Barrier Cream", .creamJar, false)
    ]

    var body: some View {
        VStack(spacing: MirrieTheme.verticalRhythm) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Spot the barrier clash")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(MirrieTheme.ink)
                Text("Tap SCAN to see how Mirrie protects your skin.")
                    .font(.system(.subheadline, design: .default).weight(.medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Floating Sample Card: Viral TikTok Glass Skin Routine
            ZStack {
                Tactile3DCard(
                    cornerRadius: 26,
                    padding: 18,
                    borderColor: clashCaught ? MirrieTheme.sorbetRose : MirrieTheme.border,
                    showLip: true,
                    lipColor: clashCaught ? MirrieTheme.sorbetRose.opacity(0.35) : MirrieTheme.border
                ) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Label("Viral TikTok Glass Skin Routine", systemImage: "play.circle.fill")
                                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                .foregroundStyle(MirrieTheme.ink)
                                .lineLimit(1)
                            Spacer()
                            if clashCaught {
                                Text("+25 GLOW XP")
                                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(MirrieTheme.electricMatcha, in: Capsule())
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }

                        // 4 bottle pills
                        VStack(spacing: 10) {
                            ForEach(Array(bottles.enumerated()), id: \.offset) { idx, bottle in
                                let isClash = clashCaught && bottle.2
                                HStack(spacing: 12) {
                                    GlossyBeautyTokenView(token: bottle.1, size: 34)
                                    Text("\(idx + 1). \(bottle.0)")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        .foregroundStyle(MirrieTheme.ink)
                                    Spacer()
                                    if isClash {
                                        Text(idx == 1 ? "Night 1" : "Night 2")
                                            .font(.system(.caption2, design: .rounded).weight(.heavy))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(MirrieTheme.sorbetRose, in: Capsule())
                                    } else {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(MirrieTheme.electricMatcha)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(
                                    isClash ? MirrieTheme.blush : MirrieTheme.surfaceRaised,
                                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(isClash ? MirrieTheme.sorbetRose : MirrieTheme.border, lineWidth: 2)
                                }
                                .offset(x: isClash ? shakeOffset : 0)
                            }
                        }

                        // Alert or pulsing prompt badge
                        if clashCaught {
                            HStack(spacing: 10) {
                                Text("⚡")
                                    .font(.title3)
                                Text("Clash Caught! Auto-split into Skin Cycling Nights")
                                    .font(.system(.caption, design: .rounded).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.sorbetRoseLip)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(MirrieTheme.blush, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(MirrieTheme.sorbetRose, lineWidth: 1.5))
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        } else {
                            HStack {
                                Spacer()
                                Text("👆 Tap SCAN to check ingredient safety")
                                    .font(.system(.caption, design: .rounded).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.electricMatchaLip)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(MirrieTheme.mintTint, in: Capsule())
                                Spacer()
                            }
                        }
                    }
                }

                // Glowing mint scanner beam sweep
                if isScanning {
                    GeometryReader { geo in
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [.clear, MirrieTheme.electricMatcha.opacity(0.65), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: 36)
                            .offset(y: beamProgress * (geo.size.height - 36))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .allowsHitTesting(false)
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            Spacer()

            if clashCaught {
                Button("BUILD MY GLOW CYCLE", action: onContinue)
                    .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.bottom, 16)
            } else {
                Button("SCAN INGREDIENTS") {
                    runScanAnimation()
                }
                .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, minHeight: 58))
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 16)
            }
        }
    }

    private func runScanAnimation() {
        guard !isScanning else { return }
        isScanning = true
        beamProgress = 0
        SoundAndHapticsEngine.shared.lockOn()
        withAnimation(.easeInOut(duration: 0.7)) {
            beamProgress = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.72) {
            isScanning = false
            withAnimation(MirrieTheme.Motion.bouncy) {
                clashCaught = true
            }
            SoundAndHapticsEngine.shared.celebrate()
            withAnimation(.default.repeatCount(3, autoreverses: true).speed(4)) {
                shakeOffset = 6
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                shakeOffset = 0
            }
        }
    }
}

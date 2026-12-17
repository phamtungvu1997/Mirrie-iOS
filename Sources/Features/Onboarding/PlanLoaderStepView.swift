import SwiftUI

/// Screen 05 — Personalized Cycle & Streak Commitment.
/// Visual preview of the auto-built 4-Night Glow Cycle Ring + 4 chunky 3D Streak Pledge pills (7, 14, 30 [Popular], 50 Days).
struct PlanLoaderStepView: View {
    @Binding var pledgeDays: Int
    let onContinue: () -> Void

    private let pledges: [(Int, String?)] = [
        (7, nil),
        (14, nil),
        (30, "POPULAR"),
        (50, nil)
    ]

    var body: some View {
        VStack(spacing: MirrieTheme.verticalRhythm) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Your 4-Night Glow Cycle")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(MirrieTheme.ink)
                Text("Zero active clashes. Built for steady barrier radiance.")
                    .font(.system(.subheadline, design: .default).weight(.medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Auto-built 4-Night Glow Cycle Ring card
            Tactile3DCard(cornerRadius: 26, padding: 18, showLip: true) {
                HStack(spacing: 16) {
                    ZStack {
                        SingleBeautyRing(progress: 0.98, color: MirrieTheme.electricMatcha, lineWidth: 10, size: 96)
                        GlossyBeautyTokenView(token: .flame, size: 48)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        cycleRow("Night 1", "Exfoliate (AHA 7%)", MirrieTheme.hydration)
                        cycleRow("Night 2", "Retinoid (0.5%)", MirrieTheme.flame)
                        cycleRow("Night 3–4", "Barrier Recovery", MirrieTheme.electricMatcha)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            // Streak Pledge Section
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Pick your Glow Streak pledge")
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(MirrieTheme.ink)
                    Spacer()
                    Text("🔥 \(pledgeDays) Days")
                        .font(.system(.caption, design: .rounded).weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(MirrieTheme.flame)
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(pledges, id: \.0) { days, badge in
                        let selected = pledgeDays == days
                        Button {
                            withAnimation(MirrieTheme.Motion.bouncy) { pledgeDays = days }
                        } label: {
                            VStack(spacing: 4) {
                                if let badge {
                                    Text(badge)
                                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                                        .foregroundStyle(selected ? MirrieTheme.flame : .white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(selected ? Color.white : MirrieTheme.gold, in: Capsule())
                                }
                                Text("\(days) Days")
                                    .font(.system(.headline, design: .rounded).weight(.heavy))
                                    .monospacedDigit()
                            }
                        }
                        .buttonStyle(
                            Tactile3DButtonStyle(
                                variant: selected ? .flame : .secondary,
                                cornerRadius: 20,
                                minHeight: 62
                            )
                        )
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)

            Spacer()

            Button("LOCK IN \(pledgeDays)-DAY PLEDGE", action: onContinue)
                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 16)
        }
    }

    private func cycleRow(_ night: String, _ detail: String, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(night)
                .font(.system(.caption, design: .rounded).weight(.heavy))
                .foregroundStyle(MirrieTheme.ink)
            Text("• " + detail)
                .font(.system(.caption, design: .default).weight(.medium))
                .foregroundStyle(MirrieTheme.inkSecondary)
                .lineLimit(1)
        }
    }
}

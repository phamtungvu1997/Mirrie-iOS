import SwiftUI

/// Step 3 — Live Clash Detection Demo (Mirrie's signature capability in calm Lovi styling).
struct AhaDemoStepView: View {
    @Binding var clashCaught: Bool
    let onContinue: () -> Void

    @State private var isFixed = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    PearlSpeechHeader(
                        question: isFixed
                            ? "All clear — your barrier stays calm."
                            : "We spotted a hidden clash in this saved clip.",
                        subtitle: isFixed
                            ? "Mirrie moved Glycolic Acid to Night 1 and kept Retinol on Night 2."
                            : "Layering 7% Glycolic Acid with 0.5% Retinol in the same evening can sting."
                    )

                    Tactile3DCard(cornerRadius: 24, padding: 18) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("Saved TikTok PM Routine")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                Spacer()
                                Text(isFixed ? "98% fit" : "1 clash")
                                    .font(.system(size: 12.5, weight: .semibold, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(isFixed ? MirrieTheme.sageFit : MirrieTheme.coralCaution)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(isFixed ? MirrieTheme.sageTint : MirrieTheme.coralTint, in: Capsule())
                            }

                            stepLine(
                                number: "1",
                                title: "Gentle Hydrating Cleanser",
                                note: "pH-balanced prep",
                                badge: "Safe",
                                badgeColor: MirrieTheme.sageFit,
                                badgeBg: MirrieTheme.sageTint
                            )

                            Divider().opacity(0.45)

                            stepLine(
                                number: "2",
                                title: "Glycolic Acid 7% Toning Solution",
                                note: isFixed ? "Moved to Night 1 · Exfoliation" : "Conflicts with Retinol on the same night",
                                badge: isFixed ? "Night 1" : "Clash",
                                badgeColor: isFixed ? MirrieTheme.iris : MirrieTheme.coralCaution,
                                badgeBg: isFixed ? MirrieTheme.irisTint : MirrieTheme.coralTint
                            )

                            Divider().opacity(0.45)

                            stepLine(
                                number: "3",
                                title: "Encapsulated Retinol 0.5%",
                                note: isFixed ? "Scheduled on Night 2 · Retinoid" : "High irritation risk after AHA",
                                badge: isFixed ? "Night 2" : "Clash",
                                badgeColor: isFixed ? MirrieTheme.iris : MirrieTheme.coralCaution,
                                badgeBg: isFixed ? MirrieTheme.irisTint : MirrieTheme.coralTint
                            )

                            Divider().opacity(0.45)

                            stepLine(
                                number: "4",
                                title: "Ceramide Barrier Cream",
                                note: "Seals hydration after 60s wait",
                                badge: "Safe",
                                badgeColor: MirrieTheme.sageFit,
                                badgeBg: MirrieTheme.sageTint
                            )
                        }
                    }

                    if !isFixed {
                        Button("Auto-Fix into 4-Night Cycle") {
                            SoundAndHapticsEngine.shared.tap(.complete)
                            withAnimation(MirrieTheme.Motion.bouncy) {
                                isFixed = true
                                clashCaught = true
                            }
                        }
                        .buttonStyle(Tactile3DButtonStyle(variant: .primary, cornerRadius: 22, minHeight: 52))
                    }
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }

            if isFixed {
                Button("Continue", action: onContinue)
                    .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.bottom, 24)
            } else {
                Button("Skip demo", action: onContinue)
                    .font(.system(size: 15, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .buttonStyle(.plain)
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.bottom, 20)
            }
        }
    }

    private func stepLine(
        number: String,
        title: String,
        note: String,
        badge: String,
        badgeColor: Color,
        badgeBg: Color
    ) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(MirrieTheme.mistInset)
                .frame(width: 30, height: 30)
                .overlay {
                    Text(number)
                        .font(.system(size: 13, weight: .semibold, design: .default))
                        .monospacedDigit()
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                Text(note)
                    .font(.system(size: 13, weight: .regular, design: .default))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            Spacer(minLength: 6)
            Text(badge)
                .font(.system(size: 12, weight: .medium, design: .default))
                .foregroundStyle(badgeColor)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(badgeBg, in: Capsule())
        }
    }
}

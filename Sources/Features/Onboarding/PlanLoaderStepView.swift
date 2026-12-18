import SwiftUI

/// Step 4 — Tactile "Slide to commit" onboarding pledge with smooth spring drag physics & haptic detent.
struct PlanLoaderStepView: View {
    @Binding var pledgeDays: Int
    let onContinue: () -> Void

    @State private var isCommitted = false
    @State private var confettiTrigger = 0

    private let pledgeOptions = [7, 14, 30]

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {
                        LuminousPearlView(mode: isCommitted ? .celebrating : .calm, size: 76)
                            .padding(.top, 12)

                        VStack(spacing: 8) {
                            Text("Let's commit to care\nabout yourself")
                                .font(.system(size: 28, weight: .medium, design: .default))
                                .foregroundStyle(MirrieTheme.ink)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("Choose a gentle cadence. Mirrie keeps every morning and evening simple, never overwhelming.")
                                .font(.system(size: 15, weight: .regular, design: .default))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 12)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        // Cadence selector pills
                        HStack(spacing: 10) {
                            ForEach(pledgeOptions, id: \.self) { days in
                                let selected = pledgeDays == days
                                Button {
                                    SoundAndHapticsEngine.shared.tap(.tick)
                                    withAnimation(MirrieTheme.Motion.snappy) { pledgeDays = days }
                                } label: {
                                    VStack(spacing: 2) {
                                        Text("\(days) days")
                                            .font(.system(size: 16, weight: .semibold, design: .default))
                                            .monospacedDigit()
                                            .foregroundStyle(selected ? MirrieTheme.iris : MirrieTheme.ink)
                                        Text(days == 30 ? "Recommended" : (days == 14 ? "Steady" : "Starter"))
                                            .font(.system(size: 12, weight: .regular, design: .default))
                                            .foregroundStyle(MirrieTheme.inkSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(selected ? MirrieTheme.irisTint : Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .strokeBorder(selected ? MirrieTheme.iris : Color.black.opacity(0.05), lineWidth: selected ? 1.5 : 0.75)
                                    }
                                    .shadow(color: MirrieTheme.cardShadow, radius: 10, y: 3)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        // Calm plan summary card
                        Tactile3DCard(cornerRadius: 22, padding: 18) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Your personalized plan is ready")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)

                                planRow(icon: "checkmark.circle.fill", color: MirrieTheme.iris, text: "Morning & Evening checklists tailored to your skin")
                                planRow(icon: "checkmark.circle.fill", color: MirrieTheme.sageFit, text: "Automatic 60+ active ingredient clash protection")
                                planRow(icon: "checkmark.circle.fill", color: MirrieTheme.roseBlush, text: "4-night skin cycling with gentle rest nights")
                            }
                        }
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.bottom, 24)
                }

                VStack(spacing: 10) {
                    SlideToCommitPill(
                        title: "Slide to commit",
                        completedTitle: "Committed to \(pledgeDays) days",
                        isCommitted: $isCommitted
                    ) {
                        confettiTrigger += 1
                        Task {
                            try? await Task.sleep(for: .milliseconds(550))
                            onContinue()
                        }
                    }
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 26)
            }

            CelebrationConfettiView(trigger: confettiTrigger)
        }
    }

    private func planRow(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(color)
            Text(text)
                .font(.system(size: 14.5, weight: .regular, design: .default))
                .foregroundStyle(MirrieTheme.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

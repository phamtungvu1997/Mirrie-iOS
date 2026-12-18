import StoreKit
import SwiftUI

/// Calm celebratory completion screen with subtle pastel confetti, 9:16 shareable receipt,
/// QR share sheet, and clean Done CTA.
struct CompletionView: View {
    @Environment(\.requestReview) private var requestReview
    let routine: RoutineRecord
    let xpEarned: Int
    let streakCount: Int
    let onDone: () -> Void

    @State private var confettiTrigger = 0
    @State private var showQRShare = false

    init(routine: RoutineRecord, xpEarned: Int = 60, streakCount: Int = 14, onDone: @escaping () -> Void) {
        self.routine = routine
        self.xpEarned = xpEarned
        self.streakCount = streakCount
        self.onDone = onDone
    }

    init(routine: RoutineRecord, streakAfter: Int, xpEarned: Int, onDone: @escaping () -> Void) {
        self.init(routine: routine, xpEarned: xpEarned, streakCount: streakAfter, onDone: onDone)
    }

    var body: some View {
        ZStack {
            MirrieTheme.cloudCanvas.ignoresSafeArea()

            MirrieTheme.ambientHeaderAura(isEvening: false)
                .frame(height: 220)
                .frame(maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        LuminousPearlView(mode: .celebrating, size: 74)
                            .padding(.top, 16)

                        VStack(spacing: 6) {
                            Text("Ritual complete")
                                .font(.system(size: 28, weight: .semibold, design: .default))
                                .foregroundStyle(MirrieTheme.ink)
                            Text("\(streakCount)-day rhythm · +\(xpEarned) points earned")
                                .font(.system(size: 15, weight: .regular, design: .default))
                                .monospacedDigit()
                                .foregroundStyle(MirrieTheme.inkSecondary)
                        }

                        // 9:16 Shareable Glow Receipt Preview
                        GlowScorecardView(
                            routineTitle: routine.title,
                            score: routine.harmonyScore,
                            streak: streakCount,
                            rings: routine.rings,
                            products: routine.orderedSteps.map(\.title)
                        )

                        // Share QR action
                        Button {
                            showQRShare = true
                        } label: {
                            Label("Share Routine QR Card", systemImage: "qrcode")
                                .font(.system(size: 15, weight: .medium, design: .default))
                                .foregroundStyle(MirrieTheme.iris)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(MirrieTheme.irisTint, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.bottom, 24)
                }

                Button("Done", action: onDone)
                    .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                    .accessibilityIdentifier("completion.done")
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.bottom, 26)
            }

            CelebrationConfettiView(trigger: confettiTrigger)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.scorecard")
        .sheet(isPresented: $showQRShare) {
            RoutineShareSheet(routine: routine)
        }
        .onAppear {
            confettiTrigger += 1
            SoundAndHapticsEngine.shared.tap(.complete)
            if !LaunchConfiguration.isRunningTests && streakCount >= 3 {
                requestReview()
            }
        }
    }
}

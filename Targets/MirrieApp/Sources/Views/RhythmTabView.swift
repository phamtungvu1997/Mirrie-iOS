import MirrieCore
import SwiftData
import SwiftUI

struct RhythmTabView: View {
    @Bindable var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CompletionStreak.recordedAt) private var streaks: [CompletionStreak]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                Text("Glow Rhythm & Barrier")
                    .font(PeachGlazeTypography.editorialHeadline(27))
                    .tracking(-0.4)
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

                // Monthly Consistency Glaze Bead Heatmap
                FrostedIridescentCard(cornerRadius: 26, padding: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("21-DAY GLAZE HEATMAP")
                                .font(PeachGlazeTypography.monoMetric(11, weight: .bold))
                                .foregroundStyle(PeachGlazePalette.softSpecularRose)
                            Spacer()
                            Text("\(streaks.count)d Streak")
                                .font(PeachGlazeTypography.monoMetric(13, weight: .bold))
                                .foregroundStyle(PeachGlazePalette.peachRoseGlaze)
                        }

                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(streaks) { day in
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                PeachGlazePalette.softSpecularRose.opacity(0.35 + day.completionRatio * 0.65),
                                                PeachGlazePalette.peachRoseGlaze.opacity(0.25 + day.completionRatio * 0.70),
                                                PeachGlazePalette.darkAubergine
                                            ],
                                            center: UnitPoint(x: 0.3, y: 0.25),
                                            startRadius: 2,
                                            endRadius: 20
                                        )
                                    )
                                    .frame(height: 32)
                                    .overlay(
                                        Circle().strokeBorder(PeachGlazePalette.softSpecularRose.opacity(0.35), lineWidth: 0.8)
                                    )
                            }
                        }
                    }
                }

                // 1-Tap Barrier Check-In
                FrostedIridescentCard(cornerRadius: 26, padding: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("5-SECOND BARRIER CHECK-IN")
                            .font(PeachGlazeTypography.monoMetric(11, weight: .bold))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        Text("How does your skin feel tonight?")
                            .font(PeachGlazeTypography.editorialTitle(20))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(BarrierFeeling.allCases) { feeling in
                                let selected = appState.lastBarrierFeeling == feeling
                                Button {
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                                        appState.logBarrierFeeling(feeling, in: modelContext)
                                    }
                                } label: {
                                    SculptedGlazePill(isSelected: selected) {
                                        Text(feeling.rawValue)
                                            .font(PeachGlazeTypography.controlLabel(13))
                                            .foregroundStyle(selected ? PeachGlazePalette.darkAubergine : PeachGlazePalette.pearlPrimaryInk)
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if appState.recoveryNightActive {
                            HStack(spacing: 10) {
                                Image(systemName: "shield.lefthalf.filled")
                                    .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                                Text("Recovery Night activated: tonight's strong active is swapped for Panthenol + Ceramides.")
                                    .font(PeachGlazeTypography.bodyCopy(12))
                                    .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                            }
                            .padding(12)
                            .background(PeachGlazePalette.glazeIridescentSafe.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 108)
        }
    }
}

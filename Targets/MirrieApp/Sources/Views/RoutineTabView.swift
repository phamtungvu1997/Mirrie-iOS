import MirrieCore
import SwiftData
import SwiftUI

struct RoutineTabView: View {
    @Bindable var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Routine.createdAt) private var routines: [Routine]

    private var activeRoutine: Routine? {
        routines.first(where: { $0.timeSlot == appState.selectedTimeSlot }) ?? routines.first
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                headerBar
                timeSlotSwitcher

                if let endsAt = appState.activeTimerEndsAt, let stepTitle = appState.activeTimerStepTitle, endsAt > Date() {
                    activeTimerBanner(stepTitle: stepTitle, endsAt: endsAt)
                }

                if let routine = activeRoutine {
                    routineSummaryCard(routine)
                    VStack(spacing: 12) {
                        ForEach(routine.sortedSteps) { step in
                            stepTile(step, routine: routine)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 108)
        }
    }

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(BrandConfig.appName.uppercased())
                    .font(PeachGlazeTypography.monoMetric(11, weight: .bold))
                    .tracking(1.6)
                    .foregroundStyle(PeachGlazePalette.softSpecularRose)
                Text(activeRoutine?.title ?? "PM Glass-Skin Cycle")
                    .font(PeachGlazeTypography.editorialHeadline(27))
                    .tracking(-0.4)
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
            }
            Spacer()
            Sculpted3DIconOrb(glyph: glyphForSlot(appState.selectedTimeSlot), size: 48)
        }
    }

    private var timeSlotSwitcher: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(RoutineTimeSlot.allCases) { slot in
                    let selected = appState.selectedTimeSlot == slot
                    Button {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.80)) {
                            appState.selectedTimeSlot = slot
                        }
                    } label: {
                        SculptedGlazePill(isSelected: selected) {
                            Text(slot.pillTitle)
                                .font(PeachGlazeTypography.controlLabel(13, weight: .semibold))
                                .foregroundStyle(selected ? PeachGlazePalette.darkAubergine : PeachGlazePalette.pearlPrimaryInk)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func routineSummaryCard(_ routine: Routine) -> some View {
        let total = max(routine.steps.count, 1)
        let done = routine.steps.filter(\.isCompleted).count
        let pct = Int((Double(done) / Double(total)) * 100)

        return FrostedIridescentCard(cornerRadius: 26, padding: 18) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(routine.isRecoveryOverride ? "RECOVERY NIGHT" : "CONFLICT-CHECKED")
                            .font(PeachGlazeTypography.monoMetric(10, weight: .bold))
                            .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                        if let creator = routine.creatorHandle {
                            Text("· \(creator)")
                                .font(PeachGlazeTypography.monoMetric(11))
                                .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                        }
                    }
                    Text("\(done) of \(total) steps glazed")
                        .font(PeachGlazeTypography.editorialTitle(20))
                        .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                    ProgressView(value: Double(done), total: Double(total))
                        .tint(PeachGlazePalette.peachRoseGlaze)
                }
                Spacer()
                Text("\(pct)%")
                    .font(PeachGlazeTypography.monoMetric(24, weight: .bold))
                    .foregroundStyle(PeachGlazePalette.softSpecularRose)
                    .monospacedDigit()
            }
        }
    }

    private func stepTile(_ step: RoutineStep, routine: Routine) -> some View {
        FrostedIridescentCard(cornerRadius: 24, padding: 16) {
            HStack(alignment: .top, spacing: 14) {
                Button {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.72)) {
                        step.isCompleted.toggle()
                        try? modelContext.save()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(step.isCompleted ? PeachGlazePalette.peachRoseGlaze : PeachGlazePalette.darkAubergine.opacity(0.75))
                            .frame(width: 34, height: 34)
                            .overlay(
                                Circle().strokeBorder(
                                    step.isCompleted ? PeachGlazePalette.softSpecularRose : PeachGlazePalette.softSpecularRose.opacity(0.35),
                                    lineWidth: 1.25
                                )
                            )
                        Image(systemName: step.isCompleted ? "checkmark" : "circle")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(step.isCompleted ? PeachGlazePalette.darkAubergine : PeachGlazePalette.plumSecondaryInk)
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(step.title)
                            .font(PeachGlazeTypography.controlLabel(16))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            .strikethrough(step.isCompleted, color: PeachGlazePalette.softSpecularRose)
                        Spacer()
                        if let conc = step.concentration {
                            Text(conc)
                                .font(PeachGlazeTypography.monoMetric(11, weight: .bold))
                                .foregroundStyle(PeachGlazePalette.softSpecularRose)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(PeachGlazePalette.peachRoseGlaze.opacity(0.18), in: Capsule())
                        }
                    }

                    Text(step.productName)
                        .font(PeachGlazeTypography.bodyCopy(13))
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)

                    HStack(spacing: 10) {
                        Label(step.dosage, systemImage: "drop.fill")
                            .font(PeachGlazeTypography.monoMetric(11))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)

                        if step.waitSeconds > 0 {
                            Button {
                                appState.startDynamicIslandTimer(
                                    for: step,
                                    routineTitle: routine.title,
                                    domainLabel: routine.domain.displayName
                                )
                            } label: {
                                Label("\(step.waitSeconds)s Timer", systemImage: "timer")
                                    .font(PeachGlazeTypography.monoMetric(11, weight: .semibold))
                                    .foregroundStyle(PeachGlazePalette.darkAubergine)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(PeachGlazePalette.peachRoseGlaze, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func activeTimerBanner(stepTitle: String, endsAt: Date) -> some View {
        FrostedIridescentCard(cornerRadius: 20, padding: 14) {
            HStack {
                Image(systemName: "timer")
                    .foregroundStyle(PeachGlazePalette.peachRoseGlaze)
                Text("Dynamic Island Active · \(stepTitle)")
                    .font(PeachGlazeTypography.controlLabel(13))
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                Spacer()
                Text(endsAt, style: .timer)
                    .font(PeachGlazeTypography.monoMetric(13, weight: .bold))
                    .foregroundStyle(PeachGlazePalette.softSpecularRose)
                    .monospacedDigit()
            }
        }
    }

    private func glyphForSlot(_ slot: RoutineTimeSlot) -> SculptedOrbGlyph {
        switch slot {
        case .am, .pm: return .droplet
        case .washDay: return .hairWave
        case .nailSession: return .nailDome
        }
    }
}

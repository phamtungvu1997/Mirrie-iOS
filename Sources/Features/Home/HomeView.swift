import SwiftData
import SwiftUI

/// Today Home Screen — Serene Lovi-caliber daily plan with Mirrie's routine intelligence.
struct HomeView: View {
    enum RoutineSegment: String, CaseIterable, Identifiable {
        case morning = "Morning"
        case evening = "Evening"
        case weekly = "Weekly"
        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var context
    @Environment(AppRouter.self) private var router
    @Query(sort: \RoutineRecord.createdAt) private var routines: [RoutineRecord]
    @Query private var profiles: [UserProfileRecord]

    @Namespace private var segmentNamespace
    @State private var selectedDayIndex = 3
    @State private var selectedSegment: RoutineSegment = .evening
    @State private var morningChecked = true
    @State private var eveningChecked = false
    @State private var importChecked = false
    @State private var selectedSkinMood: Int? = 3
    @State private var confettiTrigger = 0

    @State private var activeRoutine: RoutineRecord?
    @State private var startInTimerPreview = false

    private var profile: UserProfileRecord? { profiles.first }
    private var activeRoutines: [RoutineRecord] {
        routines.filter(\.isActive).sorted { $0.category.sortOrder < $1.category.sortOrder }
    }
    private var amRoutine: RoutineRecord? { activeRoutines.first(where: { $0.category == .am }) }
    private var pmRoutine: RoutineRecord? { activeRoutines.first(where: { $0.category == .pm }) }
    private var weeklyRoutine: RoutineRecord? {
        activeRoutines.first(where: { $0.category == .washDay || $0.category == .nailPrep })
    }

    private var featuredRoutine: RoutineRecord? {
        switch selectedSegment {
        case .morning: return amRoutine ?? pmRoutine
        case .evening: return pmRoutine ?? amRoutine
        case .weekly: return weeklyRoutine ?? pmRoutine
        }
    }

    private var isEveningAura: Bool { selectedSegment == .evening }

    var body: some View {
        ZStack(alignment: .top) {
            MirrieTheme.cloudCanvas.ignoresSafeArea()

            // Gentle sunrise / evening mist top ambient aura fading into #F7F7FA by 240pt
            MirrieTheme.ambientHeaderAura(isEvening: isEveningAura)
                .frame(height: 240)
                .ignoresSafeArea(edges: .top)
                .animation(.easeInOut(duration: 0.45), value: isEveningAura)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    // 1. Editorial Greeting + Soft Streak Button
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            (
                                Text(isEveningAura ? "Good Evening, " : "Good Morning, ")
                                    .font(.system(size: 27, weight: .medium, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                +
                                Text(isEveningAura ? "Sunshine" : "Glow")
                                    .font(.system(size: 27, weight: .regular, design: .default))
                                    .foregroundStyle(MirrieTheme.inkMutedPeriwinkle)
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                            Text("Cycle Night 2 · Retinoid · \(pmRoutine?.harmonyScore ?? 96)% harmony")
                                .font(.system(size: 13.5, weight: .regular, design: .default))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                        }

                        Spacer(minLength: 8)

                        Button {
                            SoundAndHapticsEngine.shared.tap(.pop)
                            router.isStreakVaultPresented = true
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "gift.fill")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(MirrieTheme.roseBlush)
                                Text("\(profile?.currentStreak ?? 14)")
                                    .font(.system(size: 14, weight: .semibold, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(MirrieTheme.ink)
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 40)
                            .background(Color.white, in: Capsule())
                            .overlay {
                                Capsule().strokeBorder(Color.black.opacity(0.05), lineWidth: 0.75)
                            }
                            .shadow(color: MirrieTheme.cardShadow, radius: 10, y: 3)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Streak calendar")
                        .accessibilityIdentifier("home.streakButton")
                    }
                    .padding(.top, 8)

                    // 2. Clean 7-Day Circular Strip (Day 1 .. Day 7)
                    SevenDayCycleStrip(selectedDayIndex: $selectedDayIndex)

                    // 3. Daily Plan Checklist
                    MirrieSectionLabel(title: "Daily Plan")

                    VStack(spacing: 10) {
                        DailyPlanChecklistRow(
                            title: amRoutine?.title ?? "Morning Routine",
                            subtitle: "\(amRoutine?.orderedSteps.count ?? 4) steps · Dewy SPF barrier prep",
                            isCompleted: morningChecked,
                            trailingSymbol: "sun.max.fill",
                            trailingTint: MirrieTheme.warmSunlight,
                            onToggle: {
                                togglePlanItem(&morningChecked)
                            },
                            onOpen: {
                                if let am = amRoutine { activeRoutine = am }
                            }
                        )

                        DailyPlanChecklistRow(
                            title: pmRoutine?.title ?? "Evening Routine",
                            subtitle: "\(pmRoutine?.orderedSteps.count ?? 5) steps · Retinoid night · Clash-free",
                            isCompleted: eveningChecked,
                            trailingSymbol: "moon.stars.fill",
                            trailingTint: MirrieTheme.iris,
                            accessibilityID: "home.startPM",
                            onToggle: {
                                togglePlanItem(&eveningChecked)
                            },
                            onOpen: {
                                if let pm = pmRoutine { activeRoutine = pm }
                            }
                        )

                        DailyPlanChecklistRow(
                            title: "Import a Saved Video",
                            subtitle: "Paste a TikTok, Reel, or Short to check clashes",
                            isCompleted: importChecked,
                            trailingSymbol: "arrow.down.doc.fill",
                            trailingTint: MirrieTheme.roseBlush,
                            onToggle: {
                                togglePlanItem(&importChecked)
                            },
                            onOpen: {
                                router.openImporter(prefill: nil)
                            }
                        )
                    }

                    // 4. Skin Diary Card
                    MirrieSectionLabel(title: "Skin Diary")

                    SkinDiaryCard(selectedMood: $selectedSkinMood)

                    // 5. Routine for you (Morning | Evening | Weekly)
                    MirrieSectionLabel(title: "Routine for you")

                    // Smooth spring segmented pill switcher
                    HStack(spacing: 4) {
                        ForEach(RoutineSegment.allCases) { seg in
                            let isSelected = selectedSegment == seg
                            Button {
                                SoundAndHapticsEngine.shared.tap(.tick)
                                withAnimation(MirrieTheme.Motion.snappy) {
                                    selectedSegment = seg
                                }
                            } label: {
                                Text(seg.rawValue)
                                    .font(.system(size: 14.5, weight: isSelected ? .semibold : .medium, design: .default))
                                    .foregroundStyle(isSelected ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 38)
                                    .background {
                                        if isSelected {
                                            Capsule(style: .continuous)
                                                .fill(Color.white)
                                                .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
                                                .matchedGeometryEffect(id: "routineSegment", in: segmentNamespace)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(4)
                    .background(MirrieTheme.mistInset, in: Capsule())

                    if let routine = featuredRoutine {
                        VStack(spacing: 12) {
                            ForEach(Array(routine.orderedSteps.prefix(3).enumerated()), id: \.element.id) { idx, step in
                                RoutineRecommendationCard(
                                    stepIndex: idx + 1,
                                    step: step,
                                    fitPercent: max(88, routine.harmonyScore - idx * 2),
                                    hasConflict: !routine.conflictTitles.isEmpty && idx == 1,
                                    onStart: {
                                        activeRoutine = routine
                                    }
                                )
                            }

                            Button("Start \(selectedSegment.rawValue) Guided Ritual") {
                                activeRoutine = routine
                            }
                            .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                            .padding(.top, 4)
                        }
                    }
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 150)
            }

            // Subtle celebration confetti burst overlay
            CelebrationConfettiView(trigger: confettiTrigger)
                .padding(.top, 180)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.dashboard")
        .fullScreenCover(item: $activeRoutine) { routine in
            RoutinePlayerView(routine: routine, startInTimerPreview: startInTimerPreview) {
                startInTimerPreview = false
                eveningChecked = true
                confettiTrigger += 1
            }
        }
        .fullScreenCover(isPresented: Bindable(router).isScorecardPreviewPresented) {
            if let pm = pmRoutine ?? activeRoutines.first {
                CompletionView(
                    routine: pm,
                    xpEarned: 60,
                    streakCount: profile?.currentStreak ?? 14
                ) {
                    router.isScorecardPreviewPresented = false
                }
            }
        }
        .onAppear {
            handlePendingLaunchTriggers()
        }
        .onChange(of: router.playNextRequested) { _, requested in
            if requested { handlePendingLaunchTriggers() }
        }
        .onChange(of: router.playTimerPreviewRequested) { _, requested in
            if requested { handlePendingLaunchTriggers() }
        }
    }

    private func togglePlanItem(_ binding: inout Bool) {
        SoundAndHapticsEngine.shared.tap(.pop)
        binding.toggle()
        if morningChecked && eveningChecked {
            confettiTrigger += 1
            SoundAndHapticsEngine.shared.tap(.complete)
        }
    }

    private func handlePendingLaunchTriggers() {
        if router.playTimerPreviewRequested {
            router.playTimerPreviewRequested = false
            startInTimerPreview = true
            activeRoutine = pmRoutine ?? activeRoutines.first
        } else if router.playNextRequested {
            router.playNextRequested = false
            startInTimerPreview = false
            activeRoutine = pmRoutine ?? activeRoutines.first
        }
    }
}

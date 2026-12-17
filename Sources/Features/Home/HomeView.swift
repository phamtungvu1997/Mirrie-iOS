import SwiftData
import SwiftUI

/// Screen 08 — Redesigned "Today" Dashboard (Clean, Scannable, Iconic).
struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppRouter.self) private var router
    @Query(sort: \RoutineRecord.createdAt) private var routines: [RoutineRecord]
    @Query private var profiles: [UserProfileRecord]

    @State private var selectedDayIndex = 3 // Thursday (Today)
    @State private var activeRoutine: RoutineRecord?
    @State private var startInTimerPreview = false
    @State private var chestClaimed = false

    private var profile: UserProfileRecord? { profiles.first }
    private var activeRoutines: [RoutineRecord] {
        routines.filter(\.isActive).sorted { $0.category.sortOrder < $1.category.sortOrder }
    }
    private var amRoutine: RoutineRecord? { activeRoutines.first(where: { $0.category == .am }) }
    private var pmRoutine: RoutineRecord? { activeRoutines.first(where: { $0.category == .pm }) }
    private var ritualRoutines: [RoutineRecord] {
        activeRoutines.filter { $0.category == .nailPrep || $0.category == .washDay }
    }

    private var heroRings: BeautyRings {
        if let pm = pmRoutine { return pm.rings }
        return BeautyRings(hydration: 0.90, activesBalance: 1.0, barrierSafety: 0.98)
    }

    private var heroScore: Int {
        pmRoutine?.harmonyScore ?? 96
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: MirrieTheme.verticalRhythm) {
                // 1. Top Sticky Glass HUD
                TopGlassHUD(
                    streak: profile?.currentStreak ?? 14,
                    shields: profile?.freezeShields ?? 2,
                    onTapAvatar: { router.isTouchpointsPresented = true },
                    onTapStreak: { router.isStreakVaultPresented = true },
                    onTapShields: { router.isStreakVaultPresented = true }
                )

                // 2. Interactive 7-Day Cycle Strip
                SevenDayCycleStrip(selectedDayIndex: $selectedDayIndex)

                // 3. Hero Card — Cal AI "Harmony Score & 3 Rings"
                HarmonyScoreHeroCard(
                    score: heroScore,
                    cycleSubtitle: "Cycle Night 2: Retinoid",
                    rings: heroRings
                )

                // 4. Today's Tactile Routine Stack
                VStack(alignment: .leading, spacing: 12) {
                    Text("Today's Rituals")
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(MirrieTheme.ink)

                    // AM Dewy SPF Prep — Collapsed completed pill
                    if let am = amRoutine {
                        Button {
                            activeRoutine = am
                        } label: {
                            HStack(spacing: 12) {
                                GlossyBeautyTokenView(token: .spfTube, size: 36)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(am.title)
                                        .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                        .foregroundStyle(MirrieTheme.ink)
                                    Text("\(am.orderedSteps.count) Steps • Morning Prep")
                                        .font(.system(.caption2, design: .default).weight(.medium))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }
                                Spacer()
                                Text("✓ Done • +30 XP")
                                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.electricMatchaLip)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(MirrieTheme.mintTint, in: Capsule())
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth))
                        }
                        .buttonStyle(.plain)
                    }

                    // PM Retinol & Barrier Sandwich — Lush expanded hero card
                    if let pm = pmRoutine {
                        Tactile3DCard(
                            cornerRadius: MirrieTheme.heroCardCorner,
                            padding: 18,
                            borderColor: MirrieTheme.border,
                            showLip: true
                        ) {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("TONIGHT'S HERO RITUAL")
                                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                                            .tracking(0.8)
                                            .foregroundStyle(MirrieTheme.sorbetRose)
                                        Text(pm.title)
                                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                                            .foregroundStyle(MirrieTheme.ink)
                                            .lineLimit(2)
                                    }
                                    Spacer()
                                    Text("PM DARK")
                                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(MirrieTheme.velvetObsidian, in: Capsule())
                                }

                                // Horizontal visual lineup of 4 miniature 3D product bottles
                                HStack(spacing: 10) {
                                    ForEach(Array(pm.orderedSteps.prefix(4).enumerated()), id: \.element.id) { idx, step in
                                        VStack(spacing: 4) {
                                            GlossyBeautyTokenView(
                                                token: GlossyBeautyToken.forStep(title: step.title),
                                                size: 42
                                            )
                                            Text("\(idx + 1)")
                                                .font(.system(size: 10, weight: .heavy, design: .rounded))
                                                .monospacedDigit()
                                                .foregroundStyle(MirrieTheme.inkSecondary)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(MirrieTheme.surfaceRaised, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                }

                                // Metadata tags
                                HStack(spacing: 8) {
                                    metaChip("\(pm.orderedSteps.count) Steps")
                                    metaChip("\(max(3, pm.estimatedMinutes))m")
                                    metaChip("Clash-Free ✓", tint: MirrieTheme.mintTint, fg: MirrieTheme.electricMatchaLip)
                                }

                                // Chunky 3D Matcha Start button
                                Button("▶ START PM ROUTINE") {
                                    startInTimerPreview = false
                                    activeRoutine = pm
                                }
                                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 56))
                                .accessibilityIdentifier("home.startPM")
                            }
                        }
                    }
                }

                // 5. Weekend Nail & Hair Rituals + 3-Day Streak Bonus Chest
                if !ritualRoutines.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Weekend Nail & Hair Rituals")
                            .font(.system(.headline, design: .rounded).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(ritualRoutines) { ritual in
                                    Button {
                                        startInTimerPreview = false
                                        activeRoutine = ritual
                                    } label: {
                                        VStack(alignment: .leading, spacing: 8) {
                                            GlossyBeautyTokenView(
                                                token: ritual.category == .nailPrep ? .nailBrush : .hairComb,
                                                size: 42
                                            )
                                            Text(ritual.title)
                                                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                                .foregroundStyle(MirrieTheme.ink)
                                                .lineLimit(2)
                                                .multilineTextAlignment(.leading)
                                            Text("\(ritual.orderedSteps.count) Steps • \(ritual.estimatedMinutes)m")
                                                .font(.system(.caption2, design: .rounded).weight(.bold))
                                                .foregroundStyle(MirrieTheme.inkSecondary)
                                        }
                                        .padding(14)
                                        .frame(width: 174, alignment: .leading)
                                        .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }

                BonusChestCard(claimed: chestClaimed) {
                    SoundAndHapticsEngine.shared.chestFanfare()
                    withAnimation(MirrieTheme.Motion.bouncy) {
                        chestClaimed = true
                        if let p = profile {
                            p.totalXP += 75
                            try? context.save()
                        }
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 8)
            .padding(.bottom, 112)
        }
        .background(MirrieTheme.background.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.dashboard")
        .fullScreenCover(item: $activeRoutine) { routine in
            RoutinePlayerView(
                routine: routine,
                initialPhase: startInTimerPreview ? .timer : (LaunchConfiguration.uiVerifyScreen == .player ? .playingStep : .lineup)
            )
        }
        .fullScreenCover(isPresented: Binding(
            get: { router.isScorecardPreviewPresented },
            set: { router.isScorecardPreviewPresented = $0 }
        )) {
            if let pm = pmRoutine ?? activeRoutines.first {
                CompletionView(
                    routine: pm,
                    streakAfter: (profile?.currentStreak ?? 14) + 1,
                    xpEarned: 50,
                    onDone: { router.isScorecardPreviewPresented = false }
                )
            }
        }
        .onAppear {
            handleLaunchRequests()
        }
        .onChange(of: router.playNextRequested) { _, requested in
            if requested { handleLaunchRequests() }
        }
        .onChange(of: router.playTimerPreviewRequested) { _, requested in
            if requested { handleLaunchRequests() }
        }
    }

    private func handleLaunchRequests() {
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

    private func metaChip(_ text: String, tint: Color = MirrieTheme.surfaceRaised, fg: Color = MirrieTheme.inkSecondary) -> some View {
        Text(text)
            .font(.system(.caption2, design: .rounded).weight(.heavy))
            .foregroundStyle(fg)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tint, in: Capsule())
    }
}

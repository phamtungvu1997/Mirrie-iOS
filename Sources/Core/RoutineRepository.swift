import Foundation
import SwiftData
import WidgetKit

/// Main-actor façade over SwiftData for saving analyses, completing routines and syncing widgets.
@MainActor
struct RoutineRepository {
    let context: ModelContext
    var streakEngine = StreakEngine()

    init(context: ModelContext, streakEngine: StreakEngine = StreakEngine()) {
        self.context = context
        self.streakEngine = streakEngine
    }

    func profile() -> UserProfileRecord {
        if let existing = try? context.fetch(FetchDescriptor<UserProfileRecord>()).first {
            return existing
        }
        let created = UserProfileRecord()
        context.insert(created)
        return created
    }

    func activeRoutines() -> [RoutineRecord] {
        let all = (try? context.fetch(FetchDescriptor<RoutineRecord>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []
        return all.filter(\.isActive).sorted { $0.category.sortOrder < $1.category.sortOrder }
    }

    @discardableResult
    func save(_ analysis: RoutineAnalysis, isDemo: Bool = false) -> RoutineRecord {
        let routine = RoutineRecord(
            title: analysis.title,
            category: analysis.category,
            platform: analysis.platform,
            sourceURL: analysis.sourceURL?.absoluteString,
            caption: analysis.caption,
            harmonyScore: analysis.harmonyScore,
            rings: analysis.rings,
            conflictIDs: analysis.conflicts.map(\.ruleID),
            conflictTitles: analysis.conflicts.map(\.title),
            isDemo: isDemo
        )
        context.insert(routine)
        for step in analysis.steps {
            let record = RoutineStepRecord(
                order: step.order,
                title: step.title,
                detail: step.detail,
                kind: step.kind,
                waitSeconds: step.waitSeconds,
                ingredientTags: step.ingredients.map(\.rawValue)
            )
            context.insert(record)
            record.routine = routine
        }

        let existingProducts = Set(((try? context.fetch(FetchDescriptor<VanityProductRecord>())) ?? []).map { $0.name.lowercased() })
        let existingShopping = Set(((try? context.fetch(FetchDescriptor<ShoppingItemRecord>())) ?? []).map { $0.name.lowercased() })
        for step in analysis.steps where step.kind.isProduct {
            let conflictTags = analysis.conflicts
                .filter { conflict in !Set(conflict.involved).isDisjoint(with: Set(step.ingredients)) }
                .map(\.title)
            if !existingProducts.contains(step.title.lowercased()) {
                context.insert(VanityProductRecord(
                    name: step.title,
                    kind: step.kind,
                    category: analysis.category,
                    ingredientTags: step.ingredients.map(\.rawValue),
                    conflictTags: conflictTags,
                    routineTitle: analysis.title
                ))
            }
            if !existingShopping.contains(step.title.lowercased()) {
                context.insert(ShoppingItemRecord(name: step.title, routineTitle: analysis.title, note: step.kind.title))
            }
        }
        try? context.save()
        return routine
    }

    /// Marks a routine complete, advances the Glow Streak and logs XP.
    @discardableResult
    func complete(_ routine: RoutineRecord, at date: Date = Date()) -> (state: StreakState, events: [StreakEvent]) {
        let profile = profile()
        let result = streakEngine.registerCompletion(profile.streakState, at: date)
        profile.streakState = result.state
        routine.lastCompletedAt = date
        routine.timesCompleted += 1
        context.insert(StreakLogRecord(day: streakEngine.startOfDay(date), kind: .completed, xp: StreakEngine.xpPerRoutine, routineTitle: routine.title))
        for event in result.events {
            if case .shieldsConsumed(let count) = event, count > 0 {
                for frozen in result.state.frozenDays.suffix(count) {
                    context.insert(StreakLogRecord(day: frozen, kind: .frozen, xp: 0, routineTitle: "Freeze Shield"))
                }
            }
        }
        try? context.save()
        publishWidgetSnapshot()
        return result
    }

    /// Called on launch: consumes shields / resets the streak for missed days.
    func reconcileStreak(now: Date = Date()) {
        let profile = profile()
        let result = streakEngine.reconcile(profile.streakState, now: now)
        guard result.state != profile.streakState else { return }
        profile.streakState = result.state
        try? context.save()
        publishWidgetSnapshot()
    }

    func claimDailyChest(now: Date = Date()) -> Int? {
        let profile = profile()
        if let last = profile.lastBonusChestDay, streakEngine.dayGap(from: last, to: now) <= 0 { return nil }
        let reward = 20 + (profile.currentStreak % 5) * 5
        profile.lastBonusChestDay = now
        profile.totalXP += reward
        context.insert(StreakLogRecord(day: streakEngine.startOfDay(now), kind: .bonus, xp: reward, routineTitle: "Daily Chest"))
        try? context.save()
        return reward
    }

    func dailyRings() -> (rings: BeautyRings, score: Int) {
        let routines = activeRoutines()
        guard !routines.isEmpty else { return (.empty, 0) }
        let rings = RingScoreCalculator.average(routines.map(\.rings))
        return (rings, RingScoreCalculator.harmonyScore(for: rings))
    }

    func publishWidgetSnapshot(now: Date = Date()) {
        let profile = profile()
        let (rings, score) = dailyRings()
        let next = activeRoutines().first { !$0.isCompleted(on: now) }
        let snapshot = WidgetSnapshot(
            streak: profile.currentStreak,
            freezeShields: profile.freezeShields,
            hydration: rings.hydration,
            actives: rings.activesBalance,
            barrier: rings.barrierSafety,
            harmonyScore: score,
            nextRoutineTitle: next?.title ?? "All done today ✨",
            completedToday: streakEngine.status(of: profile.streakState, now: now) == .completedToday,
            updatedAt: now
        )
        SharedAppGroupStore.saveSnapshot(snapshot)
        if !LaunchConfiguration.isRunningTests {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    /// Finishes onboarding: stores quiz answers and seeds a personalized starter plan.
    func completeOnboarding(answers: OnboardingAnswers, ahaAnalysis: RoutineAnalysis?, isPro: Bool) {
        let profile = profile()
        profile.skinType = answers.skinType
        profile.primaryGoal = answers.goal
        profile.routineSize = answers.routineSize
        profile.inspirationSource = answers.source
        profile.isPro = isPro
        profile.totalXP += ahaAnalysis?.glowXP ?? 0

        var plan: [DemoRoutine] = [DemoRoutines.vitaminCGlow, DemoRoutines.skinCycling]
        let goal = answers.goal.lowercased()
        if goal.contains("hair") { plan.append(DemoRoutines.hairGloss) }
        else if goal.contains("nail") { plan.append(DemoRoutines.nailPrep) }
        else if goal.contains("glass") { plan[0] = DemoRoutines.glassSkin }
        else { plan.append(DemoRoutines.barrierRepair) }
        for demo in plan { save(DemoRoutines.analysis(for: demo), isDemo: true) }

        profile.hasCompletedOnboarding = true
        try? context.save()
        publishWidgetSnapshot()
    }
}

struct OnboardingAnswers: Sendable, Equatable {
    var skinType: String = ""
    var goal: String = ""
    var routineSize: String = ""
    var source: String = ""
}

enum UIVerifyScreen: String, Sendable {
    case onboarding = "--ui-verify-onboarding"
    case paywall = "--ui-verify-paywall"
    case dashboard = "--ui-verify-dashboard"
    case scanner = "--ui-verify-scanner"
    case player = "--ui-verify-player"
    case scorecard = "--ui-verify-scorecard"
    case vanity = "--ui-verify-vanity"
}

enum LaunchConfiguration {
    static var uiVerifyScreen: UIVerifyScreen? {
        #if DEBUG
        let args = Set(ProcessInfo.processInfo.arguments)
        for screen in [
            UIVerifyScreen.paywall,
            .dashboard,
            .scanner,
            .player,
            .scorecard,
            .vanity,
            .onboarding
        ] {
            if args.contains(screen.rawValue) { return screen }
        }
        return nil
        #else
        return nil
        #endif
    }

    static var isAnyUIVerifyMode: Bool { uiVerifyScreen != nil }

    static var isUIVerifyDashboard: Bool {
        switch uiVerifyScreen {
        case .dashboard, .scanner, .player, .scorecard, .vanity:
            return true
        default:
            return false
        }
    }

    static var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    static var usesInMemoryStore: Bool { isAnyUIVerifyMode || isRunningTests }
}

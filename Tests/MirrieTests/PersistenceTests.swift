import AVFoundation
import Foundation
import SwiftData
import Testing
@testable import Mirrie

@Suite("SwiftData persistence", .serialized)
@MainActor
struct PersistenceTests {
    @Test("Saving an analysis persists ordered steps, vanity products and the restock list")
    func savesAnalysis() throws {
        let container = MirrieSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let repository = RoutineRepository(context: context)
        let analysis = SmartRoutineAnalyzer().analyze(text: DemoRoutines.ahaDemoCaption)
        repository.save(analysis)

        let routines = try context.fetch(FetchDescriptor<RoutineRecord>())
        #expect(routines.count == 1)
        let routine = try #require(routines.first)
        #expect(routine.orderedSteps.map(\.title) == analysis.steps.map(\.title))
        #expect(routine.orderedSteps.map(\.waitSeconds) == analysis.steps.map(\.waitSeconds))
        #expect(routine.conflictIDs == ["retinoid_aha_bha"])
        #expect(routine.harmonyScore == analysis.harmonyScore)
        #expect(routine.category == .pm)
        #expect(routine.orderedSteps[2].ingredients.contains(.retinoid))

        let products = try context.fetch(FetchDescriptor<VanityProductRecord>())
        #expect(products.count == 4)
        #expect(products.contains { $0.conflictTags.contains("Retinoid + AHA/BHA") })
        let shopping = try context.fetch(FetchDescriptor<ShoppingItemRecord>())
        #expect(shopping.count == analysis.shoppingList.count)
    }

    @Test("Deleting a routine cascades to its steps")
    func cascadeDelete() throws {
        let container = MirrieSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let routine = RoutineRepository(context: context).save(DemoRoutines.analysis(for: DemoRoutines.glassSkin))
        #expect(try context.fetch(FetchDescriptor<RoutineStepRecord>()).count == 6)
        context.delete(routine)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<RoutineRecord>()).isEmpty)
        #expect(try context.fetch(FetchDescriptor<RoutineStepRecord>()).isEmpty)
    }

    @Test("Completing a routine persists the Glow Streak, XP and a streak log")
    func completionPersists() throws {
        let container = MirrieSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let repository = RoutineRepository(context: context)
        let routine = repository.save(DemoRoutines.analysis(for: DemoRoutines.vitaminCGlow))
        let now = Date()
        let result = repository.complete(routine, at: now)
        #expect(result.state.current == 1)
        let profile = repository.profile()
        #expect(profile.currentStreak == 1)
        #expect(profile.totalXP == StreakEngine.xpPerRoutine)
        #expect(routine.isCompleted(on: now))
        #expect(routine.timesCompleted == 1)
        let logs = try context.fetch(FetchDescriptor<StreakLogRecord>())
        #expect(logs.count == 1)
        #expect(logs.first?.kind == .completed)
        #expect(repository.claimDailyChest(now: now) != nil)
        #expect(repository.claimDailyChest(now: now) == nil)
    }

    @Test("Profile streak state round-trips through SwiftData")
    func profileRoundTrip() throws {
        let container = MirrieSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let profile = RoutineRepository(context: context).profile()
        let state = StreakState(current: 9, longest: 30, lastActiveDay: Calendar.current.startOfDay(for: Date()), freezeShields: 2, frozenDays: [], totalXP: 900)
        profile.streakState = state
        try context.save()
        let fetched = try #require(try context.fetch(FetchDescriptor<UserProfileRecord>()).first)
        #expect(fetched.streakState == state)
    }

    @Test("--ui-verify-dashboard seed produces a rich dashboard")
    func uiVerifySeed() throws {
        let container = MirrieSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        DemoRoutines.seedDashboard(in: context)
        let repository = RoutineRepository(context: context)
        #expect(repository.activeRoutines().count == 6)
        let profile = repository.profile()
        #expect(profile.hasCompletedOnboarding)
        #expect(profile.currentStreak == 12)
        #expect(profile.freezeShields == 2)
        let daily = repository.dailyRings()
        #expect(daily.score >= 75)
        #expect(try context.fetch(FetchDescriptor<StreakLogRecord>()).count > 20)
        #expect(SharedAppGroupStore.loadSnapshot()?.streak == 12)
    }

    @Test("Onboarding completion seeds a personalized plan")
    func onboardingSeed() throws {
        let container = MirrieSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let repository = RoutineRepository(context: context)
        let aha = SmartRoutineAnalyzer().analyze(text: DemoRoutines.ahaDemoCaption)
        repository.completeOnboarding(answers: OnboardingAnswers(skinType: "Combination", goal: "Strong nails", routineSize: "4–6 steps", source: "TikTok"), ahaAnalysis: aha, isPro: false)
        let profile = repository.profile()
        #expect(profile.hasCompletedOnboarding)
        #expect(profile.totalXP == 25)
        let categories = Set(repository.activeRoutines().map(\.category))
        #expect(categories.contains(.nailPrep))
        #expect(categories.contains(.am))
    }
}

@Suite("Shared App Group store & deep links", .serialized)
struct SharedStoreTests {
    @Test("mirrie://import deep link round-trips URL, caption and id")
    func deepLinkRoundTrip() throws {
        let item = PendingImport(urlString: "https://www.tiktok.com/@glow/video/1", text: "AM routine 1. cleanser 2. SPF", source: "test")
        let url = try #require(SharedAppGroupStore.importDeepLink(for: item))
        #expect(url.scheme == "mirrie")
        #expect(url.host == "import")
        let parsed = try #require(SharedAppGroupStore.parseImportDeepLink(url))
        #expect(parsed.id == item.id)
        #expect(parsed.urlString == item.urlString)
        #expect(parsed.text == item.text)
        #expect(SharedAppGroupStore.parseImportDeepLink(URL(string: "mirrie://play-next")!) == nil)
    }

    @Test("Pending imports queue works with the UserDefaults fallback")
    func pendingQueue() {
        SharedAppGroupStore.clearPendingImports()
        let item = PendingImport(urlString: "https://www.instagram.com/reel/abc/", text: "", source: "test")
        SharedAppGroupStore.enqueue(item)
        SharedAppGroupStore.enqueue(item)
        #expect(SharedAppGroupStore.pendingImports().count == 1)
        #expect(SharedAppGroupStore.pendingImports().first?.importText == "https://www.instagram.com/reel/abc/")
        SharedAppGroupStore.removePending(id: item.id)
        #expect(SharedAppGroupStore.pendingImports().isEmpty)
    }

    @Test("Widget snapshot persists")
    func widgetSnapshot() {
        var snapshot = WidgetSnapshot.placeholder
        snapshot.streak = 42
        SharedAppGroupStore.saveSnapshot(snapshot)
        #expect(SharedAppGroupStore.loadSnapshot()?.streak == 42)
    }
}

@Suite("Procedural sound synthesis")
@MainActor
struct SoundSynthesisTests {
    @Test("Every sound renders a non-silent, non-clipping buffer")
    func rendersBuffers() throws {
        let format = try #require(AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1))
        for sound in [MirrieSound.pop, .select, .lockOn, .tick, .complete, .fanfare] {
            let buffer = try #require(SoundAndHapticsEngine.render(SoundAndHapticsEngine.notes(for: sound), format: format))
            #expect(buffer.frameLength > 0)
            let samples = UnsafeBufferPointer(start: buffer.floatChannelData?[0], count: Int(buffer.frameLength))
            let peak = samples.map { abs($0) }.max() ?? 0
            #expect(peak > 0.01)
            #expect(peak <= 0.95)
        }
    }
}

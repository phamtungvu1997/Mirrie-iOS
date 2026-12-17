import Foundation
import Testing
@testable import Mirrie

@Suite("StreakEngine")
struct StreakEngineTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }()

    var engine: StreakEngine { StreakEngine(calendar: calendar) }

    func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: minute)) ?? Date()
    }

    @Test("First completion starts a streak and awards XP")
    func firstCompletion() {
        let (state, events) = engine.registerCompletion(StreakState(), at: date(2026, 12, 1))
        #expect(state.current == 1)
        #expect(state.longest == 1)
        #expect(state.totalXP == StreakEngine.xpPerRoutine)
        #expect(events.contains(.started))
    }

    @Test("23:59 then 00:01 counts as two consecutive days")
    func midnightBoundary() {
        let (s1, _) = engine.registerCompletion(StreakState(), at: date(2026, 12, 1, 23, 59))
        let (s2, events) = engine.registerCompletion(s1, at: date(2026, 12, 2, 0, 1))
        #expect(s2.current == 2)
        #expect(events.contains(.extended(2)))
    }

    @Test("Two routines on the same day don't double count the streak")
    func sameDay() {
        let (s1, _) = engine.registerCompletion(StreakState(), at: date(2026, 12, 1, 8))
        let (s2, events) = engine.registerCompletion(s1, at: date(2026, 12, 1, 21))
        #expect(s2.current == 1)
        #expect(s2.totalXP == StreakEngine.xpPerRoutine * 2)
        #expect(events.contains(.alreadyCompletedToday))
    }

    @Test("Daylight-saving change still counts as exactly one day")
    func daylightSaving() {
        // Europe/Berlin springs forward on 29 March 2026.
        #expect(engine.dayGap(from: date(2026, 3, 28, 22), to: date(2026, 3, 29, 22)) == 1)
        let (s1, _) = engine.registerCompletion(StreakState(), at: date(2026, 3, 28, 22))
        let (s2, _) = engine.registerCompletion(s1, at: date(2026, 3, 29, 22))
        #expect(s2.current == 2)
    }

    @Test("A missed day consumes one Freeze Shield and keeps the streak")
    func shieldConsumption() {
        var state = StreakState()
        state.freezeShields = 1
        (state, _) = engine.registerCompletion(state, at: date(2026, 12, 1))
        let (after, events) = engine.registerCompletion(state, at: date(2026, 12, 3))
        #expect(after.current == 2)
        #expect(after.freezeShields == 0)
        #expect(events.contains(.shieldsConsumed(1)))
        #expect(after.frozenDays.contains(calendar.startOfDay(for: date(2026, 12, 2))))
    }

    @Test("Missing more days than shields resets the streak")
    func streakReset() {
        let state = StreakState(current: 5, longest: 9, lastActiveDay: calendar.startOfDay(for: date(2026, 12, 1)), freezeShields: 1, frozenDays: [], totalXP: 0)
        let (after, events) = engine.registerCompletion(state, at: date(2026, 12, 4))
        #expect(events.contains(.streakReset(previous: 5)))
        #expect(events.contains(.started))
        #expect(after.current == 1)
        #expect(after.longest == 9)
        #expect(after.freezeShields == 1)
    }

    @Test("Reconcile on launch protects with shields without a completion")
    func reconcileProtects() {
        let state = StreakState(current: 4, longest: 4, lastActiveDay: calendar.startOfDay(for: date(2026, 12, 1)), freezeShields: 2, frozenDays: [], totalXP: 0)
        let (after, events) = engine.reconcile(state, now: date(2026, 12, 4, 9))
        #expect(events == [.shieldsConsumed(2)])
        #expect(after.current == 4)
        #expect(after.freezeShields == 0)
        #expect(engine.status(of: after, now: date(2026, 12, 4, 9)) == .atRisk)
    }

    @Test("Earns a shield every 7 days and hits milestones, capped at max")
    func shieldEarningAndMilestones() {
        var state = StreakState()
        state.freezeShields = 0
        var allEvents: [StreakEvent] = []
        for day in 1...14 {
            let result = engine.registerCompletion(state, at: date(2026, 11, day))
            state = result.state
            allEvents += result.events
        }
        #expect(state.current == 14)
        #expect(state.freezeShields == 2)
        #expect(allEvents.contains(.milestone(3)))
        #expect(allEvents.contains(.milestone(7)))
        #expect(allEvents.contains(.milestone(14)))

        var full = StreakState(current: 6, longest: 6, lastActiveDay: calendar.startOfDay(for: date(2026, 12, 6)), freezeShields: StreakEngine.maxShields, frozenDays: [], totalXP: 0)
        full = engine.registerCompletion(full, at: date(2026, 12, 7)).state
        #expect(full.freezeShields == StreakEngine.maxShields)
    }

    @Test("Status reports completed, at risk, protected and broken")
    func status() {
        let state = StreakState(current: 3, longest: 3, lastActiveDay: calendar.startOfDay(for: date(2026, 12, 10)), freezeShields: 1, frozenDays: [], totalXP: 0)
        #expect(engine.status(of: state, now: date(2026, 12, 10, 20)) == .completedToday)
        #expect(engine.status(of: state, now: date(2026, 12, 11)) == .atRisk)
        #expect(engine.status(of: state, now: date(2026, 12, 12)) == .protectedByShields(1))
        #expect(engine.status(of: state, now: date(2026, 12, 14)) == .broken)
        #expect(engine.status(of: StreakState(), now: date(2026, 12, 14)) == .none)
    }

    @Test("Buying a Freeze Shield costs XP and respects the cap")
    func buyShield() {
        let rich = StreakState(current: 1, longest: 1, lastActiveDay: nil, freezeShields: 0, frozenDays: [], totalXP: 250)
        let bought = engine.buyShield(rich)
        #expect(bought?.freezeShields == 1)
        #expect(bought?.totalXP == 50)
        #expect(engine.buyShield(StreakState(totalXP: 10)) == nil)
        #expect(engine.nextMilestone(after: 7) == 14)
    }
}

@Suite("Beauty Rings & Harmony Score")
struct RingScoreTests {
    let analyzer = SmartRoutineAnalyzer()

    @Test("Harmony score is the weighted 0–100 blend of the three rings")
    func weighting() {
        #expect(RingScoreCalculator.harmonyScore(for: BeautyRings(hydration: 1, activesBalance: 1, barrierSafety: 1)) == 100)
        #expect(RingScoreCalculator.harmonyScore(for: BeautyRings(hydration: 0, activesBalance: 0, barrierSafety: 0)) == 0)
        #expect(RingScoreCalculator.harmonyScore(for: BeautyRings(hydration: 0.5, activesBalance: 0.5, barrierSafety: 0.5)) == 50)
        #expect(RingScoreCalculator.harmonyScore(for: BeautyRings(hydration: 1, activesBalance: 0, barrierSafety: 0)) == 30)
        #expect(RingScoreCalculator.harmonyScore(for: BeautyRings(hydration: 0, activesBalance: 0, barrierSafety: 1)) == 40)
    }

    @Test("A clean viral routine scores high; a clashing one scores lower")
    func cleanVersusClashing() {
        let clean = DemoRoutines.analysis(for: DemoRoutines.glassSkin)
        let clash = analyzer.analyze(text: DemoRoutines.ahaDemoCaption)
        #expect(clean.harmonyScore >= 80)
        #expect(clash.harmonyScore < clean.harmonyScore)
        #expect(clash.rings.barrierSafety < clean.rings.barrierSafety)
        for rings in [clean.rings, clash.rings] {
            for value in [rings.hydration, rings.activesBalance, rings.barrierSafety] {
                #expect((0...1).contains(value))
            }
        }
    }

    @Test("Stacked high-severity issues tank Barrier Safety")
    func barrierTanks() {
        let result = analyzer.analyze(text: "Damaged peeling nails 1. heavy buff with e-file 2. acetone soak 15 min 3. gel color")
        #expect(result.conflicts.filter { $0.severity == .high }.count >= 2)
        #expect(result.rings.barrierSafety < 0.6)
        #expect(result.harmonyScore < 70)
    }

    @Test("Hydrating steps raise the Hydration ring; drying agents lower it")
    func hydrationRing() {
        let hydrating = analyzer.analyze(text: "Night routine 1. hyaluronic acid serum 2. ceramide cream 3. squalane oil")
        let drying = analyzer.analyze(text: "Night routine 1. clarifying cleanser with alcohol denat 2. benzoyl peroxide gel")
        #expect(hydrating.rings.hydration > drying.rings.hydration)
    }

    @Test("Daily rings average across routines")
    func averaging() {
        let avg = RingScoreCalculator.average([
            BeautyRings(hydration: 1, activesBalance: 0.5, barrierSafety: 0),
            BeautyRings(hydration: 0, activesBalance: 0.5, barrierSafety: 1)
        ])
        #expect(avg == BeautyRings(hydration: 0.5, activesBalance: 0.5, barrierSafety: 0.5))
        #expect(RingScoreCalculator.average([]) == .empty)
    }
}

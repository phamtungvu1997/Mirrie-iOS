import Foundation

/// Persistable streak state (mirrored into UserProfileRecord).
struct StreakState: Codable, Equatable, Sendable {
    var current: Int = 0
    var longest: Int = 0
    var lastActiveDay: Date? = nil
    var freezeShields: Int = 1
    var frozenDays: [Date] = []
    var totalXP: Int = 0
}

enum StreakEvent: Equatable, Sendable {
    case started
    case extended(Int)
    case alreadyCompletedToday
    case shieldsConsumed(Int)
    case streakReset(previous: Int)
    case shieldEarned
    case milestone(Int)
}

enum StreakStatus: Equatable, Sendable {
    case none
    case completedToday
    case atRisk
    case protectedByShields(Int)
    case broken
}

/// Glow Streak math: calendar-day boundaries (DST & timezone safe), Rest-Day Freeze Shields,
/// milestone chests and XP.
struct StreakEngine: Sendable {
    static let maxShields = 3
    static let xpPerRoutine = 50
    static let milestones: [Int] = [3, 7, 14, 30, 50, 100, 180, 365]

    var calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func startOfDay(_ date: Date) -> Date { calendar.startOfDay(for: date) }

    /// Whole calendar days between two instants (0 = same day, 1 = yesterday → today).
    func dayGap(from: Date, to: Date) -> Int {
        calendar.dateComponents([.day], from: startOfDay(from), to: startOfDay(to)).day ?? 0
    }

    /// Applies missed days: consumes Freeze Shields if there are enough, otherwise resets the streak.
    func reconcile(_ state: StreakState, now: Date) -> (state: StreakState, events: [StreakEvent]) {
        var s = state
        guard let last = s.lastActiveDay, s.current > 0 else { return (s, []) }
        let gap = dayGap(from: last, to: now)
        guard gap > 1 else { return (s, []) }
        let missed = gap - 1
        if s.freezeShields >= missed {
            s.freezeShields -= missed
            let base = startOfDay(last)
            for offset in 1...missed {
                if let day = calendar.date(byAdding: .day, value: offset, to: base) {
                    s.frozenDays.append(day)
                }
            }
            s.lastActiveDay = calendar.date(byAdding: .day, value: missed, to: base)
            return (s, [.shieldsConsumed(missed)])
        }
        let previous = s.current
        s.current = 0
        return (s, [.streakReset(previous: previous)])
    }

    /// Registers a finished routine at the given instant.
    func registerCompletion(_ state: StreakState, at date: Date, xp: Int = StreakEngine.xpPerRoutine) -> (state: StreakState, events: [StreakEvent]) {
        var (s, events) = reconcile(state, now: date)
        let today = startOfDay(date)
        s.totalXP += xp

        if let last = s.lastActiveDay, s.current > 0, dayGap(from: last, to: today) <= 0 {
            events.append(.alreadyCompletedToday)
            return (s, events)
        }

        if s.current == 0 {
            s.current = 1
            events.append(.started)
        } else {
            s.current += 1
            events.append(.extended(s.current))
        }
        s.lastActiveDay = today
        s.longest = max(s.longest, s.current)

        if s.current % 7 == 0 && s.freezeShields < Self.maxShields {
            s.freezeShields += 1
            events.append(.shieldEarned)
        }
        if Self.milestones.contains(s.current) {
            events.append(.milestone(s.current))
        }
        return (s, events)
    }

    func status(of state: StreakState, now: Date) -> StreakStatus {
        guard state.current > 0, let last = state.lastActiveDay else { return .none }
        let gap = dayGap(from: last, to: now)
        switch gap {
        case ...0: return .completedToday
        case 1: return .atRisk
        default:
            let missed = gap - 1
            return state.freezeShields >= missed ? .protectedByShields(missed) : .broken
        }
    }

    /// Next milestone strictly above the current streak (for the chest progress bar).
    func nextMilestone(after current: Int) -> Int {
        Self.milestones.first { $0 > current } ?? (current + 100)
    }

    /// Buy a Freeze Shield with XP.
    func buyShield(_ state: StreakState, cost: Int = 200) -> StreakState? {
        guard state.totalXP >= cost, state.freezeShields < Self.maxShields else { return nil }
        var s = state
        s.totalXP -= cost
        s.freezeShields += 1
        return s
    }
}

/// Cal AI-style "macro" math for the three Beauty Rings and the 0–100 Routine Harmony Score.
enum RingScoreCalculator {
    static func rings(families: Set<IngredientFamily>, kinds: Set<StepKind>, conflicts: [RoutineConflict], category: RoutineCategory) -> BeautyRings {
        let hydratingKinds: Set<StepKind> = [.toner, .essence, .moisturizer, .mask, .hairMask, .conditioner, .faceOil, .hairOil, .nailOil]
        let hydratingFamilies = families.filter(\.isHydrating).count
        let dryingFamilies = families.filter(\.isDrying).count
        let hydratingSteps = kinds.intersection(hydratingKinds).count
        let hydration = clamp(0.3 + 0.12 * Double(hydratingFamilies) + 0.1 * Double(hydratingSteps) - 0.12 * Double(dryingFamilies))

        let actives = families.filter(\.isSkinActive).count
        var activesBase: Double
        if category.isSkin {
            switch actives {
            case 0: activesBase = 0.72
            case 1: activesBase = 0.95
            case 2: activesBase = 0.8
            case 3: activesBase = 0.55
            default: activesBase = 0.3
            }
        } else {
            activesBase = 0.85
        }
        for conflict in conflicts {
            switch conflict.severity {
            case .high: activesBase -= 0.15
            case .caution: activesBase -= 0.08
            case .info: activesBase -= 0.02
            }
        }
        let activesBalance = clamp(activesBase)

        var barrier = 1.0
        for conflict in conflicts {
            switch conflict.severity {
            case .high: barrier -= 0.22
            case .caution: barrier -= 0.1
            case .info: barrier -= 0.03
            }
        }
        if families.contains(where: \.isBarrierSupport) { barrier += 0.06 }
        let barrierSafety = clamp(barrier)

        return BeautyRings(hydration: hydration, activesBalance: activesBalance, barrierSafety: barrierSafety)
    }

    static func harmonyScore(for rings: BeautyRings) -> Int {
        let weighted = 0.3 * rings.hydration + 0.3 * rings.activesBalance + 0.4 * rings.barrierSafety
        return max(0, min(100, Int((weighted * 100).rounded())))
    }

    /// Averages several routines into the dashboard's daily rings.
    static func average(_ all: [BeautyRings]) -> BeautyRings {
        guard !all.isEmpty else { return .empty }
        let n = Double(all.count)
        return BeautyRings(
            hydration: all.map(\.hydration).reduce(0, +) / n,
            activesBalance: all.map(\.activesBalance).reduce(0, +) / n,
            barrierSafety: all.map(\.barrierSafety).reduce(0, +) / n
        )
    }

    private static func clamp(_ value: Double) -> Double { max(0.05, min(1, value)) }
}

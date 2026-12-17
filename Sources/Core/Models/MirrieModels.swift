import Foundation
import SwiftData

@Model
final class RoutineRecord {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var categoryRaw: String = RoutineCategory.am.rawValue
    var platformRaw: String = SocialPlatform.caption.rawValue
    var sourceURL: String?
    var caption: String = ""
    var createdAt: Date = Date()
    var harmonyScore: Int = 0
    var hydration: Double = 0
    var activesBalance: Double = 0
    var barrierSafety: Double = 0
    var conflictIDs: [String] = []
    var conflictTitles: [String] = []
    var isDemo: Bool = false
    var isActive: Bool = true
    var lastCompletedAt: Date?
    var timesCompleted: Int = 0
    @Relationship(deleteRule: .cascade, inverse: \RoutineStepRecord.routine)
    var steps: [RoutineStepRecord] = []

    init(
        id: UUID = UUID(),
        title: String,
        category: RoutineCategory,
        platform: SocialPlatform,
        sourceURL: String? = nil,
        caption: String = "",
        harmonyScore: Int,
        rings: BeautyRings,
        conflictIDs: [String] = [],
        conflictTitles: [String] = [],
        isDemo: Bool = false
    ) {
        self.id = id
        self.title = title
        self.categoryRaw = category.rawValue
        self.platformRaw = platform.rawValue
        self.sourceURL = sourceURL
        self.caption = caption
        self.createdAt = Date()
        self.harmonyScore = harmonyScore
        self.hydration = rings.hydration
        self.activesBalance = rings.activesBalance
        self.barrierSafety = rings.barrierSafety
        self.conflictIDs = conflictIDs
        self.conflictTitles = conflictTitles
        self.isDemo = isDemo
        self.isActive = true
    }

    var category: RoutineCategory { RoutineCategory(rawValue: categoryRaw) ?? .am }
    var platform: SocialPlatform { SocialPlatform(rawValue: platformRaw) ?? .caption }
    var rings: BeautyRings { BeautyRings(hydration: hydration, activesBalance: activesBalance, barrierSafety: barrierSafety) }
    var orderedSteps: [RoutineStepRecord] { steps.sorted { $0.order < $1.order } }
    var estimatedMinutes: Int { max(1, (steps.reduce(0) { $0 + $1.waitSeconds } + steps.count * 45) / 60) }

    func isCompleted(on day: Date, calendar: Calendar = .current) -> Bool {
        guard let last = lastCompletedAt else { return false }
        return calendar.isDate(last, inSameDayAs: day)
    }
}

@Model
final class RoutineStepRecord {
    @Attribute(.unique) var id: UUID = UUID()
    var order: Int = 0
    var title: String = ""
    var detail: String = ""
    var kindRaw: String = StepKind.other.rawValue
    var waitSeconds: Int = 0
    var ingredientTags: [String] = []
    var routine: RoutineRecord?

    init(order: Int, title: String, detail: String, kind: StepKind, waitSeconds: Int, ingredientTags: [String]) {
        self.id = UUID()
        self.order = order
        self.title = title
        self.detail = detail
        self.kindRaw = kind.rawValue
        self.waitSeconds = waitSeconds
        self.ingredientTags = ingredientTags
    }

    var kind: StepKind { StepKind(rawValue: kindRaw) ?? .other }
    var ingredients: [IngredientFamily] { ingredientTags.compactMap(IngredientFamily.init(rawValue:)) }
}

@Model
final class VanityProductRecord {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String = ""
    var kindRaw: String = StepKind.other.rawValue
    var categoryRaw: String = RoutineCategory.am.rawValue
    var ingredientTags: [String] = []
    var conflictTags: [String] = []
    var routineTitle: String = ""
    var addedAt: Date = Date()
    var isActive: Bool = true

    init(name: String, kind: StepKind, category: RoutineCategory, ingredientTags: [String], conflictTags: [String], routineTitle: String) {
        self.id = UUID()
        self.name = name
        self.kindRaw = kind.rawValue
        self.categoryRaw = category.rawValue
        self.ingredientTags = ingredientTags
        self.conflictTags = conflictTags
        self.routineTitle = routineTitle
        self.addedAt = Date()
        self.isActive = true
    }

    var kind: StepKind { StepKind(rawValue: kindRaw) ?? .other }
    var category: RoutineCategory { RoutineCategory(rawValue: categoryRaw) ?? .am }
}

@Model
final class ShoppingItemRecord {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String = ""
    var routineTitle: String = ""
    var note: String = ""
    var isChecked: Bool = false
    var isRestock: Bool = false
    var createdAt: Date = Date()

    init(name: String, routineTitle: String, note: String = "", isRestock: Bool = false) {
        self.id = UUID()
        self.name = name
        self.routineTitle = routineTitle
        self.note = note
        self.isRestock = isRestock
        self.isChecked = false
        self.createdAt = Date()
    }
}

@Model
final class StreakLogRecord {
    @Attribute(.unique) var id: UUID = UUID()
    var day: Date = Date()
    var kindRaw: String = "completed"
    var xp: Int = 0
    var routineTitle: String = ""

    enum Kind: String, Sendable { case completed, frozen, bonus }

    init(day: Date, kind: Kind, xp: Int, routineTitle: String) {
        self.id = UUID()
        self.day = day
        self.kindRaw = kind.rawValue
        self.xp = xp
        self.routineTitle = routineTitle
    }

    var kind: Kind { Kind(rawValue: kindRaw) ?? .completed }
}

@Model
final class UserProfileRecord {
    @Attribute(.unique) var id: UUID = UUID()
    var createdAt: Date = Date()
    var skinType: String = ""
    var primaryGoal: String = ""
    var routineSize: String = ""
    var inspirationSource: String = ""
    var hasCompletedOnboarding: Bool = false
    var isPro: Bool = false
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastActiveDay: Date?
    var freezeShields: Int = 1
    var frozenDays: [Date] = []
    var totalXP: Int = 0
    var lastBonusChestDay: Date?

    init() {
        self.id = UUID()
        self.createdAt = Date()
    }

    var streakState: StreakState {
        get {
            StreakState(current: currentStreak, longest: longestStreak, lastActiveDay: lastActiveDay, freezeShields: freezeShields, frozenDays: frozenDays, totalXP: totalXP)
        }
        set {
            currentStreak = newValue.current
            longestStreak = newValue.longest
            lastActiveDay = newValue.lastActiveDay
            freezeShields = newValue.freezeShields
            frozenDays = newValue.frozenDays
            totalXP = newValue.totalXP
        }
    }
}

enum MirrieSchema {
    static var models: [any PersistentModel.Type] {
        [RoutineRecord.self, RoutineStepRecord.self, VanityProductRecord.self, ShoppingItemRecord.self, StreakLogRecord.self, UserProfileRecord.self]
    }

    @MainActor
    static func makeContainer(inMemory: Bool) -> ModelContainer {
        let schema = Schema(models)
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            // swiftlint:disable:next force_try
            return try! ModelContainer(for: schema, configurations: [fallback])
        }
    }
}

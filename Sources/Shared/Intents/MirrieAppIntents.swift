import AppIntents
import Foundation
import WidgetKit

/// Lightweight Spotlight & Siri entity representing a saved beauty routine.
struct BeautyRoutineSummary: AppEntity, Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let category: String
    let harmonyScore: Int
    let stepCount: Int

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Beauty Routine")
    }

    static var defaultQuery = BeautyRoutineSummaryQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(category) • \(stepCount) steps • Harmony \(harmonyScore)%"
        )
    }
}

@available(iOS 18.0, *)
extension BeautyRoutineSummary: IndexedEntity {}

struct BeautyRoutineSummaryQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [BeautyRoutineSummary] {
        let all = SharedContainer.load([BeautyRoutineSummary].self, from: "indexed-routines.json") ?? Self.defaultSamples
        return all.filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [BeautyRoutineSummary] {
        SharedContainer.load([BeautyRoutineSummary].self, from: "indexed-routines.json") ?? Self.defaultSamples
    }

    static let defaultSamples: [BeautyRoutineSummary] = [
        BeautyRoutineSummary(id: "am-dewy-spf", title: "AM Dewy SPF Prep", category: "AM", harmonyScore: 98, stepCount: 5),
        BeautyRoutineSummary(id: "pm-retinol-sandwich", title: "PM Retinol & Barrier Sandwich", category: "PM", harmonyScore: 96, stepCount: 4),
        BeautyRoutineSummary(id: "nail-prep", title: "Russian Cuticle Prep & Gel Base", category: "Nails", harmonyScore: 99, stepCount: 5)
    ]
}

/// Lightweight Spotlight & Siri entity representing a vanity shelf product.
struct ProductShelfItemSummary: AppEntity, Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let category: String
    let runningLow: Bool

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Vanity Product")
    }

    static var defaultQuery = ProductShelfItemSummaryQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(name)",
            subtitle: runningLow ? "\(category) • Running Low" : "\(category) • On Shelf"
        )
    }
}

@available(iOS 18.0, *)
extension ProductShelfItemSummary: IndexedEntity {}

struct ProductShelfItemSummaryQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [ProductShelfItemSummary] {
        let all = SharedContainer.load([ProductShelfItemSummary].self, from: "indexed-vanity.json") ?? Self.defaultSamples
        return all.filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [ProductShelfItemSummary] {
        SharedContainer.load([ProductShelfItemSummary].self, from: "indexed-vanity.json") ?? Self.defaultSamples
    }

    static let defaultSamples: [ProductShelfItemSummary] = [
        ProductShelfItemSummary(id: "cerave-cleanser", name: "Cloud Milk Cleanser", category: "Cleanser", runningLow: false),
        ProductShelfItemSummary(id: "encapsulated-retinol", name: "Encapsulated Retinol 0.5%", category: "Treatment", runningLow: false),
        ProductShelfItemSummary(id: "ceramide-cream", name: "Ceramide Barrier Cream", category: "Moisturizer", runningLow: true)
    ]
}

/// Shared state mutations executed by Widget, Control Center, and Siri AppIntents.
enum WidgetIntentCoordinator {
    static let pendingQuickLogKey = "mirrie.pendingQuickLogCount"
    static let pendingLaunchActionKey = "mirrie.pendingLaunchAction"
    static let stepProgressKey = "mirrie.widgetStepProgress"

    @discardableResult
    static func completeNextStep() -> (stepIndex: Int, snapshot: WidgetSnapshot) {
        var snapshot = SharedAppGroupStore.loadSnapshot() ?? .placeholder
        let current = SharedContainer.defaults.integer(forKey: stepProgressKey)
        let next = (current + 1) % 4
        SharedContainer.defaults.set(next, forKey: stepProgressKey)

        if next == 0 {
            snapshot = applyQuickCompletion(to: snapshot)
        } else {
            snapshot.hydration = min(1.0, snapshot.hydration + 0.04)
            snapshot.actives = min(1.0, snapshot.actives + 0.03)
            snapshot.barrier = min(1.0, snapshot.barrier + 0.03)
            snapshot.harmonyScore = min(100, snapshot.harmonyScore + 1)
            snapshot.updatedAt = Date()
            SharedAppGroupStore.saveSnapshot(snapshot)
        }
        return (next, snapshot)
    }

    @discardableResult
    static func logQuickRoutine() -> WidgetSnapshot {
        let base = SharedAppGroupStore.loadSnapshot() ?? .placeholder
        return applyQuickCompletion(to: base)
    }

    static func markStartNextRoutineRequested() {
        SharedContainer.defaults.set("play-next", forKey: pendingLaunchActionKey)
    }

    static func consumePendingLaunchAction() -> String? {
        let action = SharedContainer.defaults.string(forKey: pendingLaunchActionKey)
        if action != nil {
            SharedContainer.defaults.removeObject(forKey: pendingLaunchActionKey)
        }
        return action
    }

    static func consumePendingQuickLogCount() -> Int {
        let count = SharedContainer.defaults.integer(forKey: pendingQuickLogKey)
        if count > 0 {
            SharedContainer.defaults.removeObject(forKey: pendingQuickLogKey)
        }
        return count
    }

    private static func applyQuickCompletion(to existing: WidgetSnapshot) -> WidgetSnapshot {
        var updated = existing
        if !updated.completedToday {
            updated.streak += 1
            updated.completedToday = true
        }
        updated.hydration = min(1.0, max(updated.hydration, 0.94))
        updated.actives = min(1.0, max(updated.actives, 0.98))
        updated.barrier = min(1.0, max(updated.barrier, 0.97))
        updated.harmonyScore = max(updated.harmonyScore, 96)
        updated.updatedAt = Date()
        SharedAppGroupStore.saveSnapshot(updated)

        let pending = SharedContainer.defaults.integer(forKey: pendingQuickLogKey)
        SharedContainer.defaults.set(pending + 1, forKey: pendingQuickLogKey)
        return updated
    }
}

/// Interactive Widget & Siri intent: checks off the next routine step directly from Home Screen.
struct CompleteNextStepIntent: AppIntent {
    static var title: LocalizedStringResource = "Complete Next Routine Step"
    static var description = IntentDescription("Checks off the next step of your active Mirrie routine from the Home Screen widget.")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let result = WidgetIntentCoordinator.completeNextStep()
        WidgetCenter.shared.reloadAllTimelines()
        if result.stepIndex == 0 {
            return .result(dialog: "Routine complete! Your Mirrie Glow Streak is now \(result.snapshot.streak) days.")
        }
        return .result(dialog: "Step \(result.stepIndex) checked off. Harmony Score \(result.snapshot.harmonyScore)%.")
    }
}

/// Interactive Widget & Control Center intent: logs today's AM/PM routine in 1 tap.
struct LogQuickRoutineIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Quick Mirrie Routine"
    static var description = IntentDescription("Marks today's Mirrie skincare, hair, or nail routine complete and protects your Glow Streak.")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let snapshot = WidgetIntentCoordinator.logQuickRoutine()
        WidgetCenter.shared.reloadAllTimelines()
        return .result(dialog: "Logged! Your Mirrie Glow Streak is safe at \(snapshot.streak) days.")
    }
}

/// Launches Mirrie directly into the Guided Routine Player.
struct StartNextRoutineIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Next Mirrie Routine"
    static var description = IntentDescription("Opens Mirrie straight into your next AM or PM guided routine.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        WidgetIntentCoordinator.markStartNextRoutineRequested()
        return .result()
    }
}

struct MirrieShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogQuickRoutineIntent(),
            phrases: [
                "Log my \(.applicationName) routine",
                "Protect my \(.applicationName) streak"
            ],
            shortTitle: "Log Routine",
            systemImageName: "checkmark.seal.fill"
        )
        AppShortcut(
            intent: CompleteNextStepIntent(),
            phrases: [
                "Complete next step in \(.applicationName)"
            ],
            shortTitle: "Next Step",
            systemImageName: "forward.fill"
        )
        AppShortcut(
            intent: StartNextRoutineIntent(),
            phrases: [
                "Start my \(.applicationName) routine"
            ],
            shortTitle: "Start Routine",
            systemImageName: "play.fill"
        )
    }
}

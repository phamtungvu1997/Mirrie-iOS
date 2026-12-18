import Foundation
import SwiftData

public enum RoutineDomain: String, Codable, CaseIterable, Sendable, Identifiable {
    case skincare
    case hair
    case nails

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .skincare: return "Skincare"
        case .hair: return "Hair Wash"
        case .nails: return "Nail Studio"
        }
    }
}

public enum RoutineTimeSlot: String, Codable, CaseIterable, Sendable, Identifiable {
    case am
    case pm
    case washDay
    case nailSession

    public var id: String { rawValue }

    public var pillTitle: String {
        switch self {
        case .am: return "AM Skincare"
        case .pm: return "PM Cycle"
        case .washDay: return "Hair Wash Day"
        case .nailSession: return "Nail Studio"
        }
    }

    public var domain: RoutineDomain {
        switch self {
        case .am, .pm: return .skincare
        case .washDay: return .hair
        case .nailSession: return .nails
        }
    }
}

public enum BarrierFeeling: String, Codable, CaseIterable, Sendable, Identifiable {
    case glassSmooth = "Glass-Smooth"
    case balanced = "Balanced"
    case tight = "Tight"
    case tingling = "Tingling"

    public var id: String { rawValue }

    public var needsRecoveryNight: Bool {
        self == .tight || self == .tingling
    }
}

@Model
public final class Routine {
    public var id: UUID
    public var title: String
    public var domainRaw: String
    public var timeSlotRaw: String
    public var cycleNightIndex: Int
    public var sourcePlatform: String?
    public var sourceURLString: String?
    public var creatorHandle: String?
    public var isRecoveryOverride: Bool
    public var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \RoutineStep.routine)
    public var steps: [RoutineStep]

    public var domain: RoutineDomain {
        get { RoutineDomain(rawValue: domainRaw) ?? .skincare }
        set { domainRaw = newValue.rawValue }
    }

    public var timeSlot: RoutineTimeSlot {
        get { RoutineTimeSlot(rawValue: timeSlotRaw) ?? .pm }
        set { timeSlotRaw = newValue.rawValue }
    }

    public var sortedSteps: [RoutineStep] {
        steps.sorted { $0.orderIndex < $1.orderIndex }
    }

    public init(
        id: UUID = UUID(),
        title: String,
        domain: RoutineDomain = .skincare,
        timeSlot: RoutineTimeSlot = .pm,
        cycleNightIndex: Int = 1,
        sourcePlatform: String? = nil,
        sourceURLString: String? = nil,
        creatorHandle: String? = nil,
        isRecoveryOverride: Bool = false,
        createdAt: Date = Date(),
        steps: [RoutineStep] = []
    ) {
        self.id = id
        self.title = title
        self.domainRaw = domain.rawValue
        self.timeSlotRaw = timeSlot.rawValue
        self.cycleNightIndex = cycleNightIndex
        self.sourcePlatform = sourcePlatform
        self.sourceURLString = sourceURLString
        self.creatorHandle = creatorHandle
        self.isRecoveryOverride = isRecoveryOverride
        self.createdAt = createdAt
        self.steps = steps
    }
}

@Model
public final class RoutineStep {
    public var id: UUID
    public var orderIndex: Int
    public var title: String
    public var productName: String
    public var dosage: String
    public var activeIngredient: String?
    public var concentration: String?
    public var waitSeconds: Int
    public var notes: String
    public var isCompleted: Bool
    public var routine: Routine?

    public init(
        id: UUID = UUID(),
        orderIndex: Int,
        title: String,
        productName: String,
        dosage: String,
        activeIngredient: String? = nil,
        concentration: String? = nil,
        waitSeconds: Int = 0,
        notes: String = "",
        isCompleted: Bool = false,
        routine: Routine? = nil
    ) {
        self.id = id
        self.orderIndex = orderIndex
        self.title = title
        self.productName = productName
        self.dosage = dosage
        self.activeIngredient = activeIngredient
        self.concentration = concentration
        self.waitSeconds = waitSeconds
        self.notes = notes
        self.isCompleted = isCompleted
        self.routine = routine
    }
}

@Model
public final class VanityProduct {
    public var id: UUID
    public var name: String
    public var brand: String
    public var domainRaw: String
    public var category: String
    public var keyActive: String?
    public var concentration: String?
    public var paoMonths: Int
    public var openedAt: Date
    public var estimatedPriceEUR: Double

    public var domain: RoutineDomain {
        get { RoutineDomain(rawValue: domainRaw) ?? .skincare }
        set { domainRaw = newValue.rawValue }
    }

    public var paoRemainingFraction: Double {
        let totalDays = Double(max(paoMonths, 1) * 30)
        let elapsedDays = max(0, Date().timeIntervalSince(openedAt) / 86_400)
        return max(0.0, min(1.0, 1.0 - (elapsedDays / totalDays)))
    }

    public init(
        id: UUID = UUID(),
        name: String,
        brand: String,
        domain: RoutineDomain = .skincare,
        category: String = "Serum",
        keyActive: String? = nil,
        concentration: String? = nil,
        paoMonths: Int = 12,
        openedAt: Date = Date(),
        estimatedPriceEUR: Double = 38
    ) {
        self.id = id
        self.name = name
        self.brand = brand
        self.domainRaw = domain.rawValue
        self.category = category
        self.keyActive = keyActive
        self.concentration = concentration
        self.paoMonths = paoMonths
        self.openedAt = openedAt
        self.estimatedPriceEUR = estimatedPriceEUR
    }
}

@Model
public final class VideoImportRecord {
    public var id: UUID
    public var sourceURLString: String
    public var platform: String
    public var rawCaption: String
    public var importedAt: Date
    public var resolvedRoutineID: UUID?

    public init(
        id: UUID = UUID(),
        sourceURLString: String,
        platform: String,
        rawCaption: String,
        importedAt: Date = Date(),
        resolvedRoutineID: UUID? = nil
    ) {
        self.id = id
        self.sourceURLString = sourceURLString
        self.platform = platform
        self.rawCaption = rawCaption
        self.importedAt = importedAt
        self.resolvedRoutineID = resolvedRoutineID
    }
}

@Model
public final class UserBeautyProfile {
    public var id: UUID
    public var focusAreas: [String]
    public var sensitivityLevel: String
    public var currentActives: [String]
    public var estimatedShelfWasteEUR: Int
    public var hasCompletedOnboarding: Bool
    public var lastBarrierFeelingRaw: String
    public var updatedAt: Date

    public var lastBarrierFeeling: BarrierFeeling {
        get { BarrierFeeling(rawValue: lastBarrierFeelingRaw) ?? .balanced }
        set { lastBarrierFeelingRaw = newValue.rawValue }
    }

    public init(
        id: UUID = UUID(),
        focusAreas: [String] = ["Skincare Glass-Glow"],
        sensitivityLevel: String = "Combination",
        currentActives: [String] = ["Retinoids", "Exfoliating Acids"],
        estimatedShelfWasteEUR: Int = 185,
        hasCompletedOnboarding: Bool = false,
        lastBarrierFeeling: BarrierFeeling = .balanced,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.focusAreas = focusAreas
        self.sensitivityLevel = sensitivityLevel
        self.currentActives = currentActives
        self.estimatedShelfWasteEUR = estimatedShelfWasteEUR
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.lastBarrierFeelingRaw = lastBarrierFeeling.rawValue
        self.updatedAt = updatedAt
    }
}

@Model
public final class CompletionStreak {
    public var id: UUID
    public var dateKey: String
    public var completedStepsCount: Int
    public var totalStepsCount: Int
    public var barrierFeelingRaw: String
    public var recordedAt: Date

    public var completionRatio: Double {
        guard totalStepsCount > 0 else { return 0 }
        return min(1.0, Double(completedStepsCount) / Double(totalStepsCount))
    }

    public init(
        id: UUID = UUID(),
        dateKey: String,
        completedStepsCount: Int,
        totalStepsCount: Int,
        barrierFeeling: BarrierFeeling = .balanced,
        recordedAt: Date = Date()
    ) {
        self.id = id
        self.dateKey = dateKey
        self.completedStepsCount = completedStepsCount
        self.totalStepsCount = totalStepsCount
        self.barrierFeelingRaw = barrierFeeling.rawValue
        self.recordedAt = recordedAt
    }
}

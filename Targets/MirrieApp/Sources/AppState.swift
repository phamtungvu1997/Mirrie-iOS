import Foundation
import MirrieCore
import Observation
import SwiftData
#if canImport(ActivityKit)
import ActivityKit
#endif

public enum MirrieTab: String, CaseIterable, Identifiable, Sendable {
    case routine = "Routine"
    case importHub = "Import"
    case vanity = "Vanity"
    case rhythm = "Rhythm"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .routine: return "sparkles"
        case .importHub: return "arrow.down.circle.fill"
        case .vanity: return "flask.fill"
        case .rhythm: return "calendar.badge.clock"
        }
    }
}

public enum UIVerifyScreen: String, Sendable {
    case onboarding
    case routine
    case vanity
    case paywall
}

@MainActor
@Observable
public final class AppState {
    public var selectedTab: MirrieTab = .routine
    public var selectedTimeSlot: RoutineTimeSlot = .pm
    public var showOnboarding: Bool = true
    public var onboardingStep: Int = 0
    public var isUIVerifyMode: Bool = false
    public var activeTimerStepTitle: String? = nil
    public var activeTimerEndsAt: Date? = nil
    public var recoveryNightActive: Bool = false
    public var lastBarrierFeeling: BarrierFeeling = .balanced

    public let engine = IngredientAndRoutineEngine()
    public let extractionClient = VideoExtractionClient()

    public init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        if arguments.contains("--ui-verify-onboarding") {
            isUIVerifyMode = true
            showOnboarding = true
            onboardingStep = 0
        } else if arguments.contains("--ui-verify-paywall") {
            isUIVerifyMode = true
            showOnboarding = true
            onboardingStep = 8
        } else if arguments.contains("--ui-verify-routine") {
            isUIVerifyMode = true
            showOnboarding = false
            selectedTab = .routine
            selectedTimeSlot = .pm
        } else if arguments.contains("--ui-verify-vanity") {
            isUIVerifyMode = true
            showOnboarding = false
            selectedTab = .vanity
        }
    }

    public func seedDemoDataIfNeeded(in context: ModelContext) {
        let existingRoutines = (try? context.fetch(FetchDescriptor<Routine>())) ?? []
        if existingRoutines.isEmpty {
            // 1. PM Skincare Cycle
            let pm = Routine(
                title: "PM Glass-Skin Cycle · Night 2",
                domain: .skincare,
                timeSlot: .pm,
                cycleNightIndex: 2,
                sourcePlatform: "TikTok",
                creatorHandle: "@studio.glaze"
            )
            pm.steps = [
                RoutineStep(orderIndex: 1, title: "Velvet Cream Cleanse", productName: "Amino Cloud Cleanser", dosage: "1 pump", waitSeconds: 0, notes: "Lukewarm rinse, pat skin damp.", isCompleted: true, routine: pm),
                RoutineStep(orderIndex: 2, title: "Encapsulated Retinal", productName: "Peach Glaze Retinal 0.1%", dosage: "pea-size", activeIngredient: "Retinal", concentration: "0.1%", waitSeconds: 90, notes: "Dry-down 90s before ceramides.", isCompleted: false, routine: pm),
                RoutineStep(orderIndex: 3, title: "Peptide Plump Essence", productName: "Hyaluronic + Panthenol Glaze", dosage: "3 drops", activeIngredient: "Hyaluronic Acid", concentration: "2%", waitSeconds: 30, notes: "Press into damp cheekbones.", isCompleted: false, routine: pm),
                RoutineStep(orderIndex: 4, title: "Barrier Seal Cream", productName: "Triple Ceramide Velvet Cream", dosage: "1 pearl scoop", activeIngredient: "Ceramides", concentration: "5%", waitSeconds: 0, notes: "Locks in overnight lipid recovery.", isCompleted: false, routine: pm)
            ]

            // 2. AM Skincare
            let am = Routine(
                title: "AM Luminous Shield",
                domain: .skincare,
                timeSlot: .am,
                cycleNightIndex: 1,
                sourcePlatform: "Instagram Reels",
                creatorHandle: "@derm.velvet"
            )
            am.steps = [
                RoutineStep(orderIndex: 1, title: "Antioxidant C Serum", productName: "L-Ascorbic Glaze 15%", dosage: "4 drops", activeIngredient: "L-Ascorbic Acid", concentration: "15%", waitSeconds: 60, notes: "Apply to dry skin for radiance.", isCompleted: false, routine: am),
                RoutineStep(orderIndex: 2, title: "Niacinamide Dew", productName: "Pore-Refining Niacinamide 5%", dosage: "2 drops", activeIngredient: "Niacinamide", concentration: "5%", waitSeconds: 0, notes: "Balances shine under SPF.", isCompleted: false, routine: am),
                RoutineStep(orderIndex: 3, title: "Invisible Glaze SPF", productName: "Broad-Spectrum SPF 50+ Fluid", dosage: "2 fingers", activeIngredient: "Broad-Spectrum SPF", concentration: "SPF 50", waitSeconds: 60, notes: "Mandatory after PM retinoids.", isCompleted: false, routine: am)
            ]

            // 3. Hair Wash Day
            let hair = Routine(
                title: "Glossy Hair Wash-Day Cycle",
                domain: .hair,
                timeSlot: .washDay,
                sourcePlatform: "TikTok",
                creatorHandle: "@silk.strands"
            )
            hair.steps = [
                RoutineStep(orderIndex: 1, title: "Scalp Clarify", productName: "Salicylic 1.5% Scalp Glaze", dosage: "1 coin-size", activeIngredient: "Salicylic Acid", concentration: "1.5%", waitSeconds: 60, notes: "Massage scalp 60s before rinse.", routine: hair),
                RoutineStep(orderIndex: 2, title: "Bond Repair Mask", productName: "Peptide Bond Builder Mask", dosage: "2 pumps", activeIngredient: "Peptides", waitSeconds: 240, notes: "4-min dwell on towel-dried lengths.", routine: hair),
                RoutineStep(orderIndex: 3, title: "Heat Shield Mist", productName: "Silk Glaze Thermal Mist", dosage: "6 sprays", waitSeconds: 0, notes: "Protects up to 230°C.", routine: hair)
            ]

            // 4. Nail Studio
            let nails = Routine(
                title: "Peach Glaze BIAB Nail Studio",
                domain: .nails,
                timeSlot: .nailSession,
                sourcePlatform: "YouTube Shorts",
                creatorHandle: "@glaze.nails"
            )
            nails.steps = [
                RoutineStep(orderIndex: 1, title: "Prep & Dehydrate", productName: "pH Balance Nail Dehydrator", dosage: "1 thin coat", waitSeconds: 15, notes: "Air-dry until chalky matte.", routine: nails),
                RoutineStep(orderIndex: 2, title: "BIAB Apex Overlay", productName: "Peach Rose BIAB Builder", dosage: "1 apex bead", waitSeconds: 60, notes: "Full 60s LED cure.", routine: nails),
                RoutineStep(orderIndex: 3, title: "Mirror Top Coat & Oil", productName: "Glass Glaze Top + Jojoba Oil", dosage: "1 coat + 1 drop", waitSeconds: 60, notes: "60s LED cure, massage cuticles.", routine: nails)
            ]

            context.insert(pm)
            context.insert(am)
            context.insert(hair)
            context.insert(nails)
        }

        let existingProducts = (try? context.fetch(FetchDescriptor<VanityProduct>())) ?? []
        if existingProducts.isEmpty {
            let cal = Calendar.current
            let products = [
                VanityProduct(name: "Glycolic Acid 7% Toner", brand: "Velvet Lab", domain: .skincare, category: "Exfoliant", keyActive: "Glycolic Acid", concentration: "7%", paoMonths: 12, openedAt: cal.date(byAdding: .month, value: -3, to: Date()) ?? Date(), estimatedPriceEUR: 28),
                VanityProduct(name: "Encapsulated Retinal 0.1%", brand: "Surface Studio", domain: .skincare, category: "Retinoid", keyActive: "Retinal", concentration: "0.1%", paoMonths: 6, openedAt: cal.date(byAdding: .month, value: -2, to: Date()) ?? Date(), estimatedPriceEUR: 56),
                VanityProduct(name: "L-Ascorbic Glaze 15%", brand: "Aura Glow", domain: .skincare, category: "Antioxidant", keyActive: "L-Ascorbic Acid", concentration: "15%", paoMonths: 6, openedAt: cal.date(byAdding: .month, value: -4, to: Date()) ?? Date(), estimatedPriceEUR: 48),
                VanityProduct(name: "Copper Peptide Serum", brand: "Plum Bio", domain: .skincare, category: "Peptide", keyActive: "Copper Peptides", concentration: "1%", paoMonths: 12, openedAt: cal.date(byAdding: .month, value: -1, to: Date()) ?? Date(), estimatedPriceEUR: 62),
                VanityProduct(name: "Triple Ceramide Cream", brand: "Mirrie Lab", domain: .skincare, category: "Barrier", keyActive: "Ceramides", concentration: "5%", paoMonths: 12, openedAt: cal.date(byAdding: .month, value: -2, to: Date()) ?? Date(), estimatedPriceEUR: 44),
                VanityProduct(name: "Peach Rose BIAB Gel", brand: "Glaze Nails", domain: .nails, category: "Builder Gel", keyActive: nil, concentration: "LED 60s", paoMonths: 12, openedAt: cal.date(byAdding: .month, value: -3, to: Date()) ?? Date(), estimatedPriceEUR: 24)
            ]
            for p in products { context.insert(p) }
        }

        let existingStreaks = (try? context.fetch(FetchDescriptor<CompletionStreak>())) ?? []
        if existingStreaks.isEmpty {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let cal = Calendar.current
            for offset in (0..<21).reversed() {
                if let date = cal.date(byAdding: .day, value: -offset, to: Date()) {
                    let completed = (offset % 5 == 0) ? 2 : 4
                    context.insert(
                        CompletionStreak(
                            dateKey: formatter.string(from: date),
                            completedStepsCount: completed,
                            totalStepsCount: 4,
                            barrierFeeling: offset == 2 ? .tight : .glassSmooth,
                            recordedAt: date
                        )
                    )
                }
            }
        }

        try? context.save()
    }

    public func startDynamicIslandTimer(for step: RoutineStep, routineTitle: String, domainLabel: String) {
        let seconds = max(step.waitSeconds, 30)
        let endsAt = Date().addingTimeInterval(TimeInterval(seconds))
        activeTimerStepTitle = step.title
        activeTimerEndsAt = endsAt

        #if canImport(ActivityKit)
        if ActivityAuthorizationInfo().areActivitiesEnabled {
            let attributes = RoutineTimerAttributes(routineTitle: routineTitle, domainLabel: domainLabel)
            let state = RoutineTimerAttributes.ContentState(
                stepTitle: step.title,
                productName: step.productName,
                endsAt: endsAt,
                totalSeconds: seconds,
                activeBadge: step.concentration ?? step.dosage
            )
            let content = ActivityContent(state: state, staleDate: endsAt.addingTimeInterval(120))
            _ = try? Activity.request(attributes: attributes, content: content, pushType: nil)
        }
        #endif
    }

    public func logBarrierFeeling(_ feeling: BarrierFeeling, in context: ModelContext) {
        lastBarrierFeeling = feeling
        recoveryNightActive = feeling.needsRecoveryNight

        let descriptor = FetchDescriptor<Routine>()
        if let routines = try? context.fetch(descriptor),
           let pm = routines.first(where: { $0.timeSlot == .pm }) {
            pm.isRecoveryOverride = feeling.needsRecoveryNight
            if feeling.needsRecoveryNight {
                pm.title = "PM Barrier Recovery Night"
                for step in pm.steps where step.activeIngredient == "Retinal" || step.activeIngredient == "Glycolic Acid" {
                    step.title = "Paused Active · Barrier Rest"
                    step.productName = "Panthenol + Ceramide Soothing Glaze"
                    step.activeIngredient = "Ceramides"
                    step.concentration = "5%"
                    step.waitSeconds = 0
                }
            }
            try? context.save()
        }
    }
}

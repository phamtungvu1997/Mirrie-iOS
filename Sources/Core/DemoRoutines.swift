import Foundation
import SwiftData

struct DemoRoutine: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let category: RoutineCategory
    let creator: String
    let platform: SocialPlatform
    let symbol: String
    let viralStat: String
    let caption: String
}

/// Built-in viral-style V2 routines (skincare, haircare, nail-care) + onboarding Clash Sandbox demo.
enum DemoRoutines {
    static let glassSkin = DemoRoutine(
        id: "glass-skin",
        title: "AM Dewy SPF Prep",
        category: .am,
        creator: "@dewy.dahlia",
        platform: .tiktok,
        symbol: "sun.max.fill",
        viralStat: "2.4M likes",
        caption: "AM Dewy SPF Prep ✨ 1. Low pH Gel Cleanser 2. Rice Hydrating Toner, wait 30 sec 3. Peptide Glow Serum 4. Lightweight Gel Cream 5. Dewy SPF 50 Sunscreen #glassskin"
    )

    static let skinCycling = DemoRoutine(
        id: "skin-cycling",
        title: "PM Retinol & Barrier Sandwich",
        category: .pm,
        creator: "@dermdoctor",
        platform: .tiktok,
        symbol: "moon.stars.fill",
        viralStat: "1.9M saves",
        caption: "PM Retinol & Barrier Sandwich 🌙 1. Cloud Milk Cleanser 2. Encapsulated Retinol 0.5%, pea-sized, wait 45 sec 3. Ceramide Barrier Cream 4. Squalane Lock Oil #skincycling #retinol"
    )

    static let hairGloss = DemoRoutine(
        id: "hair-gloss",
        title: "4-Step Hair Gloss Routine",
        category: .washDay,
        creator: "@silk.press.sam",
        platform: .tiktok,
        symbol: "comb.fill",
        viralStat: "1.1M views",
        caption: "4-Step Hair Gloss Routine 💧 1. Rosemary Scalp Oil Massage, 3 min 2. Sulfate-Free Gloss Shampoo 3. Bond Repair Hair Mask, wait 5 min 4. Heat Protectant Mist & Silk Serum #glossyhair"
    )

    static let nailPrep = DemoRoutine(
        id: "nail-prep",
        title: "Russian Cuticle Prep & Gel Base",
        category: .nailPrep,
        creator: "@nailbyjuliet",
        platform: .instagram,
        symbol: "hand.raised.fingers.spread.fill",
        viralStat: "840K likes",
        caption: "Russian Cuticle Prep & Gel Base 💅 1. Gentle Cuticle Push & Buff 2. pH Nail Dehydrator, wait 30 sec 3. Builder Gel Base Coat, cure 60 sec 4. Sheer Jelly Gloss & Top Coat, cure 60 sec 5. Jojoba Cuticle Oil Massage #nails"
    )

    static let barrierRepair = DemoRoutine(
        id: "barrier-repair",
        title: "Barrier Recovery Night",
        category: .pm,
        creator: "@calm.skin.club",
        platform: .instagram,
        symbol: "shield.lefthalf.filled",
        viralStat: "430K saves",
        caption: "Barrier Recovery Night 🌙 1. Gentle Milky Cleanser 2. Centella Calming Toner 3. Panthenol + Hyaluronic Serum, wait 45 sec 4. Triple Ceramide Barrier Cream"
    )

    static let vitaminCGlow = DemoRoutine(
        id: "vitamin-c-glow",
        title: "Morning Vitamin C Glow",
        category: .am,
        creator: "@sunny.serums",
        platform: .tiktok,
        symbol: "sparkles",
        viralStat: "1.7M likes",
        caption: "Morning Vitamin C Glow ☀️ 1. Gentle Gel Cleanser 2. 15% Vitamin C Serum, wait 60 sec 3. Peptide Eye Gel 4. Dewy SPF 50 Sunscreen"
    )

    static let all: [DemoRoutine] = [glassSkin, skinCycling, nailPrep, hairGloss, barrierRepair, vitaminCGlow]

    /// Onboarding Screen 04 "Tap to Catch the Clash" Sandbox: 4 bottles, Retinol + AHA clash caught.
    static let ahaDemoCaption = "Viral TikTok Glass Skin Routine 🌙 1. Cloud Cleanser 2. AHA 7% Glycolic Toner 3. Encapsulated Retinol 0.5%, wait 45 sec 4. Ceramide Barrier Cream"

    /// What the live Cal AI viewfinder "sees" on the bathroom counter (Screen 10).
    static let sampleShelfProducts = [
        "CeraVe Cleanser",
        "Glycolic Acid 7%",
        "Tretinoin / Retinol",
        "Ceramide Barrier Cream",
        "Dewy SPF 50"
    ]

    static func analysis(for demo: DemoRoutine, analyzer: SmartRoutineAnalyzer = SmartRoutineAnalyzer()) -> RoutineAnalysis {
        var result = analyzer.analyze(text: demo.caption, preferredCategory: demo.category, platform: .demo)
        result.title = demo.title
        return result
    }

    /// Rich, deterministic V2 seed for dashboard, vanity, player, scorecard, streak vault & CI screenshots.
    @MainActor
    static func seedDashboard(in context: ModelContext, now: Date = Date(), calendar: Calendar = .current) {
        let repository = RoutineRepository(context: context)
        let profile = repository.profile()
        profile.hasCompletedOnboarding = true
        profile.skinType = "Balanced"
        profile.primaryGoal = "Glass Skin"
        profile.routineSize = "5 min Ritual"
        profile.isPro = true

        var saved: [RoutineRecord] = []
        for demo in all {
            saved.append(repository.save(analysis(for: demo), isDemo: true))
        }

        // Ensure PM Retinol & Barrier Sandwich has crisp V2 copy & 45s wait timer
        if let pmRoutine = saved.first(where: { $0.title == skinCycling.title }) {
            pmRoutine.harmonyScore = 96
            pmRoutine.hydration = 0.90
            pmRoutine.activesBalance = 1.00
            pmRoutine.barrierSafety = 0.98
            let ordered = pmRoutine.orderedSteps
            if ordered.count >= 2 {
                ordered[1].title = "Encapsulated Retinol 0.5%"
                ordered[1].detail = "Dot across forehead, cheeks, and chin on dry skin. Keep away from eyelids."
                ordered[1].waitSeconds = 45
            }
        }

        // 14-day Glow Streak with 2 Ice Freeze Shields and 2 protected rest days in the month.
        let today = calendar.startOfDay(for: now)
        for offset in stride(from: 28, through: 1, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let kind: StreakLogRecord.Kind
            if offset == 4 || offset == 12 {
                kind = .frozen
            } else if offset > 14 && offset % 5 == 0 {
                continue
            } else {
                kind = .completed
            }
            context.insert(StreakLogRecord(
                day: day,
                kind: kind,
                xp: kind == .completed ? 50 : 0,
                routineTitle: kind == .completed ? "PM Retinol & Barrier Sandwich" : "Ice Shield Rest Day"
            ))
        }

        // AM routine already completed today (+30 XP)
        if let morning = saved.first {
            morning.lastCompletedAt = now
            morning.timesCompleted = 14
            morning.harmonyScore = 96
            morning.hydration = 0.90
            morning.activesBalance = 1.00
            morning.barrierSafety = 0.98
            context.insert(StreakLogRecord(day: today, kind: .completed, xp: 30, routineTitle: morning.title))
        }

        profile.streakState = StreakState(
            current: 14,
            longest: 21,
            lastActiveDay: today,
            freezeShields: 2,
            frozenDays: [],
            totalXP: 1840
        )

        // Seed 3 crisp Shopping / Restock items grouped by routine
        let existingShopping = (try? context.fetch(FetchDescriptor<ShoppingItemRecord>())) ?? []
        for item in existingShopping { context.delete(item) }
        let restockSeeds: [(String, String, String, Bool)] = [
            ("Encapsulated Retinol 0.5%", "PM Retinol & Barrier Sandwich", "Running low", true),
            ("Triple Ceramide Barrier Cream", "Viral Glass Skin Routine", "Restock soon", true),
            ("Jojoba Cuticle Oil Pen", "Russian Cuticle Prep & Gel Base", "Needed for Gel Prep", false)
        ]
        for (name, routineTitle, note, isRestock) in restockSeeds {
            context.insert(ShoppingItemRecord(name: name, routineTitle: routineTitle, note: note, isRestock: isRestock))
        }

        try? context.save()
        repository.publishWidgetSnapshot()
    }

    /// Creator TikTok Filming Mode: seeds photogenic 24-day streak, 98% Harmony Rings, 3 Ice Shields.
    @MainActor
    static func seedCreatorFilmingMode(in context: ModelContext) {
        seedDashboard(in: context)
        let repo = RoutineRepository(context: context)
        let profile = repo.profile()
        profile.currentStreak = 24
        profile.longestStreak = 24
        profile.freezeShields = 3
        profile.totalXP = 3420
        for routine in repo.activeRoutines() {
            routine.harmonyScore = 98
            routine.hydration = 0.96
            routine.activesBalance = 1.00
            routine.barrierSafety = 0.99
        }
        try? context.save()
        repo.publishWidgetSnapshot()
    }
}

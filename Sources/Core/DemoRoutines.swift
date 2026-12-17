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

/// Six built-in viral-style demo routines (fictional creators) + the onboarding "Aha!" demo.
enum DemoRoutines {
    static let glassSkin = DemoRoutine(
        id: "glass-skin", title: "Korean Glass Skin", category: .am, creator: "@dewy.dahlia", platform: .tiktok,
        symbol: "sparkles", viralStat: "2.4M likes",
        caption: "AM glass skin routine ✨ 1. Low pH gel cleanser 2. Hydrating toner, pat in 3 layers, wait 30 sec 3. Snail mucin essence 4. Niacinamide serum, wait 60 sec 5. Gel cream moisturizer 6. SPF 50 sunscreen, wait 2 min before makeup #glassskin #kbeauty"
    )

    static let skinCycling = DemoRoutine(
        id: "skin-cycling", title: "Retinol Skin-Cycling", category: .pm, creator: "@nightshift.skin", platform: .instagram,
        symbol: "moon.stars.fill", viralStat: "890K saves",
        caption: "Skin cycling night 2 🌙 1. Cream cleanser 2. Wait until skin is fully dry, 10 min 3. Retinol 0.3% serum, pea-sized 4. Ceramide barrier cream 5. Squalane oil on dry patches #skincycling #retinol"
    )

    static let hairGloss = DemoRoutine(
        id: "hair-gloss", title: "Hair Gloss Wash Day", category: .washDay, creator: "@silk.press.sam", platform: .tiktok,
        symbol: "comb.fill", viralStat: "1.1M views",
        caption: "Wash day for glossy hair 💧 1. Scalp oil massage, 5 min 2. Sulfate-free shampoo, focus on scalp 3. Bond repair mask, leave 10 min 4. Silky conditioner, comb through, 3 min 5. Heat protectant spray 6. Blow dry on medium heat 7. Hair oil on ends #washday #glossyhair"
    )

    static let nailPrep = DemoRoutine(
        id: "nail-prep", title: "Salon-Healthy Nail Prep", category: .nailPrep, creator: "@mani.lab", platform: .youtubeShorts,
        symbol: "hand.raised.fingers.spread.fill", viralStat: "640K likes",
        caption: "Salon nail prep at home 💅 1. Push back cuticles 2. Light buff to remove shine 3. Dehydrator, let dry 30 seconds 4. Gel base coat, cure 60 sec 5. Gel color, cure 2 min 6. Top coat, cure 90s 7. Cuticle oil #nails #gelnails"
    )

    static let barrierRepair = DemoRoutine(
        id: "barrier-repair", title: "Barrier Repair PM", category: .pm, creator: "@calm.skin.club", platform: .instagram,
        symbol: "shield.lefthalf.filled", viralStat: "430K saves",
        caption: "Barrier repair night routine 🌙 1. Gentle milky cleanser 2. Centella toner 3. Panthenol + hyaluronic acid serum, wait 60 sec 4. Ceramide cream 5. Thin layer of petrolatum slugging balm"
    )

    static let vitaminCGlow = DemoRoutine(
        id: "vitamin-c-glow", title: "Morning Vitamin C Glow", category: .am, creator: "@sunny.serums", platform: .tiktok,
        symbol: "sun.max.fill", viralStat: "1.7M likes",
        caption: "Morning vitamin C glow ☀️ 1. Gentle gel cleanser 2. 15% vitamin C serum, wait 2 min 3. Peptide eye cream 4. Lightweight moisturizer 5. SPF 50 sunscreen, two finger rule"
    )

    static let all: [DemoRoutine] = [glassSkin, skinCycling, hairGloss, nailPrep, barrierRepair, vitaminCGlow]

    /// Onboarding "Aha!" demo: 4 steps, exactly one Retinol + AHA clash caught.
    static let ahaDemoCaption = "PM glow routine 🌙 1. Gentle cleanser 2. Glycolic acid toner 7% 3. Retinol serum 0.5%, wait 2 min 4. Ceramide moisturizer"

    /// What the simulated viewfinder "sees" on the illustrated shelf.
    static let sampleShelfProducts = [
        "Cloud Gel Cleanser",
        "7% Glycolic Acid Toner",
        "0.3% Retinol Night Serum",
        "Ceramide Barrier Cream",
        "Mineral Sunscreen SPF 50"
    ]

    static func analysis(for demo: DemoRoutine, analyzer: SmartRoutineAnalyzer = SmartRoutineAnalyzer()) -> RoutineAnalysis {
        var result = analyzer.analyze(text: demo.caption, preferredCategory: demo.category, platform: .demo)
        result.title = demo.title
        return result
    }

    /// Rich, deterministic seed for "--ui-verify-dashboard" screenshots and previews.
    @MainActor
    static func seedDashboard(in context: ModelContext, now: Date = Date(), calendar: Calendar = .current) {
        let repository = RoutineRepository(context: context)
        let profile = repository.profile()
        profile.hasCompletedOnboarding = true
        profile.skinType = "Combination"
        profile.primaryGoal = "Glass skin"
        profile.isPro = true

        var saved: [RoutineRecord] = []
        for demo in all {
            saved.append(repository.save(analysis(for: demo), isDemo: true))
        }

        // 12-day Glow Streak with one frozen rest day, 2 shields left.
        let today = calendar.startOfDay(for: now)
        for offset in stride(from: 40, through: 1, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let kind: StreakLogRecord.Kind
            if offset == 5 || offset == 19 {
                kind = .frozen
            } else if offset > 12 && offset % 6 == 0 {
                continue
            } else {
                kind = .completed
            }
            context.insert(StreakLogRecord(day: day, kind: kind, xp: kind == .completed ? 50 : 0, routineTitle: kind == .completed ? "Korean Glass Skin" : "Rest day"))
        }
        if let morning = saved.first {
            morning.lastCompletedAt = now
            morning.timesCompleted = 9
            context.insert(StreakLogRecord(day: today, kind: .completed, xp: 50, routineTitle: morning.title))
        }
        profile.streakState = StreakState(current: 12, longest: 21, lastActiveDay: today, freezeShields: 2, frozenDays: [], totalXP: 1840)
        if let restock = try? context.fetch(FetchDescriptor<ShoppingItemRecord>()).first {
            restock.isRestock = true
            restock.note = "Running low"
        }
        try? context.save()
        repository.publishWidgetSnapshot()
    }
}

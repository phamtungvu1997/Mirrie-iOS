import Foundation
import Testing
@testable import Mirrie

@Suite("SmartRoutineAnalyzer")
struct SmartRoutineAnalyzerTests {
    let analyzer = SmartRoutineAnalyzer()

    @Test("Parses a messy TikTok caption into ordered, timed steps")
    func parsesTikTokCaption() {
        let caption = "AM glass skin routine ✨ 1. Low pH gel cleanser 2. Hydrating toner (pat in, wait 30 sec) 3. Vitamin C serum 4. Moisturizer 5. SPF 50 sunscreen #skincare #glassskin @dewy.dahlia"
        let result = analyzer.analyze(text: caption, sourceURL: URL(string: "https://www.tiktok.com/@dewy.dahlia/video/7312345"))
        #expect(result.platform == .tiktok)
        #expect(result.category == .am)
        #expect(result.title == "AM glass skin routine")
        #expect(result.steps.count == 5)
        #expect(result.steps.map(\.order) == [1, 2, 3, 4, 5])
        #expect(result.steps.map(\.kind) == [.cleanser, .toner, .serum, .moisturizer, .spf])
        #expect(result.steps[1].title == "Hydrating toner")
        #expect(result.steps[1].waitSeconds == 30)
        #expect(result.steps[1].hasExplicitTimer)
        #expect(result.steps[2].ingredients.contains(.vitaminC))
        #expect(result.steps.allSatisfy { !$0.title.contains("#") && !$0.title.contains("@") })
        #expect(!result.hasConflict("missing_am_spf"))
        #expect(result.shoppingList.count == 5)
    }

    @Test("Parses newline + bullet captions and emoji keycaps")
    func parsesBulletsAndKeycaps() {
        let bullets = "my night routine 🌙\n• double cleanse\n• hyaluronic serum\n• barrier cream"
        let r1 = analyzer.analyze(text: bullets)
        #expect(r1.steps.count == 3)
        #expect(r1.category == .pm)
        let keycaps = "PM reset 1️⃣ cream cleanser 2️⃣ retinol serum 3️⃣ ceramide moisturizer"
        let r2 = analyzer.analyze(text: keycaps)
        #expect(r2.steps.count == 3)
        #expect(r2.steps[1].ingredients.contains(.retinoid))
    }

    @Test("Catches the Retinol + AHA clash in the onboarding Aha! demo")
    func catchesRetinolAHA() {
        let result = analyzer.analyze(text: DemoRoutines.ahaDemoCaption)
        #expect(result.category == .pm)
        #expect(result.steps.count == 4)
        #expect(result.conflicts.count == 1)
        #expect(result.conflicts.first?.ruleID == "retinoid_aha_bha")
        #expect(result.conflicts.first?.severity == .high)
        #expect(result.conflicts.first?.fixKind == .skinCycling)
        #expect(result.steps[2].waitSeconds == 120)
    }

    @Test("Extracts nail prep dry & cure timers")
    func extractsNailTimers() {
        let result = analyzer.analyze(text: DemoRoutines.nailPrep.caption)
        #expect(result.category == .nailPrep)
        #expect(result.steps.count == 7)
        #expect(result.steps.filter(\.hasExplicitTimer).map(\.waitSeconds) == [30, 60, 120, 90])
        #expect(result.steps.first { $0.kind == .baseCoat }?.waitSeconds == 60)
        #expect(result.steps.first { $0.kind == .topCoat }?.waitSeconds == 90)
        #expect(result.steps.last?.kind == .nailOil)
        #expect(result.conflicts.isEmpty)
    }

    @Test("Timer phrases in many formats", arguments: [
        ("wait 30 sec", 30), ("cure 60 seconds", 60), ("let dry 2 min", 120), ("top coat 90s", 90),
        ("leave 2-3 minutes", 180), ("mask for 15 mins", 900), ("rest 1.5 min", 90)
    ])
    func timerFormats(phrase: String, seconds: Int) {
        #expect(analyzer.extractWaitSeconds(from: phrase) == seconds)
    }

    @Test("Does not mistake SPF numbers or percentages for timers")
    func ignoresNonTimers() {
        #expect(analyzer.extractWaitSeconds(from: "SPF 50 sunscreen") == nil)
        #expect(analyzer.extractWaitSeconds(from: "0.5% retinol serum") == nil)
        #expect(analyzer.extractWaitSeconds(from: "30 ml bottle") == nil)
    }

    @Test("Flags a morning routine without SPF and auto-fixes it")
    func missingSPF() {
        let result = analyzer.analyze(text: "Morning routine: cleanser, vitamin c serum, moisturizer")
        #expect(result.category == .am)
        #expect(result.steps.count == 3)
        #expect(result.hasConflict("missing_am_spf"))
        let fixed = analyzer.autoFix(result)
        #expect(fixed.count == 1)
        #expect(fixed[0].steps.last?.kind == .spf)
        #expect(!fixed[0].hasConflict("missing_am_spf"))
        #expect(fixed[0].harmonyScore > result.harmonyScore)
    }

    @Test("Auto-fix skin-cycles a Retinoid + AHA routine into two clash-free nights")
    func autoFixSkinCycling() {
        let result = analyzer.analyze(text: DemoRoutines.ahaDemoCaption)
        let fixed = analyzer.autoFix(result)
        #expect(fixed.count == 2)
        #expect(fixed.allSatisfy { !$0.hasConflict("retinoid_aha_bha") })
        #expect(fixed[0].steps.contains { $0.ingredients.contains(.aha) })
        #expect(fixed[1].steps.contains { $0.ingredients.contains(.retinoid) })
        #expect(fixed.allSatisfy { $0.harmonyScore > result.harmonyScore })
    }

    @Test("Auto-fix splits Vitamin C + Benzoyl Peroxide into AM and PM")
    func autoFixAMPM() {
        let result = analyzer.analyze(text: "AM routine 1. cleanser 2. vitamin c serum 3. benzoyl peroxide spot treatment 4. moisturizer")
        #expect(result.hasConflict("vitc_benzoyl"))
        let fixed = analyzer.autoFix(result)
        #expect(fixed.map(\.category) == [.am, .pm])
        #expect(fixed[0].steps.last?.kind == .spf)
        #expect(fixed.allSatisfy { !$0.hasConflict("vitc_benzoyl") })
    }

    @Test("Rule catalog covers 15+ skin, hair & nail rules")
    func ruleCatalog() {
        #expect(SmartRoutineAnalyzer.ruleCatalog.count >= 15)
        #expect(Set(SmartRoutineAnalyzer.ruleCatalog.map(\.id)).count == SmartRoutineAnalyzer.ruleCatalog.count)
        #expect(Set(SmartRoutineAnalyzer.ruleCatalog.map(\.domain)) == ["skin", "hair", "nails"])
    }

    @Test("Every rule fires on a routine that breaks it", arguments: [
        ("PM routine 1. retinol serum 2. glycolic toner 3. ceramide cream", "retinoid_aha_bha"),
        ("AM routine 1. vitamin c serum 2. benzoyl peroxide wash 3. moisturizer 4. spf 50", "vitc_benzoyl"),
        ("Morning routine: cleanser, niacinamide serum, moisturizer", "missing_am_spf"),
        ("PM routine 1. tretinoin cream 2. benzoyl peroxide spot treatment 3. moisturizer", "retinoid_benzoyl"),
        ("Night routine 1. copper peptide serum 2. salicylic acid toner 3. moisturizer", "copper_strong_acid"),
        ("Night routine 1. glycolic acid toner 2. niacinamide serum 3. moisturizer", "niacinamide_acid_flush"),
        ("Night routine 1. glycolic toner 2. salicylic serum 3. moisturizer", "over_exfoliation"),
        ("Night routine 1. vitamin c serum 2. retinol serum 3. moisturizer", "retinoid_vitc"),
        ("Night routine 1. walnut scrub 2. retinol serum 3. moisturizer", "retinoid_scrub"),
        ("Night routine 1. glycolic toner 2. vitamin c serum 3. benzoyl peroxide gel 4. moisturizer", "actives_overload"),
        ("Night routine 1. cleanser 2. retinol serum", "no_moisturizer_after_actives"),
        ("Night routine 1. glycolic toner with fragrance 2. moisturizer", "fragrance_alcohol_actives"),
        ("AM routine 1. cleanser 2. spf 50 sunscreen 3. vitamin c serum", "spf_not_last"),
        ("Damaged peeling nails 1. heavy buff with e-file 2. polish", "nail_over_buffing"),
        ("Nail removal 1. acetone soak 15 min 2. buff 3. base coat", "nail_acetone_dehydration"),
        ("Gel manicure 1. push back cuticles 2. gel color, cure 60 sec 3. top coat, cure 60 sec", "gel_without_base"),
        ("Gel nails 1. base coat 2. gel color 3. top coat", "gel_uncured"),
        ("Brittle weak nails fix 1. formaldehyde nail hardener 2. polish", "nail_hardener_damaged"),
        ("Wash day 1. shampoo 2. conditioner 3. blow dry 4. flat iron", "hair_heat_no_protectant"),
        ("Hair bleach day 1. bleach lightener on roots 2. shampoo 3. conditioner", "hair_bleach_no_bond"),
        ("Color treated hair wash day 1. clarifying shampoo with sulfates 2. conditioner", "hair_sulfate_color"),
        ("Hair repair wash day 1. keratin shampoo 2. protein hair mask 3. conditioner", "hair_protein_overload")
    ])
    func everyRuleFires(caption: String, ruleID: String) {
        let result = analyzer.analyze(text: caption)
        #expect(result.hasConflict(ruleID), "\(ruleID) not detected; got \(result.conflicts.map(\.ruleID)) for \(caption)")
    }

    @Test("Negations like sulfate-free and non-acetone don't trigger rules")
    func negationsAreIgnored() {
        let hair = analyzer.analyze(text: "Color treated wash day 1. sulfate-free shampoo 2. conditioner")
        #expect(!hair.hasConflict("hair_sulfate_color"))
        let nails = analyzer.analyze(text: "Nail reset 1. non-acetone remover 2. base coat 3. cuticle oil")
        #expect(!nails.hasConflict("nail_acetone_dehydration"))
    }

    @Test("All six viral demo routines parse into clean, high-harmony routines")
    func demoRoutinesParse() {
        #expect(DemoRoutines.all.count == 6)
        for demo in DemoRoutines.all {
            let result = DemoRoutines.analysis(for: demo)
            #expect(result.steps.count >= 4, "\(demo.title) only parsed \(result.steps.count) steps")
            #expect(result.category == demo.category)
            #expect(result.conflicts.filter { $0.severity == .high }.isEmpty, "\(demo.title): \(result.conflicts.map(\.ruleID))")
            #expect(result.harmonyScore >= 75, "\(demo.title) scored \(result.harmonyScore)")
        }
    }

    @Test("Shelf scan sorts products into canonical order and checks clashes")
    func shelfScan() {
        let result = analyzer.analyzeShelf(productNames: DemoRoutines.sampleShelfProducts, preferredCategory: .am)
        #expect(result.platform == .shelfScan)
        #expect(result.steps.first?.kind == .cleanser)
        #expect(result.steps.last?.kind == .spf)
        #expect(result.hasConflict("retinoid_aha_bha"))
        #expect(!result.hasConflict("missing_am_spf"))
    }

    @Test("OCR line filtering keeps likely product names")
    func ocrFiltering() {
        let lines = ["GLOW LAB", "Hyaluronic Acid Serum", "50 ml / 1.7 fl oz", "Gentle Foaming Cleanser", "Made in Korea"]
        #expect(analyzer.productNames(fromOCR: lines) == ["Hyaluronic Acid Serum", "Gentle Foaming Cleanser"])
    }

    @Test("Detects TikTok, Instagram, YouTube Shorts and web links")
    func platformDetection() throws {
        #expect(SocialPlatform.detect(try #require(URL(string: "https://vm.tiktok.com/ZMabc123/"))) == .tiktok)
        #expect(SocialPlatform.detect(try #require(URL(string: "https://www.instagram.com/reel/C1abcDEF/"))) == .instagram)
        #expect(SocialPlatform.detect(try #require(URL(string: "https://youtube.com/shorts/abc123"))) == .youtubeShorts)
        #expect(SocialPlatform.detect(try #require(URL(string: "https://youtu.be/abc123"))) == .youtubeShorts)
        #expect(SocialPlatform.detect(try #require(URL(string: "https://example.com/blog"))) == .web)
    }

    @Test("Clipboard link detector finds the first URL in shared text")
    func linkDetector() {
        let shared = "omg this routine 😍 https://www.tiktok.com/@glow/video/123?is_from_webapp=1 #skincare"
        #expect(LinkDetector.firstURL(in: shared)?.host == "www.tiktok.com")
        #expect(LinkDetector.firstURL(in: "no links here") == nil)
        #expect(LinkDetector.isSocialRoutineLink(URL(string: "https://www.instagram.com/reel/x")!))
    }

    @Test("Reads captions from Open Graph tags")
    func openGraph() {
        let html = #"<html><head><meta property="og:title" content="Glow"><meta property="og:description" content="AM routine 1. cleanser 2. vitamin C &amp; SPF"></head></html>"#
        #expect(SmartRoutineAnalyzer.parseOpenGraphDescription(html: html) == "AM routine 1. cleanser 2. vitamin C & SPF")
        let reversed = #"<meta content="PM: retinol then moisturizer" name="description">"#
        #expect(SmartRoutineAnalyzer.parseOpenGraphDescription(html: reversed) == "PM: retinol then moisturizer")
        #expect(SmartRoutineAnalyzer.parseOpenGraphDescription(html: "<html></html>") == nil)
    }

    @Test("Link-only imports fall back to a matching starter routine")
    func fallbackCaption() throws {
        let nailURL = try #require(URL(string: "https://www.tiktok.com/@mani/video/1?q=nail-prep"))
        #expect(SmartRoutineAnalyzer.fallbackCaption(for: nailURL) == DemoRoutines.nailPrep.caption)
    }
}

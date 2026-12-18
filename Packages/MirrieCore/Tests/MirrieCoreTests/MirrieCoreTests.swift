import Foundation
import MirrieCore
import SwiftData
import Testing

@Suite("MirrieCore Peach Glaze 3D Suite")
struct MirrieCoreTestSuite {
    private let engine = IngredientAndRoutineEngine()

    // Test 1: Skincare Retinoid + AHA clash detection & 4-night skin-cycle auto-fix
    @Test("Test 1: Detects Retinoid + AHA clash and generates 4-night skin-cycle auto-fix")
    func testRetinoidAHAClashAndFourNightCycle() {
        let steps = [
            ParsedStepDraft(order: 1, title: "Cleanse", productName: "Amino Cloud Cleanser", dosage: "1 pump"),
            ParsedStepDraft(order: 2, title: "AHA Toner", productName: "Glycolic Acid 7% Toner", dosage: "3 drops", activeIngredient: "Glycolic Acid", concentration: "7%"),
            ParsedStepDraft(order: 3, title: "Retinal Serum", productName: "Encapsulated Retinal 0.1%", dosage: "pea-size", activeIngredient: "Retinal", concentration: "0.1%"),
            ParsedStepDraft(order: 4, title: "Seal", productName: "Triple Ceramide Cream", dosage: "1 scoop", activeIngredient: "Ceramides")
        ]

        let report = engine.analyze(steps: steps, domain: .skincare, timeSlot: .pm)
        #expect(report.hasClashes == true)
        #expect(report.interactions.contains { $0.severity == .clash && $0.ingredientA == "Retinoid" && $0.ingredientB.contains("AHA") })
        #expect(report.suggestedFourNightCycle.count == 4)
        #expect(report.suggestedFourNightCycle[0].label.contains("Exfoliation"))
        #expect(report.suggestedFourNightCycle[1].label.contains("Retinoid"))
        #expect(report.suggestedFourNightCycle[2].label.contains("Recovery"))
        #expect(report.suggestedFourNightCycle[3].label.contains("Recovery"))
    }

    // Test 2: Benzoyl Peroxide + Tretinoin / L-Ascorbic Acid + Copper Peptide conflict rules
    @Test("Test 2: Detects Benzoyl Peroxide + Tretinoin and L-Ascorbic Acid + Copper Peptides clashes")
    func testBPOAndCopperPeptideConflicts() {
        let bpoTret = engine.checkTwoProducts(
            productA: "Benzoyl Peroxide 5% Gel",
            productB: "Tretinoin 0.05% Cream"
        )
        #expect(bpoTret.contains { $0.severity == .clash && $0.ingredientA == "Benzoyl Peroxide" })

        let vitCCopper = engine.checkTwoProducts(
            productA: "L-Ascorbic Acid 15% Vitamin C Serum",
            productB: "Copper Peptides GHK-Cu 1% Serum"
        )
        #expect(vitCCopper.contains { $0.severity == .clash && $0.ingredientA == "L-Ascorbic Acid" && $0.ingredientB == "Copper Peptides" })
    }

    // Test 3: Missing AM SPF alert when photosensitizing actives are present
    @Test("Test 3: Flags missing AM SPF alert when photosensitizing actives are present")
    func testMissingAMSPFAlert() {
        let noSPFSteps = [
            ParsedStepDraft(order: 1, title: "Glycolic Toner", productName: "Glycolic Acid 7%", dosage: "3 drops", activeIngredient: "Glycolic Acid"),
            ParsedStepDraft(order: 2, title: "Moisturizer", productName: "Ceramide Cream", dosage: "1 scoop", activeIngredient: "Ceramides")
        ]
        let missingReport = engine.analyze(steps: noSPFSteps, domain: .skincare, timeSlot: .am)
        #expect(missingReport.missingAMSPFAlert != nil)

        let withSPFSteps = noSPFSteps + [
            ParsedStepDraft(order: 3, title: "Sunscreen", productName: "Broad-Spectrum SPF 50 Fluid", dosage: "2 fingers", activeIngredient: "Broad-Spectrum SPF")
        ]
        let safeReport = engine.analyze(steps: withSPFSteps, domain: .skincare, timeSlot: .am)
        #expect(safeReport.missingAMSPFAlert == nil)
    }

    // Test 4: TikTok / Reels / Shorts messy caption breakdown into ordered skincare, hair, and nail steps
    @Test("Test 4: Parses messy TikTok, Reels, and Shorts captions across skincare, hair, and nails")
    func testSocialCaptionMultiDomainBreakdown() {
        let skincare = engine.parseSocialCaption(
            urlString: "https://www.tiktok.com/@glowlab/video/123",
            caption: "1. Gentle Cleanser 2. Glycolic Acid 7% Toner 3. Retinal 0.1% Serum 4. Ceramide Cream"
        )
        #expect(skincare.platform == "TikTok")
        #expect(skincare.domain == .skincare)
        #expect(skincare.steps.count == 4)
        #expect(skincare.report.hasClashes == true)

        let hair = engine.parseSocialCaption(
            urlString: "https://www.instagram.com/reel/washday/",
            caption: "Wash day: 1. Clarifying shampoo 60s • 2. Bond builder mask 4 min • 3. Heat protectant mist"
        )
        #expect(hair.platform == "Instagram Reels")
        #expect(hair.domain == .hair)
        #expect(hair.timeSlot == .washDay)
        #expect(hair.steps.count == 3)
        #expect(hair.steps[1].waitSeconds == 240)

        let nails = engine.parseSocialCaption(
            urlString: "https://youtube.com/shorts/biabnails",
            caption: "1. Nail prep dehydrator 15s -> 2. BIAB gel overlay 60s LED cure -> 3. Mirror top coat 60s LED cure + cuticle oil"
        )
        #expect(nails.platform == "YouTube Shorts")
        #expect(nails.domain == .nails)
        #expect(nails.timeSlot == .nailSession)
        #expect(nails.steps.count == 3)
        #expect(nails.steps[1].waitSeconds == 60)
    }

    // Test 5: Shared App Group SwiftData save & fetch parity between MirrieShareExtension and MirrieApp
    @Test("Test 5: Shared App Group SwiftData store parity between ShareExtension and MirrieApp")
    func testSharedAppGroupSwiftDataParity() throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("mirrie-parity-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tempDir) }

        // Writer context simulating MirrieShareExtension
        let writerContainer = try MirrieModelContainer.makeShared(customDirectory: tempDir)
        let writerContext = ModelContext(writerContainer)
        let sharedRoutine = Routine(
            title: "Shared TikTok Glass Routine",
            domain: .skincare,
            timeSlot: .pm,
            sourcePlatform: "TikTok",
            creatorHandle: "@glaze.creator"
        )
        sharedRoutine.steps = [
            RoutineStep(orderIndex: 1, title: "Cleanse", productName: "Amino Cloud Cleanser", dosage: "1 pump", routine: sharedRoutine),
            RoutineStep(orderIndex: 2, title: "Retinal", productName: "Retinal 0.1%", dosage: "pea-size", activeIngredient: "Retinal", concentration: "0.1%", routine: sharedRoutine)
        ]
        writerContext.insert(sharedRoutine)
        try writerContext.save()

        // Reader context simulating MirrieApp launching after Share Extension finishes
        let readerContainer = try MirrieModelContainer.makeShared(customDirectory: tempDir)
        let readerContext = ModelContext(readerContainer)
        let fetched = try readerContext.fetch(FetchDescriptor<Routine>())
        #expect(fetched.count == 1)
        #expect(fetched[0].title == "Shared TikTok Glass Routine")
        #expect(fetched[0].sortedSteps.count == 2)
        #expect(fetched[0].sortedSteps[1].concentration == "0.1%")
    }

    // Test 6: MonetizationCoordinator entitlement state & 6-character Web-to-App pairing code validation
    @Test("Test 6: MonetizationCoordinator entitlement state and 6-char Web-to-App pairing code")
    @MainActor
    func testMonetizationCoordinatorPairingAndEntitlements() async {
        let coordinator = MonetizationCoordinator()
        #expect(coordinator.isProUnlocked == false)
        #expect(coordinator.isValidPairingCodeFormat("GLAZE1") == true)
        #expect(coordinator.isValidPairingCodeFormat("BAD!") == false)
        #expect(coordinator.isValidPairingCodeFormat("12345") == false)

        let invalid = await coordinator.claimWebPairingCode("NOPE99")
        #expect(invalid.valid == false)
        #expect(coordinator.isProUnlocked == false)

        let valid = await coordinator.claimWebPairingCode("glaze1")
        #expect(valid.valid == true)
        #expect(valid.rcAppUserId == "web_user_glaze_001")
        #expect(coordinator.isProUnlocked == true)
        #expect(coordinator.activePlan == .annual)

        var fallbackTriggered = false
        coordinator.registerPlacement(BrandConfig.onboardingPaywallPlacement) {
            fallbackTriggered = true
        }
        #expect(coordinator.lastRegisteredPlacement == "onboarding_hard_paywall")
        #expect(fallbackTriggered == true)
    }
}

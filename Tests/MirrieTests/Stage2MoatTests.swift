import Foundation
import Testing
@testable import Mirrie

@Suite("Stage 2 iOS 26 Moat Upgrades", .serialized)
@MainActor
struct Stage2MoatTests {
    @Test("FoundationModelAnalyzer merges EAN/UPC barcodes and falls back cleanly when Apple Intelligence is unavailable")
    func foundationModelFallbackAndBarcodeLookup() async {
        let cleanser = CosmeticBarcodeCatalog.lookup(barcode: "3606000537750")
        let glycolic = CosmeticBarcodeCatalog.lookup(barcode: "0769915193527")
        let retinol = CosmeticBarcodeCatalog.lookup(barcode: "3337875731072")
        let normalizedUPC = CosmeticBarcodeCatalog.lookup(barcode: "769915193527")

        #expect(cleanser?.brand == "CeraVe")
        #expect(glycolic?.ingredients.contains(.aha) == true)
        #expect(retinol?.ingredients.contains(.retinoid) == true)
        #expect(normalizedUPC?.id == glycolic?.id)

        let outcome = await FoundationModelAnalyzer().analyze(
            rawText: "",
            barcodes: ["3606000537750", "0769915193527", "3337875731072", "3606000537439"],
            platform: .shelfScan
        )
        #expect(outcome.matchedBarcodes.count == 4)
        #expect(outcome.analysis.steps.count >= 4)
        #expect(outcome.analysis.conflicts.contains { $0.ruleID == "retinoid_aha_bha" })
    }

    @Test("RoutineShareCodec round-trips mirrie://share?payload=... compressed links")
    func shareDeepLinkRoundTrip() throws {
        let payload = SharedRoutinePayload(
            title: "PM Retinol & Barrier Sandwich",
            categoryRaw: "pm",
            creator: "@dermdoctor",
            steps: [
                .init(title: "Cloud Milk Cleanser", dosage: "1 Pump", waitSeconds: 0),
                .init(title: "Encapsulated Retinol 0.5%", dosage: "1 Pea-Size Drop", waitSeconds: 45),
                .init(title: "Ceramide Barrier Cream", dosage: "Almond Dab", waitSeconds: 0)
            ]
        )

        let url = try #require(RoutineShareCodec.encodeShareURL(payload))
        #expect(url.scheme == "mirrie")
        #expect(url.host == "share")

        let decoded = try #require(RoutineShareCodec.decodeShareURL(url))
        #expect(decoded == payload)

        let caption = RoutineShareCodec.captionText(from: decoded)
        #expect(caption.contains("Encapsulated Retinol 0.5%"))
        #expect(caption.contains("wait 45 sec"))
    }

    @Test("RoutineShareCodec decodes mirrie://onboarding?preset=... JSON and query fallbacks")
    func onboardingPresetDecoding() throws {
        let preset = OnboardingPresetPayload(
            goals: ["Glass Skin", "Healthy Nails"],
            sensitivity: "Sensitive",
            timeBudget: "5 min Ritual",
            products: ["Glycolic Acid 7%", "Retinol 0.5%", "Ceramide Cream"],
            harmonyScore: 72,
            clashSummary: "AHA + Retinol clash detected"
        )

        let url = try #require(RoutineShareCodec.encodeOnboardingPresetURL(preset))
        let decoded = try #require(RoutineShareCodec.decodeOnboardingPresetURL(url))
        #expect(decoded == preset)

        let queryURL = try #require(URL(string: "mirrie://onboarding?goals=Glass+Skin&sensitivity=Sensitive&score=74&products=Retinol,AHA"))
        let fallbackDecoded = try #require(RoutineShareCodec.decodeOnboardingPresetURL(queryURL))
        #expect(fallbackDecoded.harmonyScore == 74)
        #expect(fallbackDecoded.products.count == 2)
    }

    @Test("WidgetIntentCoordinator mutates SharedAppGroupStore snapshot and launch flags")
    func widgetIntentMutations() {
        let initial = WidgetSnapshot(
            streak: 10,
            freezeShields: 2,
            hydration: 0.70,
            actives: 0.70,
            barrier: 0.80,
            harmonyScore: 80,
            nextRoutineTitle: "PM Retinol",
            completedToday: false,
            updatedAt: Date()
        )
        SharedAppGroupStore.saveSnapshot(initial)

        let logged = WidgetIntentCoordinator.logQuickRoutine()
        #expect(logged.completedToday == true)
        #expect(logged.streak == 11)
        #expect(logged.harmonyScore >= 96)
        #expect(WidgetIntentCoordinator.consumePendingQuickLogCount() >= 1)

        WidgetIntentCoordinator.markStartNextRoutineRequested()
        #expect(WidgetIntentCoordinator.consumePendingLaunchAction() == "play-next")
        #expect(WidgetIntentCoordinator.consumePendingLaunchAction() == nil)
    }

    @Test("GlowTimelapseStore seeds valid frames and exporter rejects empty frame lists")
    func timelapseStoreAndValidation() async {
        let frames = GlowTimelapseStore.ensureDemoFrames(streak: 14, harmonyScore: 96)
        #expect(frames.count >= 4)
        for frame in frames {
            let url = GlowTimelapseStore.imageURL(for: frame)
            #expect(FileManager.default.fileExists(atPath: url.path))
        }

        let config = TimelapseExportConfig(streakDays: 14, harmonyScore: 96, routineTitle: "Glass Skin")
        do {
            _ = try await GlowTimelapseExporter().exportReel(imageURLs: [], config: config)
            Issue.record("Expected empty frames export to throw GlowTimelapseExportError.noFramesAvailable")
        } catch {
            #expect(error is GlowTimelapseExportError)
        }
    }
}

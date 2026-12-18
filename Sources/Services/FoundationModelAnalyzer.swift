import CoreGraphics
import Foundation
import Vision
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Result of an on-device product barcode lookup (EAN-13 / UPC-A).
struct DetectedBarcodeProduct: Identifiable, Hashable, Sendable {
    let id: String
    let barcode: String
    let brand: String
    let productName: String
    let stepKind: StepKind
    let ingredients: [IngredientFamily]
    let dosageHint: String
    let notes: String
}

/// Offline cosmetic barcode catalog for instant zero-latency EAN/UPC scanning.
enum CosmeticBarcodeCatalog {
    static let entries: [String: DetectedBarcodeProduct] = [
        "3606000537750": DetectedBarcodeProduct(
            id: "cerave-foaming",
            barcode: "3606000537750",
            brand: "CeraVe",
            productName: "Foaming Facial Cleanser",
            stepKind: .cleanser,
            ingredients: [.ceramide, .niacinamide],
            dosageHint: "1 Pump",
            notes: "Gentle pH-balanced cleanser with ceramides & niacinamide."
        ),
        "0769915193527": DetectedBarcodeProduct(
            id: "to-glycolic-7",
            barcode: "0769915193527",
            brand: "The Ordinary",
            productName: "Glycolic Acid 7% Exfoliating Toner",
            stepKind: .toner,
            ingredients: [.aha],
            dosageHint: "1 Cotton Pad",
            notes: "Strong AHA — avoid stacking on the same night as Retinoids."
        ),
        "3337875731072": DetectedBarcodeProduct(
            id: "lrp-retinol-b3",
            barcode: "3337875731072",
            brand: "La Roche-Posay",
            productName: "Retinol B3 Serum",
            stepKind: .treatment,
            ingredients: [.retinoid, .niacinamide],
            dosageHint: "1 Pea-Size Drop",
            notes: "Evening retinoid — allow 45s dry-down before barrier cream."
        ),
        "8809598453234": DetectedBarcodeProduct(
            id: "cosrx-snail-96",
            barcode: "8809598453234",
            brand: "COSRX",
            productName: "Advanced Snail 96 Mucin Essence",
            stepKind: .serum,
            ingredients: [.humectant],
            dosageHint: "2 Pumps",
            notes: "Deep hydration booster — safe with all actives."
        ),
        "8809738312537": DetectedBarcodeProduct(
            id: "boj-relief-sun",
            barcode: "8809738312537",
            brand: "Beauty of Joseon",
            productName: "Relief Sun Rice + Probiotics SPF 50+",
            stepKind: .spf,
            ingredients: [.spf, .niacinamide],
            dosageHint: "2 Finger Lengths",
            notes: "Dewy daytime broad-spectrum UV protection."
        ),
        "0655439070010": DetectedBarcodeProduct(
            id: "paulas-choice-bha",
            barcode: "0655439070010",
            brand: "Paula's Choice",
            productName: "2% BHA Liquid Exfoliant",
            stepKind: .toner,
            ingredients: [.bha],
            dosageHint: "3–4 Drops",
            notes: "Salicylic acid pore refiner — alternate nights with Retinol."
        ),
        "0094922854117": DetectedBarcodeProduct(
            id: "cnd-solar-oil",
            barcode: "0094922854117",
            brand: "CND",
            productName: "SolarOil Nail & Cuticle Care",
            stepKind: .nailOil,
            ingredients: [.cuticleOil],
            dosageHint: "1 Drop / Nail",
            notes: "Jojoba + vitamin E cuticle conditioner for flexible nails."
        ),
        "0854102006732": DetectedBarcodeProduct(
            id: "mielle-rosemary",
            barcode: "0854102006732",
            brand: "Mielle Organics",
            productName: "Rosemary Mint Scalp & Hair Oil",
            stepKind: .hairOil,
            ingredients: [.hairOil],
            dosageHint: "Half Dropper",
            notes: "Pre-wash scalp massage oil — leave 15 min before shampoo."
        ),
        "3606000537439": DetectedBarcodeProduct(
            id: "cerave-moisturizing-cream",
            barcode: "3606000537439",
            brand: "CeraVe",
            productName: "Moisturizing Barrier Cream",
            stepKind: .moisturizer,
            ingredients: [.ceramide, .humectant],
            dosageHint: "Almond-Size Dab",
            notes: "Triple ceramide barrier sandwich seal."
        ),
        "0360597262271": DetectedBarcodeProduct(
            id: "skinceuticals-ce-ferulic",
            barcode: "0360597262271",
            brand: "SkinCeuticals",
            productName: "C E Ferulic 15% Vitamin C Serum",
            stepKind: .serum,
            ingredients: [.vitaminC],
            dosageHint: "4–5 Drops",
            notes: "AM antioxidant serum — wait 60s before SPF."
        )
    ]

    static func lookup(barcode: String) -> DetectedBarcodeProduct? {
        let digits = barcode.filter(\.isNumber)
        if let exact = entries[digits] {
            return exact
        }
        // Normalize 12-digit UPC-A to 13-digit EAN-13 with leading zero
        if digits.count == 12, let ean = entries["0" + digits] {
            return ean
        }
        if digits.count == 13, digits.hasPrefix("0"), let upc = entries[String(digits.dropFirst())] {
            return upc
        }
        return nil
    }

    static var demoShelfBarcodes: [DetectedBarcodeProduct] {
        ["3606000537750", "0769915193527", "3337875731072", "3606000537439"].compactMap { entries[$0] }
    }
}

/// On-device Vision EAN/UPC barcode + OCR scanner helper.
struct VisionBarcodeScanner: Sendable {
    func detectBarcodes(in cgImage: CGImage) async -> [String] {
        await Task.detached(priority: .userInitiated) {
            let request = VNDetectBarcodesRequest()
            request.symbologies = [.ean13, .ean8, .upce, .code128, .qr]
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
                let payloads = (request.results ?? []).compactMap(\.payloadStringValue)
                return Array(Set(payloads)).sorted()
            } catch {
                return []
            }
        }.value
    }

    func lookupProducts(barcodes: [String]) -> [DetectedBarcodeProduct] {
        barcodes.compactMap { CosmeticBarcodeCatalog.lookup(barcode: $0) }
    }
}

/// iOS 26 FoundationModels on-device analyzer with automatic graceful fallback to SmartRoutineAnalyzer.
struct FoundationModelAnalyzer: Sendable {
    private let fallback = SmartRoutineAnalyzer()

    enum EngineUsed: String, Sendable {
        case appleFoundationModels = "Apple Intelligence (On-Device)"
        case deterministicFallback = "Mirrie Local Analyzer"
    }

    struct ExtractionOutcome: Sendable {
        let analysis: RoutineAnalysis
        let engine: EngineUsed
        let matchedBarcodes: [DetectedBarcodeProduct]
    }

    /// Returns true only when running on iOS 26+ with an available on-device SystemLanguageModel.
    static var isOnDeviceModelAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            if case .available = SystemLanguageModel.default.availability {
                return true
            }
        }
        #endif
        return false
    }

    /// Analyzes messy TikTok captions, OCR ingredient text, and optional scanned barcodes.
    func analyze(
        rawText: String,
        barcodes: [String] = [],
        sourceURL: String? = nil,
        platform: SocialPlatform = .shelfScan
    ) async -> ExtractionOutcome {
        let matched = VisionBarcodeScanner().lookupProducts(barcodes: barcodes)
        let combinedInput = Self.merge(rawText: rawText, matchedBarcodes: matched)

        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), Self.isOnDeviceModelAvailable {
            if let refined = await refineWithFoundationModel(input: combinedInput) {
                let analysis = fallback.analyze(text: refined, sourceURL: sourceURL.flatMap { URL(string: $0) }, platform: platform)
                return ExtractionOutcome(
                    analysis: analysis,
                    engine: .appleFoundationModels,
                    matchedBarcodes: matched
                )
            }
        }
        #endif

        let analysis = fallback.analyze(text: combinedInput, sourceURL: sourceURL.flatMap { URL(string: $0) }, platform: platform)
        return ExtractionOutcome(
            analysis: analysis,
            engine: .deterministicFallback,
            matchedBarcodes: matched
        )
    }

    static func merge(rawText: String, matchedBarcodes: [DetectedBarcodeProduct]) -> String {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !matchedBarcodes.isEmpty else { return trimmed }
        let barcodeLines = matchedBarcodes.enumerated().map { index, item in
            "\(index + 1). \(item.brand) \(item.productName)"
        }.joined(separator: "\n")
        if trimmed.isEmpty {
            return "Scanned Shelf Routine\n" + barcodeLines
        }
        return trimmed + "\n" + barcodeLines
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private func refineWithFoundationModel(input: String) async -> String? {
        let prompt = """
        Clean this messy skincare, haircare, or nail-care routine text into a concise numbered list (1. Product Name, optional wait timer in seconds). Preserve all active ingredients (Retinol, AHA, BHA, Vitamin C, Benzoyl Peroxide, SPF, Ceramides, Cuticle Oil). Do not add commentary.

        Input:
        \(input.prefix(1200))
        """
        do {
            let session = LanguageModelSession()
            let response = try await session.respond(to: prompt)
            let cleaned = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
            return cleaned.isEmpty ? nil : cleaned
        } catch {
            return nil
        }
    }
    #endif
}

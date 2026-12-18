import Foundation

public enum ConflictSeverity: String, Codable, Sendable {
    case clash
    case caution
    case synergy
}

public struct IngredientInteraction: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let severity: ConflictSeverity
    public let ingredientA: String
    public let ingredientB: String
    public let summary: String
    public let recommendation: String

    public init(
        severity: ConflictSeverity,
        ingredientA: String,
        ingredientB: String,
        summary: String,
        recommendation: String
    ) {
        self.id = "\(severity.rawValue):\(ingredientA.lowercased())+\(ingredientB.lowercased())"
        self.severity = severity
        self.ingredientA = ingredientA
        self.ingredientB = ingredientB
        self.summary = summary
        self.recommendation = recommendation
    }
}

public struct ParsedStepDraft: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let order: Int
    public let title: String
    public let productName: String
    public let dosage: String
    public let activeIngredient: String?
    public let concentration: String?
    public let waitSeconds: Int
    public let notes: String

    public init(
        id: UUID = UUID(),
        order: Int,
        title: String,
        productName: String,
        dosage: String,
        activeIngredient: String? = nil,
        concentration: String? = nil,
        waitSeconds: Int = 0,
        notes: String = ""
    ) {
        self.id = id
        self.order = order
        self.title = title
        self.productName = productName
        self.dosage = dosage
        self.activeIngredient = activeIngredient
        self.concentration = concentration
        self.waitSeconds = waitSeconds
        self.notes = notes
    }
}

public struct SkinCycleNightPlan: Identifiable, Hashable, Sendable {
    public let id: Int
    public let nightNumber: Int
    public let label: String
    public let focus: String
    public let steps: [ParsedStepDraft]

    public init(nightNumber: Int, label: String, focus: String, steps: [ParsedStepDraft]) {
        self.id = nightNumber
        self.nightNumber = nightNumber
        self.label = label
        self.focus = focus
        self.steps = steps
    }
}

public struct RoutineAnalysisReport: Sendable {
    public let domain: RoutineDomain
    public let timeSlot: RoutineTimeSlot
    public let interactions: [IngredientInteraction]
    public let missingAMSPFAlert: String?
    public let suggestedFourNightCycle: [SkinCycleNightPlan]

    public var hasClashes: Bool {
        interactions.contains { $0.severity == .clash }
    }
}

public struct ParsedVideoRoutine: Sendable {
    public let title: String
    public let platform: String
    public let creatorHandle: String?
    public let domain: RoutineDomain
    public let timeSlot: RoutineTimeSlot
    public let steps: [ParsedStepDraft]
    public let report: RoutineAnalysisReport
}

public enum ActiveFamily: String, CaseIterable, Sendable {
    case retinoid
    case aha
    case bha
    case pha
    case benzoylPeroxide
    case lAscorbicAcid
    case copperPeptides
    case niacinamide
    case azelaicAcid
    case spf
    case ceramides
    case hyaluronicAcid
    case peptides
    case tranexamicAcid
    case kojicAcid
    case bakuchiol
    case sulfur
    case urea
}

/// Deterministic 60+ active ingredient interaction engine, 4-Night Skin-Cycling Auto-Fixer,
/// and multi-domain (skincare, hair, nails) social caption parser.
public struct IngredientAndRoutineEngine: Sendable {
    public init() {}

    /// 60+ recognized skincare active aliases mapped to canonical families.
    public static let activeAliasTable: [String: ActiveFamily] = [
        // Retinoids (10)
        "retinol": .retinoid, "retinal": .retinoid, "retinaldehyde": .retinoid,
        "tretinoin": .retinoid, "adapalene": .retinoid, "tazarotene": .retinoid,
        "granactive retinoid": .retinoid, "hydroxypinacolone retinoate": .retinoid,
        "retinyl palmitate": .retinoid, "trifarotene": .retinoid,
        // AHAs (9)
        "glycolic acid": .aha, "glycolic": .aha, "lactic acid": .aha, "lactic": .aha,
        "mandelic acid": .aha, "mandelic": .aha, "malic acid": .aha,
        "tartaric acid": .aha, "citric acid": .aha,
        // BHAs (5)
        "salicylic acid": .bha, "salicylic": .bha, "bha": .bha,
        "betaine salicylate": .bha, "willow bark": .bha,
        // PHAs (4)
        "gluconolactone": .pha, "lactobionic acid": .pha, "galactose": .pha, "pha": .pha,
        // Benzoyl Peroxide (3)
        "benzoyl peroxide": .benzoylPeroxide, "bpo": .benzoylPeroxide, "micronized benzoyl peroxide": .benzoylPeroxide,
        // Vitamin C / L-Ascorbic (7)
        "l-ascorbic acid": .lAscorbicAcid, "ascorbic acid": .lAscorbicAcid,
        "vitamin c": .lAscorbicAcid, "ethyl ascorbic acid": .lAscorbicAcid,
        "sodium ascorbyl phosphate": .lAscorbicAcid, "ascorbyl glucoside": .lAscorbicAcid,
        "thd ascorbate": .lAscorbicAcid,
        // Copper Peptides (4)
        "copper peptides": .copperPeptides, "copper peptide": .copperPeptides,
        "copper tripeptide-1": .copperPeptides, "ghk-cu": .copperPeptides,
        // Niacinamide & Brighteners (8)
        "niacinamide": .niacinamide, "vitamin b3": .niacinamide,
        "azelaic acid": .azelaicAcid, "azelaic": .azelaicAcid,
        "tranexamic acid": .tranexamicAcid, "kojic acid": .kojicAcid,
        "alpha arbutin": .kojicAcid, "licorice root": .tranexamicAcid,
        // Barrier & Hydrators (11)
        "ceramides": .ceramides, "ceramide np": .ceramides, "ceramide ap": .ceramides,
        "ceramide eop": .ceramides, "cholesterol": .ceramides, "panthenol": .ceramides,
        "centella asiatica": .ceramides, "madecassoside": .ceramides, "squalane": .ceramides,
        "hyaluronic acid": .hyaluronicAcid, "sodium hyaluronate": .hyaluronicAcid,
        // Peptides & Others (8)
        "matrixyl": .peptides, "argireline": .peptides, "peptides": .peptides,
        "bakuchiol": .bakuchiol, "sulfur": .sulfur, "urea": .urea,
        "spf": .spf, "sunscreen": .spf, "zinc oxide": .spf, "titanium dioxide": .spf,
        "broad-spectrum spf": .spf, "uv filter": .spf
    ]

    public func classifyActives(in text: String) -> Set<ActiveFamily> {
        let lower = text.lowercased()
        var found = Set<ActiveFamily>()
        for (alias, family) in Self.activeAliasTable {
            if lower.contains(alias) {
                found.insert(family)
            }
        }
        return found
    }

    public func analyze(
        steps: [ParsedStepDraft],
        domain: RoutineDomain = .skincare,
        timeSlot: RoutineTimeSlot = .pm
    ) -> RoutineAnalysisReport {
        guard domain == .skincare else {
            return RoutineAnalysisReport(
                domain: domain,
                timeSlot: timeSlot,
                interactions: [],
                missingAMSPFAlert: nil,
                suggestedFourNightCycle: []
            )
        }

        var families = Set<ActiveFamily>()
        for step in steps {
            let combined = [step.title, step.productName, step.activeIngredient ?? "", step.notes].joined(separator: " ")
            families.formUnion(classifyActives(in: combined))
        }

        var interactions: [IngredientInteraction] = []

        if families.contains(.retinoid) && families.contains(.aha) {
            interactions.append(
                IngredientInteraction(
                    severity: .clash,
                    ingredientA: "Retinoid",
                    ingredientB: "AHA Exfoliant",
                    summary: "Layering Retinoids with AHAs (Glycolic/Lactic) in the same session disrupts the lipid barrier.",
                    recommendation: "Use 1-Tap 4-Night Skin Cycling: Night 1 Exfoliation, Night 2 Retinoid, Nights 3–4 Barrier Recovery."
                )
            )
        }

        if families.contains(.retinoid) && families.contains(.bha) {
            interactions.append(
                IngredientInteraction(
                    severity: .clash,
                    ingredientA: "Retinoid",
                    ingredientB: "Salicylic Acid (BHA)",
                    summary: "Combining BHA with a leave-on Retinoid amplifies peeling and reactive stinging.",
                    recommendation: "Move BHA to AM or alternate nights in a 4-night cycle."
                )
            )
        }

        if families.contains(.benzoylPeroxide) && families.contains(.retinoid) {
            interactions.append(
                IngredientInteraction(
                    severity: .clash,
                    ingredientA: "Benzoyl Peroxide",
                    ingredientB: "Retinoid (Tretinoin/Retinol)",
                    summary: "Benzoyl Peroxide oxidizes Tretinoin and Retinol on contact, reducing efficacy and spiking dryness.",
                    recommendation: "Keep Benzoyl Peroxide in AM wash and Retinoid in PM."
                )
            )
        }

        if families.contains(.lAscorbicAcid) && families.contains(.copperPeptides) {
            interactions.append(
                IngredientInteraction(
                    severity: .clash,
                    ingredientA: "L-Ascorbic Acid",
                    ingredientB: "Copper Peptides",
                    summary: "Low-pH L-Ascorbic Acid chelates and destabilizes Copper Peptides (GHK-Cu).",
                    recommendation: "Apply L-Ascorbic Acid in AM and Copper Peptides in PM."
                )
            )
        }

        if families.contains(.aha) && families.contains(.lAscorbicAcid) {
            interactions.append(
                IngredientInteraction(
                    severity: .caution,
                    ingredientA: "AHA",
                    ingredientB: "L-Ascorbic Acid",
                    summary: "Stacking two low-pH acids increases stinging on reactive skin.",
                    recommendation: "Keep L-Ascorbic Acid for AM and AHAs for PM exfoliation night."
                )
            )
        }

        if families.contains(.retinoid) && families.contains(.ceramides) {
            interactions.append(
                IngredientInteraction(
                    severity: .synergy,
                    ingredientA: "Retinoid",
                    ingredientB: "Ceramides",
                    summary: "Ceramides buffer retinoid dryness and reinforce stratum corneum lipids.",
                    recommendation: "Great pairing — seal your retinoid with ceramide cream."
                )
            )
        }

        if families.contains(.lAscorbicAcid) && families.contains(.spf) {
            interactions.append(
                IngredientInteraction(
                    severity: .synergy,
                    ingredientA: "L-Ascorbic Acid",
                    ingredientB: "Broad-Spectrum SPF",
                    summary: "Antioxidant Vitamin C boosts daytime photoprotection under SPF.",
                    recommendation: "Ideal AM glass-skin foundation."
                )
            )
        }

        let hasPhotosensitizer = families.contains(.retinoid) || families.contains(.aha) || families.contains(.bha) || families.contains(.benzoylPeroxide)
        let missingSPFAlert: String?
        if hasPhotosensitizer && !families.contains(.spf) {
            missingSPFAlert = "Photosensitizing actives detected without Broad-Spectrum SPF 30+. Add AM SPF to protect your barrier and results."
        } else {
            missingSPFAlert = nil
        }

        let cycle = interactions.contains(where: { $0.severity == .clash })
            ? buildFourNightSkinCycle(from: steps)
            : []

        return RoutineAnalysisReport(
            domain: domain,
            timeSlot: timeSlot,
            interactions: interactions,
            missingAMSPFAlert: missingSPFAlert,
            suggestedFourNightCycle: cycle
        )
    }

    public func checkTwoProducts(productA: String, productB: String) -> [IngredientInteraction] {
        let draftA = ParsedStepDraft(order: 1, title: productA, productName: productA, dosage: "2 drops")
        let draftB = ParsedStepDraft(order: 2, title: productB, productName: productB, dosage: "2 drops")
        return analyze(steps: [draftA, draftB], domain: .skincare, timeSlot: .pm).interactions
    }

    public func buildFourNightSkinCycle(from steps: [ParsedStepDraft]) -> [SkinCycleNightPlan] {
        let cleanser = steps.first { $0.productName.lowercased().contains("cleans") }
            ?? ParsedStepDraft(order: 1, title: "Velvet Cleanse", productName: "Amino Cloud Cleanser", dosage: "1 pump")
        let exfoliant = steps.first {
            let f = classifyActives(in: $0.productName + " " + ($0.activeIngredient ?? ""))
            return f.contains(.aha) || f.contains(.bha)
        } ?? ParsedStepDraft(order: 2, title: "AHA Glaze Toner", productName: "Glycolic Acid 7% Toner", dosage: "3 drops", activeIngredient: "Glycolic Acid", concentration: "7%", waitSeconds: 60)
        let retinoid = steps.first {
            let f = classifyActives(in: $0.productName + " " + ($0.activeIngredient ?? ""))
            return f.contains(.retinoid)
        } ?? ParsedStepDraft(order: 2, title: "Retinoid Night Serum", productName: "Encapsulated Retinal 0.1%", dosage: "pea-size", activeIngredient: "Retinal", concentration: "0.1%", waitSeconds: 90)
        let barrierCream = steps.first {
            let l = ($0.productName + " " + ($0.activeIngredient ?? "")).lowercased()
            return l.contains("ceramide") || l.contains("cream") || l.contains("moistur")
        } ?? ParsedStepDraft(order: 3, title: "Barrier Seal", productName: "Triple Ceramide Glaze Cream", dosage: "1 pearl scoop", activeIngredient: "Ceramides")
        let hydrator = ParsedStepDraft(order: 2, title: "Plumping Peptide Essence", productName: "Hyaluronic + Panthenol Glaze", dosage: "3 drops", activeIngredient: "Hyaluronic Acid")

        return [
            SkinCycleNightPlan(nightNumber: 1, label: "Night 1 · Exfoliation", focus: "Resurface pores & smooth texture", steps: [cleanser, exfoliant, barrierCream]),
            SkinCycleNightPlan(nightNumber: 2, label: "Night 2 · Retinoid", focus: "Cellular renewal without acid clash", steps: [cleanser, retinoid, barrierCream]),
            SkinCycleNightPlan(nightNumber: 3, label: "Night 3 · Recovery", focus: "Deep ceramide & peptide replenishment", steps: [cleanser, hydrator, barrierCream]),
            SkinCycleNightPlan(nightNumber: 4, label: "Night 4 · Recovery", focus: "Calm barrier before next cycle", steps: [cleanser, hydrator, barrierCream])
        ]
    }

    /// Parses messy TikTok, Instagram Reels, or YouTube Shorts captions into structured skincare, hair, or nail steps.
    public func parseSocialCaption(
        urlString: String? = nil,
        caption: String
    ) -> ParsedVideoRoutine {
        let lowerURL = (urlString ?? "").lowercased()
        let platform: String
        if lowerURL.contains("tiktok") { platform = "TikTok" }
        else if lowerURL.contains("instagram") || lowerURL.contains("instagr.am") { platform = "Instagram Reels" }
        else if lowerURL.contains("youtube") || lowerURL.contains("youtu.be") { platform = "YouTube Shorts" }
        else { platform = "INCI / Note" }

        let combinedLower = (caption + " " + lowerURL).lowercased()
        let domain: RoutineDomain
        let timeSlot: RoutineTimeSlot
        if combinedLower.contains("biab") || combinedLower.contains("led cure") || combinedLower.contains("cuticle") || combinedLower.contains("dehydrator") || combinedLower.contains("gel polish") || combinedLower.contains("nail") {
            domain = .nails
            timeSlot = .nailSession
        } else if combinedLower.contains("clarifying shampoo") || combinedLower.contains("wash day") || combinedLower.contains("bond builder") || combinedLower.contains("scalp serum") || combinedLower.contains("heat protectant") || combinedLower.contains("hair mask") {
            domain = .hair
            timeSlot = .washDay
        } else {
            domain = .skincare
            let looksAM = (combinedLower.contains("am ") || combinedLower.contains("morning") || combinedLower.contains("spf")) && !combinedLower.contains("retinol") && !combinedLower.contains("retinal")
            timeSlot = looksAM ? .am : .pm
        }

        let creatorHandle = extractCreatorHandle(from: caption + " " + (urlString ?? ""))

        let segments = caption
            .replacingOccurrences(of: "→", with: "\n")
            .replacingOccurrences(of: "|", with: "\n")
            .replacingOccurrences(of: "•", with: "\n")
            .components(separatedBy: .newlines)
            .flatMap { line -> [String] in
                // Split inline numbered sequences like "1. Foo 2. Bar 3. Baz"
                let pattern = #"(?=(?:\b\d+[\.\)]\s+))"#
                if let regex = try? NSRegularExpression(pattern: pattern) {
                    let ns = line as NSString
                    let matches = regex.matches(in: line, range: NSRange(location: 0, length: ns.length))
                    if matches.count >= 2 {
                        var parts: [String] = []
                        var last = 0
                        for m in matches {
                            if m.range.location > last {
                                parts.append(ns.substring(with: NSRange(location: last, length: m.range.location - last)))
                            }
                            last = m.range.location
                        }
                        parts.append(ns.substring(from: last))
                        return parts
                    }
                }
                return [line]
            }
            .map { raw -> String in
                raw.replacingOccurrences(of: #"^\s*(?:step\s*)?\d+[\.\)\-:]?\s*"#, with: "", options: [.regularExpression, .caseInsensitive])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { $0.count >= 4 && !$0.lowercased().hasPrefix("http") && !$0.hasPrefix("#") }

        var drafts: [ParsedStepDraft] = []
        for (idx, seg) in segments.prefix(7).enumerated() {
            let concentration = extractFirstMatch(in: seg, pattern: #"(\d+(?:\.\d+)?%)"#)
            let active = primaryActiveLabel(in: seg)
            let waitSec = extractWaitSeconds(in: seg, domain: domain, active: active)
            let dosage = inferDosage(for: seg, domain: domain)
            let title = active != nil ? "\(active!) Step" : String(seg.prefix(34))
            drafts.append(
                ParsedStepDraft(
                    order: idx + 1,
                    title: title,
                    productName: String(seg.prefix(64)),
                    dosage: dosage,
                    activeIngredient: active,
                    concentration: concentration,
                    waitSeconds: waitSec,
                    notes: waitSec > 0 ? "Timer ready: \(waitSec)s" : "Sculpted step from \(platform)"
                )
            )
        }

        if drafts.isEmpty {
            drafts = Self.defaultShowcaseSteps(for: domain)
        }

        let report = analyze(steps: drafts, domain: domain, timeSlot: timeSlot)
        let title: String
        switch domain {
        case .skincare: title = timeSlot == .am ? "AM Glass-Glaze Skincare" : "Glass Skin Night Routine"
        case .hair: title = "Glossy Hair Wash-Day Cycle"
        case .nails: title = "Peach Glaze Nail Studio"
        }

        return ParsedVideoRoutine(
            title: title,
            platform: platform,
            creatorHandle: creatorHandle,
            domain: domain,
            timeSlot: timeSlot,
            steps: drafts,
            report: report
        )
    }

    public static func defaultShowcaseSteps(for domain: RoutineDomain) -> [ParsedStepDraft] {
        switch domain {
        case .skincare:
            return [
                ParsedStepDraft(order: 1, title: "Velvet Cleanse", productName: "Amino Cloud Cleanser", dosage: "1 pump", waitSeconds: 0, notes: "Lukewarm rinse, pat skin damp."),
                ParsedStepDraft(order: 2, title: "AHA Glaze Toner", productName: "Glycolic Acid 7% Toning Glaze", dosage: "3 drops", activeIngredient: "Glycolic Acid", concentration: "7%", waitSeconds: 60, notes: "Allow 60s absorption."),
                ParsedStepDraft(order: 3, title: "Retinoid Night Serum", productName: "Encapsulated Retinal 0.1%", dosage: "pea-size", activeIngredient: "Retinal", concentration: "0.1%", waitSeconds: 90, notes: "Buffer with ceramide cream."),
                ParsedStepDraft(order: 4, title: "Barrier Seal", productName: "Triple Ceramide Glaze Cream", dosage: "1 pearl scoop", activeIngredient: "Ceramides", waitSeconds: 0, notes: "Locks in overnight hydration.")
            ]
        case .hair:
            return [
                ParsedStepDraft(order: 1, title: "Clarifying Cleanse", productName: "Salicylic 1.5% Scalp Clarifier", dosage: "1 coin-size", activeIngredient: "Salicylic Acid", concentration: "1.5%", waitSeconds: 60, notes: "Massage scalp for 60s."),
                ParsedStepDraft(order: 2, title: "Bond Builder Mask", productName: "Peptide Bond Repair Glaze", dosage: "2 pumps", activeIngredient: "Peptides", waitSeconds: 240, notes: "4-minute dwell on towel-dried lengths."),
                ParsedStepDraft(order: 3, title: "Heat Shield Mist", productName: "Silk Glaze Heat Protectant", dosage: "6 sprays", waitSeconds: 0, notes: "Comb through before blow-dry.")
            ]
        case .nails:
            return [
                ParsedStepDraft(order: 1, title: "Prep & Dehydrate", productName: "pH Balance Nail Dehydrator", dosage: "1 thin coat", waitSeconds: 15, notes: "Air dry until chalky matte."),
                ParsedStepDraft(order: 2, title: "BIAB Apex Overlay", productName: "Peach Glaze BIAB Builder Gel", dosage: "1 slip + apex", waitSeconds: 60, notes: "60s full LED cure."),
                ParsedStepDraft(order: 3, title: "Mirror Top Coat & Oil", productName: "Glass Glaze Top Coat + Jojoba Oil", dosage: "1 coat + 1 drop", waitSeconds: 60, notes: "60s LED cure, then massage cuticles.")
            ]
        }
    }

    private func primaryActiveLabel(in segment: String) -> String? {
        let lower = segment.lowercased()
        let ordered: [(String, String)] = [
            ("tretinoin", "Tretinoin"),
            ("retinal", "Retinal"),
            ("retinol", "Retinol"),
            ("adapalene", "Adapalene"),
            ("glycolic", "Glycolic Acid"),
            ("salicylic", "Salicylic Acid"),
            ("lactic", "Lactic Acid"),
            ("mandelic", "Mandelic Acid"),
            ("benzoyl peroxide", "Benzoyl Peroxide"),
            ("l-ascorbic", "L-Ascorbic Acid"),
            ("vitamin c", "L-Ascorbic Acid"),
            ("copper peptide", "Copper Peptides"),
            ("ghk-cu", "Copper Peptides"),
            ("niacinamide", "Niacinamide"),
            ("azelaic", "Azelaic Acid"),
            ("ceramide", "Ceramides"),
            ("hyaluronic", "Hyaluronic Acid"),
            ("spf", "Broad-Spectrum SPF"),
            ("sunscreen", "Broad-Spectrum SPF")
        ]
        for (needle, label) in ordered where lower.contains(needle) {
            return label
        }
        return nil
    }

    private func extractWaitSeconds(in segment: String, domain: RoutineDomain, active: String?) -> Int {
        if let mins = extractFirstMatch(in: segment, pattern: #"(\d+)\s*(?:min|mins|minute|minutes)\b"#), let val = Int(mins) {
            return val * 60
        }
        if let secs = extractFirstMatch(in: segment, pattern: #"(\d+)\s*(?:s|sec|secs|second|seconds)\b"#), let val = Int(secs) {
            return val
        }
        let lower = segment.lowercased()
        if domain == .nails {
            if lower.contains("flash") { return 10 }
            if lower.contains("cure") || lower.contains("led") || lower.contains("biab") || lower.contains("gel") { return 60 }
            return 15
        }
        if domain == .hair {
            if lower.contains("mask") || lower.contains("bond") { return 240 }
            return 0
        }
        if let active, ["Glycolic Acid", "Salicylic Acid", "Retinal", "Retinol", "Tretinoin", "L-Ascorbic Acid"].contains(active) {
            return 60
        }
        return 0
    }

    private func inferDosage(for segment: String, domain: RoutineDomain) -> String {
        let lower = segment.lowercased()
        switch domain {
        case .nails:
            if lower.contains("oil") { return "1 drop/nail" }
            if lower.contains("biab") || lower.contains("builder") { return "1 apex bead" }
            return "1 thin coat"
        case .hair:
            if lower.contains("shampoo") { return "1 coin-size" }
            if lower.contains("mist") || lower.contains("spray") { return "6 sprays" }
            return "2 pumps"
        case .skincare:
            if lower.contains("spf") || lower.contains("sunscreen") { return "2 fingers" }
            if lower.contains("cream") || lower.contains("balm") || lower.contains("retinal") || lower.contains("retinol") || lower.contains("tretinoin") { return "pea-size" }
            if lower.contains("cleans") { return "1 pump" }
            return "2–3 drops"
        }
    }

    private func extractCreatorHandle(from text: String) -> String? {
        guard let match = extractFirstMatch(in: text, pattern: #"(@[A-Za-z0-9._]{2,30})"#) else { return nil }
        return match
    }

    private func extractFirstMatch(in text: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        guard let match = regex.firstMatch(in: text, range: range), match.numberOfRanges > 1 else { return nil }
        return ns.substring(with: match.range(at: 1))
    }
}

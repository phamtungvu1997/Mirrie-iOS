import Foundation
import Vision

/// Mirrie's routine intelligence.
///
/// * Apple Vision (VNRecognizeTextRequest) OCR for shelf / label photos.
/// * Deterministic NLP that turns messy TikTok / Instagram / YouTube captions into ordered steps,
///   ingredient families and absorption / dry timers.
/// * A rule engine of 22 dermatology, hair and nail rules (Retinoid + AHA/BHA, Vitamin C + BPO,
///   missing AM SPF, over-buffing, acetone dehydration, heat without protectant, ...) with
///   automatic AM/PM or skin-cycling split fixes.
struct SmartRoutineAnalyzer: Sendable {
    init() {}

    struct RuleInfo: Sendable, Hashable {
        let id: String
        let title: String
        let domain: String
    }

    static let ruleCatalog: [RuleInfo] = [
        RuleInfo(id: "retinoid_aha_bha", title: "Retinoid + AHA/BHA", domain: "skin"),
        RuleInfo(id: "vitc_benzoyl", title: "Vitamin C + Benzoyl Peroxide", domain: "skin"),
        RuleInfo(id: "missing_am_spf", title: "Missing AM SPF", domain: "skin"),
        RuleInfo(id: "retinoid_benzoyl", title: "Retinoid + Benzoyl Peroxide", domain: "skin"),
        RuleInfo(id: "copper_strong_acid", title: "Copper Peptides + Strong Acids", domain: "skin"),
        RuleInfo(id: "niacinamide_acid_flush", title: "Niacinamide + High-Acid Flush", domain: "skin"),
        RuleInfo(id: "over_exfoliation", title: "Double Exfoliation", domain: "skin"),
        RuleInfo(id: "retinoid_vitc", title: "Retinoid + Vitamin C", domain: "skin"),
        RuleInfo(id: "retinoid_scrub", title: "Retinoid + Physical Scrub", domain: "skin"),
        RuleInfo(id: "actives_overload", title: "Too Many Actives", domain: "skin"),
        RuleInfo(id: "no_moisturizer_after_actives", title: "Actives Without Moisturizer", domain: "skin"),
        RuleInfo(id: "fragrance_alcohol_actives", title: "Fragrance/Alcohol + Actives", domain: "skin"),
        RuleInfo(id: "spf_not_last", title: "SPF Not Last", domain: "skin"),
        RuleInfo(id: "nail_over_buffing", title: "Over-Buffing a Damaged Plate", domain: "nails"),
        RuleInfo(id: "nail_acetone_dehydration", title: "Acetone Dehydration", domain: "nails"),
        RuleInfo(id: "gel_without_base", title: "Gel Without Base Coat", domain: "nails"),
        RuleInfo(id: "gel_uncured", title: "Gel Without Curing", domain: "nails"),
        RuleInfo(id: "nail_hardener_damaged", title: "Hardener on Damaged Nails", domain: "nails"),
        RuleInfo(id: "hair_heat_no_protectant", title: "Heat Without Protectant", domain: "hair"),
        RuleInfo(id: "hair_bleach_no_bond", title: "Bleach Without Bond Builder", domain: "hair"),
        RuleInfo(id: "hair_sulfate_color", title: "Sulfates on Color-Treated Hair", domain: "hair"),
        RuleInfo(id: "hair_protein_overload", title: "Protein Overload", domain: "hair")
    ]

    // MARK: - Entry points

    /// Analyze a caption / pasted routine (optionally with the social URL it came from).
    func analyze(text: String, sourceURL: URL? = nil, preferredCategory: RoutineCategory? = nil, platform: SocialPlatform? = nil) -> RoutineAnalysis {
        let category = preferredCategory ?? detectCategory(in: text)
        let split = splitSegments(text)
        let steps = buildSteps(from: split.segments, category: category)
        let resolvedPlatform = platform ?? sourceURL.map(SocialPlatform.detect) ?? .caption
        let title = split.title.map { cleanTitle($0) }.flatMap { $0.isEmpty ? nil : $0 } ?? "Imported \(category.title) Routine"
        return evaluate(title: title, category: category, steps: steps, platform: resolvedPlatform, sourceURL: sourceURL, caption: text)
    }

    /// Analyze product names read from a shelf / label photo. Products are sorted into canonical order.
    func analyzeShelf(productNames: [String], preferredCategory: RoutineCategory? = nil) -> RoutineAnalysis {
        let joined = productNames.joined(separator: "\n")
        let category = preferredCategory ?? detectCategory(in: joined)
        var steps = buildSteps(from: productNames, category: category)
        steps.sort { lhs, rhs in
            lhs.kind.canonicalOrder == rhs.kind.canonicalOrder ? lhs.order < rhs.order : lhs.kind.canonicalOrder < rhs.kind.canonicalOrder
        }
        for index in steps.indices { steps[index].order = index + 1 }
        return evaluate(title: "Scanned \(category.title) Shelf", category: category, steps: steps, platform: .shelfScan, sourceURL: nil, caption: joined)
    }

    /// Recompute conflicts, rings, score and shopping list for a set of steps.
    func evaluate(title: String, category: RoutineCategory, steps: [ParsedStep], platform: SocialPlatform, sourceURL: URL?, caption: String) -> RoutineAnalysis {
        let conflicts = detectConflicts(steps: steps, category: category, fullText: caption)
        let families = Set(steps.flatMap(\.ingredients))
        let kinds = Set(steps.map(\.kind))
        let rings = RingScoreCalculator.rings(families: families, kinds: kinds, conflicts: conflicts, category: category)
        let score = RingScoreCalculator.harmonyScore(for: rings)
        var seen = Set<String>()
        let shopping = steps.filter { $0.kind.isProduct }.map(\.title).filter { seen.insert($0.lowercased()).inserted }
        return RoutineAnalysis(
            title: title,
            category: category,
            platform: platform,
            sourceURL: sourceURL,
            caption: caption,
            steps: steps,
            conflicts: conflicts,
            rings: rings,
            harmonyScore: score,
            shoppingList: shopping,
            detectedFamilies: families.sorted()
        )
    }

    // MARK: - Category

    func detectCategory(in text: String) -> RoutineCategory {
        let lower = Self.normalizeNegations(text.lowercased())
        let nailWords = ["nail", "nails", "cuticle", "cuticles", "gel polish", "gel color", "polish", "manicure", "mani", "base coat", "top coat", "buff", "acetone", "e-file", "dehydrator"]
        let hairWords = ["hair", "shampoo", "conditioner", "wash day", "washday", "scalp", "curls", "blow dry", "hair mask", "leave-in", "flat iron", "bond repair"]
        let amWords = ["am routine", "a.m.", "am skincare", "morning", "daytime", "am glass", "am:", "am glow", "☀️"]
        let pmWords = ["pm routine", "p.m.", "pm", "night", "nighttime", "evening", "bedtime", "before bed", "🌙"]
        let nail = nailWords.filter { Self.containsKeyword($0, in: lower) }.count
        let hair = hairWords.filter { Self.containsKeyword($0, in: lower) }.count
        if nail >= 2 && nail >= hair { return .nailPrep }
        if hair >= 2 { return .washDay }
        let am = amWords.filter { lower.contains($0) && ($0.count > 3 || Self.containsKeyword($0, in: lower)) }.count
        let pm = pmWords.filter { Self.containsKeyword($0, in: lower) || ($0 == "🌙" && lower.contains($0)) }.count
        if am > pm { return .am }
        if pm > am { return .pm }
        if IngredientFamily.spf.keywords.contains(where: { Self.containsKeyword($0, in: lower) }) { return .am }
        if IngredientFamily.retinoid.keywords.contains(where: { Self.containsKeyword($0, in: lower) }) { return .pm }
        if nail >= 1 { return .nailPrep }
        if hair >= 1 { return .washDay }
        return .am
    }

    // MARK: - Segmentation

    struct Segmentation: Sendable {
        var title: String?
        var segments: [String]
    }

    private static let marker = "\u{1F}"
    private static let layeringKinds: Set<StepKind> = [.serum, .moisturizer, .treatment, .faceOil, .essence, .toner]

    func splitSegments(_ raw: String) -> Segmentation {
        var text = raw.replacingOccurrences(of: "\r", with: "\n")
        // Strip URLs, keycap emoji numbers become plain markers.
        text = Self.replace(#"https?://\S+"#, in: text, with: " ")
        text = Self.replace("([0-9])\u{FE0F}?\u{20E3}", in: text, with: "\n" + Self.marker)
        // Numbered markers: "1." "2)" "Step 3:" (only 1–15 to avoid SPF 50.)
        let numbered = #"(^|[\s\(\[])(?:step\s*)?(?:1[0-5]|[1-9])\s*[\.\):]\s+"#
        let hadNumbers = Self.firstMatch(numbered, in: text) != nil
        text = Self.replace(numbered, in: text, with: "$1\n" + Self.marker)
        // Bullets and arrows.
        for bullet in ["•", "▪️", "▪", "◦", "→", "->", "➡️", "✔️", "✅", "⭐️"] {
            text = text.replacingOccurrences(of: bullet, with: "\n" + Self.marker)
        }
        text = Self.replace(#"(?m)^\s*[-–—*]\s+"#, in: text, with: Self.marker)

        var lines = text.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        var title: String?

        if hadNumbers || lines.contains(where: { $0.hasPrefix(Self.marker) }) {
            // Anything before the first numbered / bulleted step is the creator's intro → title.
            if let first = lines.first, !first.hasPrefix(Self.marker) {
                title = String(first.prefix(70))
                lines.removeFirst()
            }
        } else {
            if lines.count == 1, let only = lines.first {
                var body = only
                if let colon = only.firstIndex(of: ":") {
                    let head = String(only[..<colon])
                    if head.split(separator: " ").count <= 6 {
                        title = head
                        body = String(only[only.index(after: colon)...])
                    }
                }
                var parts = Self.replace(#"\s+(?:then|and then|after that|followed by)\s+"#, in: body, with: ",")
                    .components(separatedBy: CharacterSet(charactersIn: ",;|"))
                parts = parts.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                lines = parts
            } else if let first = lines.first, first.hasSuffix(":") || (first.lowercased().contains("routine") && detectKind(in: first.lowercased(), category: .am) == .other) {
                title = first
                lines.removeFirst()
            }
        }

        let segments = lines
            .map { $0.replacingOccurrences(of: Self.marker, with: "") }
            .map { Self.stripSocialNoise($0) }
            .filter { segment in
                let lower = segment.lowercased()
                guard segment.rangeOfCharacter(from: .letters) != nil else { return false }
                let chatter = ["follow for", "link in bio", "comment", "save this", "like for", "part 2", "which step", "drop a"]
                if chatter.contains(where: { lower.contains($0) }) && detectKind(in: lower, category: .am) == .other { return false }
                return true
            }
        return Segmentation(title: title.map { Self.stripSocialNoise($0.replacingOccurrences(of: ":", with: "")) }, segments: Array(segments.prefix(14)))
    }

    // MARK: - Steps

    func buildSteps(from segments: [String], category: RoutineCategory) -> [ParsedStep] {
        var steps: [ParsedStep] = []
        for segment in segments {
            let lower = Self.normalizeNegations(segment.lowercased())
            let kind = detectKind(in: lower, category: category)
            let ingredients = detectIngredients(in: lower, category: category)
            let explicit = extractWaitSeconds(from: lower)
            let (title, detail) = splitTitle(segment)
            steps.append(ParsedStep(
                order: steps.count + 1,
                title: title,
                detail: detail,
                kind: kind,
                ingredients: ingredients.sorted(),
                waitSeconds: explicit ?? kind.defaultWaitSeconds,
                hasExplicitTimer: explicit != nil
            ))
        }
        return steps
    }

    func detectKind(in lower: String, category: RoutineCategory) -> StepKind {
        let skinOrder: [StepKind] = [.wait, .spf, .cleanser, .eyeCream, .toner, .essence, .mask, .serum, .faceOil, .moisturizer, .treatment]
        let hairOrder: [StepKind] = [.heatProtect, .hairMask, .shampoo, .conditioner, .hairOil, .styling]
        let nailOrder: [StepKind] = [.nailOil, .topCoat, .baseCoat, .dehydrator, .buff, .cuticle, .removal, .color]
        let order: [StepKind]
        switch category {
        case .am, .pm: order = skinOrder + hairOrder
        case .washDay: order = hairOrder + skinOrder
        case .nailPrep: order = nailOrder + skinOrder
        }
        for kind in order where kind.keywords.contains(where: { Self.containsKeyword($0, in: lower) }) {
            return kind
        }
        return .other
    }

    func detectIngredients(in text: String, category: RoutineCategory) -> Set<IngredientFamily> {
        let lower = Self.normalizeNegations(text.lowercased())
        var found = Set<IngredientFamily>()
        for family in IngredientFamily.allCases {
            var keywords = family.keywords
            if family == .gelPolish && category != .nailPrep { keywords.removeAll { $0 == "gel" } }
            if family == .uvCure && category != .nailPrep { continue }
            if keywords.contains(where: { Self.containsKeyword($0, in: lower) }) {
                found.insert(family)
            }
        }
        return found
    }

    /// Extracts an explicit wait / cure / dry timer ("wait 30 sec", "cure 2 min", "90s", "2-3 minutes").
    func extractWaitSeconds(from text: String) -> Int? {
        let lower = text.lowercased()
        let units = "(seconds|second|secs|sec|minutes|minute|mins|min|s|m)"
        let range = #"(\d+(?:\.\d+)?)\s*(?:-|–|to)\s*(\d+(?:\.\d+)?)\s*"# + units + "(?![a-z])"
        if let groups = Self.firstMatch(range, in: lower), groups.count >= 4,
           let upper = Double(groups[2] ?? ""), let unit = groups[3] {
            return Self.seconds(upper, unit: unit)
        }
        let single = #"(\d+(?:\.\d+)?)\s*"# + units + "(?![a-z])"
        if let groups = Self.firstMatch(single, in: lower), groups.count >= 3,
           let value = Double(groups[1] ?? ""), let unit = groups[2] {
            return Self.seconds(value, unit: unit)
        }
        return nil
    }

    private static func seconds(_ value: Double, unit: String) -> Int {
        unit.hasPrefix("m") ? Int((value * 60).rounded()) : Int(value.rounded())
    }

    private func splitTitle(_ segment: String) -> (String, String) {
        let cleaned = cleanTitle(segment)
        if let idx = cleaned.firstIndex(where: { $0 == "," || $0 == "(" || $0 == "—" }) {
            let head = cleaned[..<idx].trimmingCharacters(in: .whitespaces)
            let tail = cleaned[cleaned.index(after: idx)...]
                .trimmingCharacters(in: CharacterSet(charactersIn: " ,()—"))
            if !head.isEmpty { return (Self.capitalizedFirst(String(head)), Self.capitalizedFirst(tail)) }
        }
        return (Self.capitalizedFirst(String(cleaned.prefix(60))), "")
    }

    private func cleanTitle(_ text: String) -> String {
        let scalars = text.unicodeScalars.filter { scalar in
            if scalar.value == 0xFE0F || scalar.value == 0x20E3 || scalar.value == 0x200D { return false }
            if scalar.properties.isEmojiPresentation { return false }
            if scalar.properties.isEmoji && scalar.value > 0x2100 { return false }
            return true
        }
        var result = String(String.UnicodeScalarView(scalars))
        result = Self.replace(#"\s{2,}"#, in: result, with: " ")
        return result.trimmingCharacters(in: CharacterSet(charactersIn: " .:-–—!\t"))
    }

    // MARK: - Rule engine

    func detectConflicts(steps: [ParsedStep], category: RoutineCategory, fullText: String) -> [RoutineConflict] {
        let lower = Self.normalizeNegations(fullText.lowercased())
        // Context markers (e.g. "damaged nails", "color-treated hair") often live in the intro, not a step.
        let contextMarkers: Set<IngredientFamily> = [.damagedPlate, .colorTreated]
        let f = Set(steps.flatMap(\.ingredients)).union(detectIngredients(in: lower, category: category).intersection(contextMarkers))
        let kinds = steps.map(\.kind)
        var out: [RoutineConflict] = []

        func add(_ id: String, _ explanation: String, _ fix: String, _ severity: ConflictSeverity, _ fixKind: FixKind, _ involved: [IngredientFamily]) {
            let title = Self.ruleCatalog.first { $0.id == id }?.title ?? id
            out.append(RoutineConflict(ruleID: id, title: title, explanation: explanation, fix: fix, severity: severity, fixKind: fixKind, involved: involved))
        }

        let hasAcid = f.contains(.aha) || f.contains(.bha)
        let exfoliants = f.filter(\.isExfoliant)
        let skinActives = f.filter(\.isSkinActive)
        let hasMoisturizer = kinds.contains(.moisturizer) || f.contains(.ceramide) || f.contains(.squalane)
        let nonSkinKinds: Set<StepKind> = [.shampoo, .conditioner, .hairMask, .heatProtect, .styling, .hairOil, .removal, .cuticle, .buff, .dehydrator, .baseCoat, .color, .topCoat, .nailOil]
        let skinSteps = steps.filter { !nonSkinKinds.contains($0.kind) }
        let damagedNails = f.contains(.damagedPlate)

        // Skin
        if f.contains(.retinoid) && hasAcid {
            add("retinoid_aha_bha", "Using a retinoid and an AHA/BHA in the same session stacks irritation and can wreck your barrier (redness, peeling, stinging).", "Skin-cycle it: exfoliation night → retinoid night → 2 recovery nights. Mirrie can split this for you.", .high, .skinCycling, [IngredientFamily.retinoid] + [IngredientFamily.aha, .bha].filter { f.contains($0) })
        }
        if f.contains(.vitaminC) && f.contains(.benzoylPeroxide) {
            add("vitc_benzoyl", "Benzoyl peroxide oxidizes vitamin C, cancelling both and increasing irritation.", "Vitamin C in the morning, benzoyl peroxide at night.", .high, .splitAMPM, [.vitaminC, .benzoylPeroxide])
        }
        if category == .am && !f.contains(.spf) && !skinSteps.isEmpty {
            add("missing_am_spf", "A morning routine without SPF leaves your skin unprotected — and actives like vitamin C or acids make it more sun-sensitive.", "Finish every AM routine with a broad-spectrum SPF 30+ (two-finger rule).", .high, .addStep, [.spf])
        }
        if f.contains(.retinoid) && f.contains(.benzoylPeroxide) {
            add("retinoid_benzoyl", "Benzoyl peroxide can degrade some retinoids (like tretinoin) and doubles the dryness.", "Alternate nights, or use BPO as a morning wash.", .caution, .alternateNights, [.retinoid, .benzoylPeroxide])
        }
        if f.contains(.copperPeptide) && (hasAcid || f.contains(.vitaminC)) {
            add("copper_strong_acid", "Low pH acids and L-ascorbic acid can destabilize copper peptides, making both less effective.", "Copper peptides at night, acids/vitamin C in a different session.", .caution, .splitAMPM, [IngredientFamily.copperPeptide] + [IngredientFamily.aha, .bha, .vitaminC].filter { f.contains($0) })
        }
        if f.contains(.niacinamide) && hasAcid {
            add("niacinamide_acid_flush", "Niacinamide layered right on top of a high-acid product can cause temporary flushing and tingling.", "Wait 10–15 minutes between them or use niacinamide in the other routine.", .info, .spaceOut, [IngredientFamily.niacinamide] + [IngredientFamily.aha, .bha].filter { f.contains($0) })
        }
        if exfoliants.count >= 2 {
            add("over_exfoliation", "More than one exfoliant in a single routine is the fastest path to a compromised barrier.", "Keep one exfoliant per session, 2–3 times a week max.", .high, .simplify, exfoliants.sorted())
        }
        if f.contains(.retinoid) && f.contains(.vitaminC) {
            add("retinoid_vitc", "Vitamin C and retinoids work best at different pH levels and together increase irritation.", "Vitamin C in AM (under SPF), retinoid in PM.", .caution, .splitAMPM, [.retinoid, .vitaminC])
        }
        if f.contains(.retinoid) && f.contains(.physicalExfoliant) {
            add("retinoid_scrub", "Scrubbing skin that is on a retinoid causes micro-tears and peeling.", "Drop the scrub on retinoid nights; use a soft cloth instead.", .high, .alternateNights, [.retinoid, .physicalExfoliant])
        }
        if skinActives.count >= 3 {
            add("actives_overload", "Three or more strong actives in one routine overload your skin — more isn't better.", "Keep 1–2 actives per routine and rotate the rest.", .high, .simplify, skinActives.sorted())
        }
        if (f.contains(.retinoid) || hasAcid || f.contains(.benzoylPeroxide)) && !hasMoisturizer && category.isSkin {
            add("no_moisturizer_after_actives", "Actives without a moisturizer leave your barrier exposed and dehydrated.", "Seal with a ceramide moisturizer after your active.", .caution, .addStep, [.ceramide])
        }
        if (f.contains(.fragrance) || f.contains(.alcoholDenat)) && (f.contains(.retinoid) || hasAcid) {
            add("fragrance_alcohol_actives", "Fragrance or drying alcohol on top of actives raises the risk of stinging and sensitization.", "Pick fragrance-free, alcohol-free formulas on active nights.", .caution, .simplify, [IngredientFamily.fragrance, .alcoholDenat].filter { f.contains($0) })
        }
        if category == .am, let spfIndex = steps.lastIndex(where: { $0.kind == .spf }),
           steps[(spfIndex + 1)...].contains(where: { Self.layeringKinds.contains($0.kind) }) {
            add("spf_not_last", "Skincare applied over sunscreen dilutes the protective film.", "Move SPF to the very last skincare step.", .info, .reorder, [.spf])
        }

        // Nails
        let heavyBuffing = ["heavy buff", "e-file", "efile", "drill", "buff hard", "buff down", "buff until"].contains { lower.contains($0) }
        if f.contains(.nailBuffing) && (damagedNails || heavyBuffing) {
            add("nail_over_buffing", "Aggressive buffing thins the nail plate — on damaged or peeling nails it causes splitting and pain.", "Only lightly remove shine with a 240+ grit buffer; skip the e-file on thin plates.", .high, .gentlerTechnique, [IngredientFamily.nailBuffing] + (damagedNails ? [IngredientFamily.damagedPlate] : [IngredientFamily]()))
        }
        if f.contains(.acetone) && !f.contains(.cuticleOil) {
            add("nail_acetone_dehydration", "Acetone strips oils from the nail plate and cuticles, leaving them brittle and white.", "Finish with cuticle oil and limit soak time to 10 minutes.", damagedNails ? .high : .caution, .addStep, [.acetone])
        }
        if f.contains(.gelPolish) && !f.contains(.baseCoat) && category == .nailPrep {
            add("gel_without_base", "Gel color applied straight on the nail stains the plate and lifts early.", "Add a thin gel base coat (cured) before color.", .caution, .addStep, [.gelPolish, .baseCoat])
        }
        if f.contains(.gelPolish) && !f.contains(.uvCure) && category == .nailPrep {
            add("gel_uncured", "Gel layers that aren't fully cured stay tacky and can cause allergic reactions.", "Cure each gel layer under a UV/LED lamp (60–120s).", .caution, .addStep, [.gelPolish, .uvCure])
        }
        if f.contains(.formaldehyde) && damagedNails {
            add("nail_hardener_damaged", "Formaldehyde hardeners make damaged nails rigid and more likely to snap.", "Use a flexible strengthener and cuticle oil instead.", .caution, .gentlerTechnique, [.formaldehyde, .damagedPlate])
        }

        // Hair
        if f.contains(.heatTool) && !f.contains(.heatProtectant) {
            add("hair_heat_no_protectant", "Hot tools without a protectant boil the water inside the hair shaft — hello split ends.", "Mist a heat protectant before any blow-dry or iron.", .high, .addStep, [.heatTool, .heatProtectant])
        }
        if f.contains(.lightener) && !f.contains(.bondBuilder) {
            add("hair_bleach_no_bond", "Lightening breaks disulfide bonds; without a bond builder hair gets gummy and snaps.", "Add a bond-building treatment on bleach days.", .caution, .addStep, [.lightener, .bondBuilder])
        }
        if f.contains(.sulfate) && f.contains(.colorTreated) {
            add("hair_sulfate_color", "Sulfate shampoos strip color and gloss treatments fast.", "Switch to a sulfate-free, color-safe shampoo.", .caution, .simplify, [.sulfate, .colorTreated])
        }
        if steps.filter({ $0.ingredients.contains(.protein) }).count >= 2 {
            add("hair_protein_overload", "Stacking several protein treatments makes hair stiff and brittle.", "Balance protein with a moisture mask.", .info, .simplify, [.protein])
        }

        return out.sorted { $0.severity > $1.severity }
    }

    // MARK: - Auto-fix

    /// Splits a clashing routine into two safe routines (AM/PM or skin-cycling nights) and/or adds missing SPF.
    func autoFix(_ analysis: RoutineAnalysis) -> [RoutineAnalysis] {
        let groupA: Set<IngredientFamily> = [.aha, .bha, .pha, .physicalExfoliant, .vitaminC]
        let groupB: Set<IngredientFamily> = [.retinoid, .benzoylPeroxide, .copperPeptide]
        let families = Set(analysis.steps.flatMap(\.ingredients))
        let needsSplit = !families.isDisjoint(with: groupA) && !families.isDisjoint(with: groupB)

        func renumber(_ steps: [ParsedStep]) -> [ParsedStep] {
            steps.enumerated().map { index, step in
                var copy = step
                copy.id = UUID()
                copy.order = index + 1
                return copy
            }
        }
        func withSPF(_ steps: [ParsedStep]) -> [ParsedStep] {
            guard !steps.contains(where: { $0.kind == .spf }) else { return steps }
            return steps + [ParsedStep(order: steps.count + 1, title: "Broad-spectrum SPF 50", detail: "Two-finger rule, reapply every 2h outdoors", kind: .spf, ingredients: [.spf], waitSeconds: 90, hasExplicitTimer: false)]
        }

        guard needsSplit else {
            if analysis.hasConflict("missing_am_spf") {
                return [evaluate(title: analysis.title, category: analysis.category, steps: renumber(withSPF(analysis.steps)), platform: analysis.platform, sourceURL: analysis.sourceURL, caption: analysis.caption)]
            }
            return [analysis]
        }

        let first = analysis.steps.filter { Set($0.ingredients).isDisjoint(with: groupB) }
        let second = analysis.steps.filter { Set($0.ingredients).isDisjoint(with: groupA) }
        let usesAMPM = families.contains(.vitaminC) && !families.contains(.aha) && !families.contains(.bha)
        if usesAMPM {
            let am = evaluate(title: "\(analysis.title) · AM", category: .am, steps: renumber(withSPF(first)), platform: analysis.platform, sourceURL: analysis.sourceURL, caption: "")
            let pm = evaluate(title: "\(analysis.title) · PM", category: .pm, steps: renumber(second.filter { $0.kind != .spf }), platform: analysis.platform, sourceURL: analysis.sourceURL, caption: "")
            return [am, pm]
        }
        let nightA = evaluate(title: "Exfoliation Night", category: .pm, steps: renumber(first.filter { $0.kind != .spf }), platform: analysis.platform, sourceURL: analysis.sourceURL, caption: "")
        let nightB = evaluate(title: "Retinoid Night", category: .pm, steps: renumber(second.filter { $0.kind != .spf }), platform: analysis.platform, sourceURL: analysis.sourceURL, caption: "")
        return [nightA, nightB]
    }

    // MARK: - Social helpers

    /// Pulls the caption out of a TikTok / Instagram / YouTube page's Open Graph tags.
    static func parseOpenGraphDescription(html: String) -> String? {
        let patterns = [
            #"<meta[^>]+(?:property|name)\s*=\s*["'](?:og:description|twitter:description|description)["'][^>]*content\s*=\s*"([^"]*)""#,
            #"<meta[^>]+(?:property|name)\s*=\s*["'](?:og:description|twitter:description|description)["'][^>]*content\s*=\s*'([^']*)'"#,
            #"<meta[^>]+content\s*=\s*"([^"]*)"[^>]*(?:property|name)\s*=\s*["'](?:og:description|twitter:description|description)["']"#
        ]
        for pattern in patterns {
            if let groups = firstMatch(pattern, in: html), groups.count > 1, let value = groups[1], !value.isEmpty {
                return decodeEntities(value)
            }
        }
        return nil
    }

    /// When a link has no readable caption, infer a starter routine from the URL itself.
    static func fallbackCaption(for url: URL) -> String {
        let path = (url.path + " " + (url.query ?? "")).lowercased()
        if path.contains("nail") || path.contains("mani") { return DemoRoutines.nailPrep.caption }
        if path.contains("hair") || path.contains("wash") { return DemoRoutines.hairGloss.caption }
        if path.contains("retinol") || path.contains("night") || path.contains("pm") { return DemoRoutines.skinCycling.caption }
        return DemoRoutines.glassSkin.caption
    }

    // MARK: - Vision OCR

    /// On-device OCR of a shelf / label photo using Apple Vision. Returns recognized lines.
    static func recognizeText(in imageData: Data) async -> [String] {
        await Task.detached(priority: .userInitiated) { () -> [String] in
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            let handler = VNImageRequestHandler(data: imageData, options: [:])
            do {
                try handler.perform([request])
            } catch {
                return []
            }
            let observations = request.results ?? []
            return observations.compactMap { $0.topCandidates(1).first?.string }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { $0.count >= 3 }
        }.value
    }

    /// Groups raw OCR lines into probable product names (lines that mention a product type or active).
    func productNames(fromOCR lines: [String]) -> [String] {
        lines.filter { line in
            let lower = line.lowercased()
            return detectKind(in: lower, category: .am) != .other
                || !detectIngredients(in: lower, category: .am).isEmpty
                || detectKind(in: lower, category: .washDay) != .other
                || detectKind(in: lower, category: .nailPrep) != .other
        }
    }

    // MARK: - Text utilities

    static func containsKeyword(_ keyword: String, in lower: String) -> Bool {
        let escaped = NSRegularExpression.escapedPattern(for: keyword)
        return firstMatch("(?<![a-z])" + escaped + "(?![a-z])", in: lower) != nil
    }

    static func normalizeNegations(_ lower: String) -> String {
        var text = lower
        for phrase in ["sulfate-free", "sulfate free", "sulphate-free", "sls-free", "non-acetone", "acetone-free", "acetone free", "fragrance-free", "fragrance free", "alcohol-free", "alcohol free", "no fragrance", "without fragrance"] {
            text = text.replacingOccurrences(of: phrase, with: "gentle")
        }
        return text
    }

    static func stripSocialNoise(_ text: String) -> String {
        var t = replace(#"#[\p{L}\p{N}_]+"#, in: text, with: "")
        t = replace(#"@[\p{L}\p{N}_\.]+"#, in: t, with: "")
        t = replace(#"\s{2,}"#, in: t, with: " ")
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func capitalizedFirst(_ s: String) -> String {
        guard let first = s.first else { return s }
        return first.uppercased() + s.dropFirst()
    }

    static func decodeEntities(_ s: String) -> String {
        var t = s
        let map = ["&amp;": "&", "&quot;": "\"", "&#39;": "'", "&#x27;": "'", "&apos;": "'", "&lt;": "<", "&gt;": ">", "&#10;": "\n", "&nbsp;": " "]
        for (k, v) in map { t = t.replacingOccurrences(of: k, with: v) }
        return t
    }

    static func replace(_ pattern: String, in text: String, with template: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return text }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: template)
    }

    /// Returns all capture groups of the first match (index 0 = whole match).
    static func firstMatch(_ pattern: String, in text: String) -> [String?]? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: range) else { return nil }
        return (0..<match.numberOfRanges).map { index in
            let r = match.range(at: index)
            guard r.location != NSNotFound, let swiftRange = Range(r, in: text) else { return nil }
            return String(text[swiftRange])
        }
    }
}

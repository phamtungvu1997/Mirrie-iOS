import Foundation

/// Which slot of the day a routine belongs to.
enum RoutineCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case am
    case pm
    case washDay
    case nailPrep

    var id: String { rawValue }

    var title: String {
        switch self {
        case .am: return "AM Skin"
        case .pm: return "PM Skin"
        case .washDay: return "Hair Wash Day"
        case .nailPrep: return "Nail Prep"
        }
    }

    var shortTitle: String {
        switch self {
        case .am: return "AM"
        case .pm: return "PM"
        case .washDay: return "Hair"
        case .nailPrep: return "Nails"
        }
    }

    var symbol: String {
        switch self {
        case .am: return "sun.max.fill"
        case .pm: return "moon.stars.fill"
        case .washDay: return "comb.fill"
        case .nailPrep: return "hand.raised.fingers.spread.fill"
        }
    }

    var sortOrder: Int {
        switch self {
        case .am: return 0
        case .pm: return 1
        case .washDay: return 2
        case .nailPrep: return 3
        }
    }

    var isSkin: Bool { self == .am || self == .pm }
}

enum ConflictSeverity: Int, Codable, Comparable, CaseIterable, Sendable {
    case info = 0
    case caution = 1
    case high = 2

    static func < (lhs: ConflictSeverity, rhs: ConflictSeverity) -> Bool { lhs.rawValue < rhs.rawValue }

    var label: String {
        switch self {
        case .info: return "Heads up"
        case .caution: return "Caution"
        case .high: return "Clash"
        }
    }
}

enum FixKind: String, Codable, Sendable {
    case skinCycling
    case splitAMPM
    case alternateNights
    case addStep
    case reorder
    case spaceOut
    case simplify
    case gentlerTechnique
}

/// Ingredient & technique families the analyzer understands.
enum IngredientFamily: String, Codable, CaseIterable, Sendable, Comparable {
    // Skin actives
    case retinoid, aha, bha, pha, vitaminC, benzoylPeroxide, niacinamide, copperPeptide, azelaic, physicalExfoliant
    // Skin support
    case humectant, ceramide, squalane, centella, snailMucin, peptide, spf, alcoholDenat, fragrance
    // Hair
    case sulfate, heatTool, heatProtectant, lightener, bondBuilder, protein, colorTreated, hairOil
    // Nails
    case acetone, nailBuffing, cuticleOil, cuticleRemover, gelPolish, uvCure, baseCoat, topCoat, dehydrator, formaldehyde, damagedPlate

    static func < (lhs: IngredientFamily, rhs: IngredientFamily) -> Bool { lhs.rawValue < rhs.rawValue }

    var displayName: String {
        switch self {
        case .retinoid: return "Retinoid"
        case .aha: return "AHA"
        case .bha: return "BHA"
        case .pha: return "PHA"
        case .vitaminC: return "Vitamin C"
        case .benzoylPeroxide: return "Benzoyl Peroxide"
        case .niacinamide: return "Niacinamide"
        case .copperPeptide: return "Copper Peptides"
        case .azelaic: return "Azelaic Acid"
        case .physicalExfoliant: return "Scrub"
        case .humectant: return "Humectant"
        case .ceramide: return "Ceramides"
        case .squalane: return "Squalane"
        case .centella: return "Centella"
        case .snailMucin: return "Snail Mucin"
        case .peptide: return "Peptides"
        case .spf: return "SPF"
        case .alcoholDenat: return "Drying Alcohol"
        case .fragrance: return "Fragrance"
        case .sulfate: return "Sulfates"
        case .heatTool: return "Hot Tools"
        case .heatProtectant: return "Heat Protectant"
        case .lightener: return "Bleach"
        case .bondBuilder: return "Bond Builder"
        case .protein: return "Protein"
        case .colorTreated: return "Color-Treated"
        case .hairOil: return "Hair Oil"
        case .acetone: return "Acetone"
        case .nailBuffing: return "Buffing"
        case .cuticleOil: return "Cuticle Oil"
        case .cuticleRemover: return "Cuticle Remover"
        case .gelPolish: return "Gel Polish"
        case .uvCure: return "UV/LED Cure"
        case .baseCoat: return "Base Coat"
        case .topCoat: return "Top Coat"
        case .dehydrator: return "Nail Dehydrator"
        case .formaldehyde: return "Hardener"
        case .damagedPlate: return "Damaged Nails"
        }
    }

    /// Lower-cased keywords matched on letter boundaries.
    var keywords: [String] {
        switch self {
        case .retinoid: return ["retinol", "retinal", "retinaldehyde", "tretinoin", "adapalene", "retinoid", "retinoids", "retinyl", "tazarotene", "granactive"]
        case .aha: return ["glycolic", "lactic", "mandelic", "aha", "ahas", "alpha hydroxy"]
        case .bha: return ["salicylic", "bha", "bhas", "beta hydroxy", "willow bark"]
        case .pha: return ["gluconolactone", "pha", "lactobionic"]
        case .vitaminC: return ["vitamin c", "vit c", "ascorbic", "l-ascorbic", "ascorbyl", "ethyl ascorbic"]
        case .benzoylPeroxide: return ["benzoyl peroxide", "benzoyl", "bpo"]
        case .niacinamide: return ["niacinamide", "vitamin b3"]
        case .copperPeptide: return ["copper peptide", "copper peptides", "ghk-cu", "copper tripeptide"]
        case .azelaic: return ["azelaic"]
        case .physicalExfoliant: return ["scrub", "scrubs", "microdermabrasion", "exfoliating beads", "walnut"]
        case .humectant: return ["hyaluronic", "sodium hyaluronate", "glycerin", "hydrating", "panthenol", "urea", "polyglutamic"]
        case .ceramide: return ["ceramide", "ceramides", "barrier cream", "barrier repair"]
        case .squalane: return ["squalane", "petrolatum", "slugging"]
        case .centella: return ["centella", "cica", "madecassoside"]
        case .snailMucin: return ["snail mucin", "snail"]
        case .peptide: return ["peptide", "peptides", "matrixyl", "argireline"]
        case .spf: return ["spf", "sunscreen", "sun screen", "sunblock", "sun block"]
        case .alcoholDenat: return ["alcohol denat", "denatured alcohol", "sd alcohol", "witch hazel toner"]
        case .fragrance: return ["fragrance", "parfum", "essential oil", "essential oils"]
        case .sulfate: return ["sulfate", "sulfates", "sls", "sles", "clarifying shampoo"]
        case .heatTool: return ["blow dry", "blow-dry", "blowdry", "blow dryer", "hair dryer", "flat iron", "straightener", "curling iron", "curling wand", "hot tools", "hot tool", "hot brush"]
        case .heatProtectant: return ["heat protectant", "heat protection", "heat protect", "thermal protectant", "thermal spray"]
        case .lightener: return ["bleach", "bleaching", "lightener", "lightening", "highlights"]
        case .bondBuilder: return ["bond builder", "bond building", "bond repair", "bond-building", "maleic"]
        case .protein: return ["keratin", "protein", "hydrolyzed", "rice water"]
        case .colorTreated: return ["color-treated", "color treated", "colour treated", "dyed", "hair gloss", "glossing", "gloss"]
        case .hairOil: return ["hair oil", "argan", "scalp oil", "oil on ends", "hair serum"]
        case .acetone: return ["acetone"]
        case .nailBuffing: return ["buff", "buffer", "buffing", "e-file", "efile", "nail drill", "drill"]
        case .cuticleOil: return ["cuticle oil", "nail oil"]
        case .cuticleRemover: return ["cuticle remover", "cuticle pusher", "push back cuticles", "push back"]
        case .gelPolish: return ["gel polish", "gel color", "gel colour", "gel base", "builder gel", "gel top", "gel manicure", "gel"]
        case .uvCure: return ["cure", "cured", "curing", "uv lamp", "led lamp", "uv/led"]
        case .baseCoat: return ["base coat", "base gel", "gel base", "ridge filler"]
        case .topCoat: return ["top coat", "topcoat", "no-wipe top"]
        case .dehydrator: return ["dehydrator", "nail primer", "nail prep", "ph bonder"]
        case .formaldehyde: return ["formaldehyde", "hardener", "nail hardener"]
        case .damagedPlate: return ["damaged", "peeling", "thin nails", "brittle", "weak nails", "splitting", "paper thin"]
        }
    }

    var isSkinActive: Bool {
        switch self {
        case .retinoid, .aha, .bha, .vitaminC, .benzoylPeroxide, .copperPeptide, .azelaic: return true
        default: return false
        }
    }

    var isExfoliant: Bool {
        switch self {
        case .aha, .bha, .pha, .physicalExfoliant: return true
        default: return false
        }
    }

    var isHydrating: Bool {
        switch self {
        case .humectant, .ceramide, .squalane, .centella, .snailMucin, .cuticleOil, .hairOil, .bondBuilder: return true
        default: return false
        }
    }

    var isDrying: Bool {
        switch self {
        case .acetone, .alcoholDenat, .sulfate, .benzoylPeroxide, .lightener: return true
        default: return false
        }
    }

    var isBarrierSupport: Bool {
        switch self {
        case .ceramide, .centella, .squalane, .cuticleOil, .heatProtectant, .bondBuilder: return true
        default: return false
        }
    }
}

/// What kind of step a line describes.
enum StepKind: String, Codable, CaseIterable, Sendable {
    case cleanser, toner, essence, serum, treatment, eyeCream, moisturizer, faceOil, mask, spf
    case shampoo, conditioner, hairMask, heatProtect, styling, hairOil
    case removal, cuticle, buff, dehydrator, baseCoat, color, topCoat, nailOil
    case wait, other

    var title: String {
        switch self {
        case .cleanser: return "Cleanse"
        case .toner: return "Tone"
        case .essence: return "Essence"
        case .serum: return "Serum"
        case .treatment: return "Treatment"
        case .eyeCream: return "Eye Cream"
        case .moisturizer: return "Moisturize"
        case .faceOil: return "Face Oil"
        case .mask: return "Mask"
        case .spf: return "SPF"
        case .shampoo: return "Shampoo"
        case .conditioner: return "Condition"
        case .hairMask: return "Hair Mask"
        case .heatProtect: return "Heat Protect"
        case .styling: return "Style"
        case .hairOil: return "Hair Oil"
        case .removal: return "Remove"
        case .cuticle: return "Cuticles"
        case .buff: return "Buff"
        case .dehydrator: return "Prep"
        case .baseCoat: return "Base Coat"
        case .color: return "Color"
        case .topCoat: return "Top Coat"
        case .nailOil: return "Nourish"
        case .wait: return "Wait"
        case .other: return "Step"
        }
    }

    var symbol: String {
        switch self {
        case .cleanser: return "drop.fill"
        case .toner, .essence: return "drop.fill"
        case .serum, .treatment: return "eyedropper.full"
        case .eyeCream: return "eye.fill"
        case .moisturizer: return "circle.hexagongrid.fill"
        case .faceOil, .hairOil, .nailOil: return "drop.circle.fill"
        case .mask, .hairMask: return "theatermasks.fill"
        case .spf: return "sun.max.fill"
        case .shampoo, .conditioner: return "shower.fill"
        case .heatProtect: return "flame.fill"
        case .styling: return "wind"
        case .removal: return "xmark.circle.fill"
        case .cuticle, .buff, .dehydrator: return "hand.point.up.left.fill"
        case .baseCoat, .color, .topCoat: return "paintbrush.pointed.fill"
        case .wait: return "hourglass"
        case .other: return "circle.grid.2x2"
        }
    }

    /// Canonical application order (thinnest to thickest, SPF last).
    var canonicalOrder: Int {
        switch self {
        case .removal: return 0
        case .cleanser, .shampoo, .cuticle: return 1
        case .buff: return 2
        case .toner, .conditioner, .dehydrator: return 3
        case .essence, .hairMask, .baseCoat: return 4
        case .serum, .color: return 5
        case .treatment, .topCoat: return 6
        case .eyeCream, .heatProtect: return 7
        case .moisturizer, .styling, .nailOil: return 8
        case .faceOil, .hairOil: return 9
        case .mask: return 10
        case .spf: return 11
        case .wait, .other: return 12
        }
    }

    /// Default absorption / dry time if the creator did not state one.
    var defaultWaitSeconds: Int {
        switch self {
        case .toner, .essence, .cuticle, .dehydrator: return 30
        case .serum, .moisturizer, .eyeCream, .shampoo, .baseCoat, .color, .topCoat: return 60
        case .treatment, .spf: return 90
        case .conditioner: return 120
        case .hairMask: return 300
        case .mask: return 600
        default: return 0
        }
    }

    /// Whether this step is a product worth putting on the Restock list.
    var isProduct: Bool {
        switch self {
        case .styling, .buff, .wait, .other, .cuticle: return false
        default: return true
        }
    }

    var keywords: [String] {
        switch self {
        case .spf: return ["spf", "sunscreen", "sun screen", "sunblock"]
        case .cleanser: return ["cleanser", "cleanse", "cleansing", "face wash", "micellar", "double cleanse"]
        case .toner: return ["toner", "toning", "face mist", "mist"]
        case .essence: return ["essence", "first treatment"]
        case .serum: return ["serum", "ampoule", "booster"]
        case .treatment: return ["treatment", "spot treatment", "peel", "exfoliant", "retinol", "tretinoin", "adapalene", "acid"]
        case .eyeCream: return ["eye cream", "eye gel", "eye balm"]
        case .moisturizer: return ["moisturizer", "moisturiser", "cream", "lotion", "gel cream", "emulsion", "balm"]
        case .faceOil: return ["face oil", "facial oil", "squalane oil", "squalane"]
        case .mask: return ["mask", "sheet mask", "sleeping mask"]
        case .shampoo: return ["shampoo", "co-wash", "cowash"]
        case .conditioner: return ["conditioner", "leave-in", "leave in"]
        case .hairMask: return ["hair mask", "deep condition", "deep conditioner", "repair mask", "bond repair mask"]
        case .heatProtect: return ["heat protectant", "heat protect", "thermal"]
        case .styling: return ["blow dry", "blow-dry", "blowdry", "flat iron", "curl", "curls", "diffuse", "style", "styling", "straighten", "wand"]
        case .hairOil: return ["hair oil", "scalp oil", "oil on ends", "argan", "hair serum"]
        case .removal: return ["acetone", "remove", "remover", "soak off", "soak-off"]
        case .cuticle: return ["cuticle", "cuticles", "push back"]
        case .buff: return ["buff", "buffer", "buffing", "e-file", "efile", "file"]
        case .dehydrator: return ["dehydrator", "primer", "ph bonder", "nail prep"]
        case .baseCoat: return ["base coat", "base gel", "gel base", "ridge filler"]
        case .color: return ["color", "colour", "polish", "shade", "lacquer"]
        case .topCoat: return ["top coat", "topcoat"]
        case .nailOil: return ["cuticle oil", "nail oil"]
        case .wait: return ["wait until", "let it sink", "let skin dry"]
        case .other: return []
        }
    }
}

struct BeautyRings: Codable, Equatable, Sendable {
    var hydration: Double
    var activesBalance: Double
    var barrierSafety: Double

    static let empty = BeautyRings(hydration: 0, activesBalance: 0, barrierSafety: 0)
}

struct ParsedStep: Identifiable, Codable, Equatable, Sendable {
    var id: UUID = UUID()
    var order: Int
    var title: String
    var detail: String
    var kind: StepKind
    var ingredients: [IngredientFamily]
    var waitSeconds: Int
    var hasExplicitTimer: Bool
}

struct RoutineConflict: Identifiable, Codable, Equatable, Sendable {
    var id: String { ruleID }
    var ruleID: String
    var title: String
    var explanation: String
    var fix: String
    var severity: ConflictSeverity
    var fixKind: FixKind
    var involved: [IngredientFamily]
}

struct RoutineAnalysis: Identifiable, Equatable, Sendable {
    var id: UUID = UUID()
    var title: String
    var category: RoutineCategory
    var platform: SocialPlatform
    var sourceURL: URL?
    var caption: String
    var steps: [ParsedStep]
    var conflicts: [RoutineConflict]
    var rings: BeautyRings
    var harmonyScore: Int
    var shoppingList: [String]
    var detectedFamilies: [IngredientFamily]

    var glowXP: Int { 25 }
    var totalMinutes: Int { max(1, (steps.reduce(0) { $0 + $1.waitSeconds } + steps.count * 45) / 60) }
    var worstSeverity: ConflictSeverity? { conflicts.map(\.severity).max() }
    func hasConflict(_ ruleID: String) -> Bool { conflicts.contains { $0.ruleID == ruleID } }
}

extension RoutineAnalysis: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum SocialPlatform: String, Codable, CaseIterable, Sendable {
    case tiktok
    case instagram
    case youtubeShorts
    case pinterest
    case web
    case caption
    case shelfScan
    case demo

    var displayName: String {
        switch self {
        case .tiktok: return "TikTok"
        case .instagram: return "Instagram Reel"
        case .youtubeShorts: return "YouTube Short"
        case .pinterest: return "Pinterest"
        case .web: return "Web link"
        case .caption: return "Caption"
        case .shelfScan: return "Shelf scan"
        case .demo: return "Viral demo"
        }
    }

    var symbol: String {
        switch self {
        case .tiktok: return "music.note"
        case .instagram: return "camera.circle.fill"
        case .youtubeShorts: return "play.rectangle.fill"
        case .pinterest: return "pin.fill"
        case .web: return "link"
        case .caption: return "text.quote"
        case .shelfScan: return "camera.viewfinder"
        case .demo: return "play.rectangle.fill"
        }
    }

    static func detect(_ url: URL) -> SocialPlatform {
        let host = (url.host ?? "").lowercased()
        let path = url.path.lowercased()
        if host.contains("tiktok.com") { return .tiktok }
        if host.contains("instagram.com") || host == "instagr.am" { return .instagram }
        if host == "youtu.be" || host.hasSuffix(".youtu.be") { return .youtubeShorts }
        if host.contains("youtube.com") { return path.contains("/shorts") ? .youtubeShorts : .youtubeShorts }
        if host.contains("pinterest.") || host == "pin.it" { return .pinterest }
        return .web
    }
}

enum LinkDetector {
    /// First http(s) URL inside arbitrary text (clipboard, share text, captions).
    static func firstURL(in text: String) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        for match in detector.matches(in: text, options: [], range: range) {
            if let url = match.url, let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" {
                return url
            }
        }
        return nil
    }

    static func isSocialRoutineLink(_ url: URL) -> Bool {
        switch SocialPlatform.detect(url) {
        case .tiktok, .instagram, .youtubeShorts, .pinterest: return true
        default: return false
        }
    }
}

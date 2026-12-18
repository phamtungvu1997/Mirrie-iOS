import Foundation

/// Compact Codable payload for zero-backend shareable routine deep links (mirrie://share?payload=...).
struct SharedRoutinePayload: Codable, Equatable, Sendable {
    struct Step: Codable, Equatable, Sendable {
        var title: String
        var dosage: String
        var waitSeconds: Int
    }

    var title: String
    var categoryRaw: String
    var creator: String
    var steps: [Step]
}

/// Preset payload sent from the companion mobile web quiz (/docs/quiz.html) via mirrie://onboarding?preset=...
struct OnboardingPresetPayload: Codable, Equatable, Sendable {
    var goals: [String]
    var sensitivity: String
    var timeBudget: String
    var products: [String]
    var harmonyScore: Int
    var clashSummary: String?
}

/// Compresses & encodes/decodes mirrie://share?payload=... and mirrie://onboarding?preset=... deep links.
enum RoutineShareCodec {
    static let scheme = "mirrie"

    static func encodeShareURL(_ payload: SharedRoutinePayload) -> URL? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let raw = try? encoder.encode(payload) else { return nil }
        let compressed = (try? (raw as NSData).compressed(using: .zlib) as Data) ?? raw
        let token = base64URLEncode(compressed)

        var components = URLComponents()
        components.scheme = scheme
        components.host = "share"
        components.queryItems = [URLQueryItem(name: "payload", value: token)]
        return components.url
    }

    static func decodeShareURL(_ url: URL) -> SharedRoutinePayload? {
        guard url.scheme?.lowercased() == scheme,
              url.host?.lowercased() == "share",
              let token = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "payload" })?.value,
              let data = base64URLDecode(token)
        else { return nil }

        let jsonData = (try? (data as NSData).decompressed(using: .zlib) as Data) ?? data
        return try? JSONDecoder().decode(SharedRoutinePayload.self, from: jsonData)
    }

    /// Converts a decoded SharedRoutinePayload into numbered routine caption text for SmartRoutineAnalyzer.
    static func captionText(from payload: SharedRoutinePayload) -> String {
        let header = "\(payload.title) by \(payload.creator)"
        let lines = payload.steps.enumerated().map { idx, step in
            let timerPart = step.waitSeconds > 0 ? ", wait \(step.waitSeconds) sec" : ""
            let dosagePart = step.dosage.isEmpty ? "" : " (\(step.dosage))"
            return "\(idx + 1). \(step.title)\(dosagePart)\(timerPart)"
        }
        return ([header] + lines).joined(separator: "\n")
    }

    static func encodeOnboardingPresetURL(_ preset: OnboardingPresetPayload) -> URL? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let raw = try? encoder.encode(preset) else { return nil }
        let token = base64URLEncode(raw)

        var components = URLComponents()
        components.scheme = scheme
        components.host = "onboarding"
        components.queryItems = [URLQueryItem(name: "preset", value: token)]
        return components.url
    }

    static func decodeOnboardingPresetURL(_ url: URL) -> OnboardingPresetPayload? {
        guard url.scheme?.lowercased() == scheme,
              url.host?.lowercased() == "onboarding",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        else { return nil }

        if let token = items.first(where: { $0.name == "preset" })?.value,
           let data = base64URLDecode(token),
           let decoded = try? JSONDecoder().decode(OnboardingPresetPayload.self, from: data) {
            return decoded
        }

        // Fallback: support plain query params (e.g. ?goals=Glass+Skin&sensitivity=Sensitive&score=72)
        let goals = (items.first(where: { $0.name == "goals" })?.value ?? "")
            .split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        let sensitivity = items.first(where: { $0.name == "sensitivity" })?.value ?? "Balanced"
        let timeBudget = items.first(where: { $0.name == "time" })?.value ?? "5 min Ritual"
        let products = (items.first(where: { $0.name == "products" })?.value ?? "")
            .split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        let score = Int(items.first(where: { $0.name == "score" })?.value ?? "") ?? 84
        let clash = items.first(where: { $0.name == "clash" })?.value

        guard !goals.isEmpty || !products.isEmpty || clash != nil else { return nil }
        return OnboardingPresetPayload(
            goals: goals.isEmpty ? ["Glass Skin"] : goals,
            sensitivity: sensitivity,
            timeBudget: timeBudget,
            products: products,
            harmonyScore: score,
            clashSummary: clash
        )
    }

    static func base64URLEncode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func base64URLDecode(_ string: String) -> Data? {
        var base64 = string
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = base64.count % 4
        if remainder > 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }
        return Data(base64Encoded: base64)
    }
}

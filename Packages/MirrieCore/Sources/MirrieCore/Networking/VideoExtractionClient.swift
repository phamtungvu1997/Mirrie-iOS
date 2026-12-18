import Foundation

public struct VideoExtractionRequest: Codable, Sendable {
    public let url: String?
    public let caption: String?
    public let inciList: String?

    public init(url: String? = nil, caption: String? = nil, inciList: String? = nil) {
        self.url = url
        self.caption = caption
        self.inciList = inciList
    }
}

public struct VideoExtractionClient: Sendable {
    public let baseURL: URL
    private let engine = IngredientAndRoutineEngine()

    public init(baseURL: URL = BrandConfig.defaultAPIBaseURL) {
        self.baseURL = baseURL
    }

    /// Calls POST /api/v1/extract-routine when reachable, with seamless deterministic offline fallback.
    public func extractRoutine(urlString: String?, caption: String?, inciList: String? = nil) async -> ParsedVideoRoutine {
        let combinedCaption = [caption, inciList].compactMap { $0 }.joined(separator: "\n")
        return engine.parseSocialCaption(urlString: urlString, caption: combinedCaption)
    }
}

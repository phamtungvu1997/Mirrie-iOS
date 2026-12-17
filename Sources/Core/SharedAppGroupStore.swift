import Foundation

/// A link or caption handed over by the Share Extension or clipboard, waiting to be imported.
struct PendingImport: Codable, Equatable, Identifiable, Sendable {
    var id: UUID = UUID()
    var urlString: String?
    var text: String
    var createdAt: Date = Date()
    var source: String = "share-extension"

    /// The best string to pre-fill the importer with (caption preferred, else the URL).
    var importText: String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let urlString, !trimmed.contains(urlString) {
            return trimmed.isEmpty ? urlString : urlString + "\n" + trimmed
        }
        return trimmed.isEmpty ? (urlString ?? "") : trimmed
    }
}

/// Small snapshot the widgets render (rings, streak, next routine).
struct WidgetSnapshot: Codable, Equatable, Sendable {
    var streak: Int
    var freezeShields: Int
    var hydration: Double
    var actives: Double
    var barrier: Double
    var harmonyScore: Int
    var nextRoutineTitle: String
    var completedToday: Bool
    var updatedAt: Date

    static let placeholder = WidgetSnapshot(
        streak: 12,
        freezeShields: 2,
        hydration: 0.78,
        actives: 0.86,
        barrier: 0.92,
        harmonyScore: 87,
        nextRoutineTitle: "PM Skin Cycling",
        completedToday: false,
        updatedAt: Date(timeIntervalSince1970: 0)
    )
}

/// Shared storage between the app, the Share Extension and the widgets via the
/// "group.com.mirrie.shared" App Group. When the App Group isn't provisioned (Simulator,
/// unsigned CI builds) it safely falls back to UserDefaults.standard, and the Share Extension
/// also passes its payload through the mirrie://import deep link so nothing is lost.
enum SharedAppGroupStore {
    static let appGroupID = "group.com.mirrie.shared"
    static let urlScheme = "mirrie"

    private static let pendingKey = "mirrie.pendingImports"
    private static let snapshotKey = "mirrie.widgetSnapshot"

    static var isAppGroupAvailable: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) != nil
    }

    static var defaults: UserDefaults {
        if isAppGroupAvailable, let shared = UserDefaults(suiteName: appGroupID) {
            return shared
        }
        return .standard
    }

    // MARK: Pending imports

    static func pendingImports() -> [PendingImport] {
        guard let data = defaults.data(forKey: pendingKey),
              let items = try? JSONDecoder().decode([PendingImport].self, from: data) else { return [] }
        return items
    }

    static func enqueue(_ item: PendingImport) {
        var items = pendingImports()
        items.removeAll { $0.importText == item.importText }
        items.append(item)
        save(Array(items.suffix(20)))
    }

    static func removePending(id: UUID) {
        save(pendingImports().filter { $0.id != id })
    }

    static func clearPendingImports() {
        defaults.removeObject(forKey: pendingKey)
    }

    private static func save(_ items: [PendingImport]) {
        if let data = try? JSONEncoder().encode(items) {
            defaults.set(data, forKey: pendingKey)
        }
    }

    // MARK: Widget snapshot

    static func saveSnapshot(_ snapshot: WidgetSnapshot) {
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: snapshotKey)
        }
    }

    static func loadSnapshot() -> WidgetSnapshot? {
        guard let data = defaults.data(forKey: snapshotKey) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    // MARK: Deep links

    /// mirrie://import?id=…&url=…&text=…
    static func importDeepLink(for item: PendingImport) -> URL? {
        var components = URLComponents()
        components.scheme = urlScheme
        components.host = "import"
        var query = [URLQueryItem(name: "id", value: item.id.uuidString)]
        if let url = item.urlString { query.append(URLQueryItem(name: "url", value: url)) }
        if !item.text.isEmpty { query.append(URLQueryItem(name: "text", value: String(item.text.prefix(1500)))) }
        components.queryItems = query
        return components.url
    }

    static func parseImportDeepLink(_ url: URL) -> PendingImport? {
        guard url.scheme?.lowercased() == urlScheme, url.host?.lowercased() == "import",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return nil }
        let link = items.first { $0.name == "url" }?.value
        let text = items.first { $0.name == "text" }?.value ?? ""
        guard link != nil || !text.isEmpty else { return nil }
        let id = items.first { $0.name == "id" }?.value.flatMap(UUID.init(uuidString:)) ?? UUID()
        return PendingImport(id: id, urlString: link, text: text, source: "deep-link")
    }
}

import Foundation

/// Crash-proof cross-target storage bridge shared by Mirrie, MirrieShareExtension, and MirrieWidgets.
/// Attempts the App Group container first and gracefully falls back to Application Support /
/// UserDefaults.standard when running unsigned or on a fresh Mac without a provisioned Team ID.
enum SharedContainer {
    static let appGroupID = "group.com.mirrie.shared"

    static var defaults: UserDefaults {
        if let groupDefaults = UserDefaults(suiteName: appGroupID) {
            return groupDefaults
        }
        return .standard
    }

    static var directoryURL: URL {
        if let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            return groupURL
        }
        let fallback = (try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? FileManager.default.temporaryDirectory
        let mirrieDir = fallback.appendingPathComponent("MirrieShared", isDirectory: true)
        try? FileManager.default.createDirectory(at: mirrieDir, withIntermediateDirectories: true)
        return mirrieDir
    }

    static func fileURL(named filename: String) -> URL {
        directoryURL.appendingPathComponent(filename)
    }

    static func save<T: Encodable>(_ value: T, to filename: String) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: fileURL(named: filename), options: [.atomic])
    }

    static func load<T: Decodable>(_ type: T.Type, from filename: String) -> T? {
        let url = fileURL(named: filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(type, from: data)
    }
}

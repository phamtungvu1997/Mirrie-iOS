import Foundation
import SwiftData

public enum MirrieModelContainer {
    public static var schema: Schema {
        Schema([
            Routine.self,
            RoutineStep.self,
            VanityProduct.self,
            VideoImportRecord.self,
            UserBeautyProfile.self,
            CompletionStreak.self
        ])
    }

    /// Resolves the App Group container URL with a crash-proof fallback to Application Support
    /// when running unsigned in iOS Simulator or CI test environments.
    public static func resolvedStoreURL(
        groupIdentifier: String = BrandConfig.appGroupIdentifier,
        fileName: String = "MirriePeachGlaze.store",
        customDirectory: URL? = nil
    ) -> URL {
        let baseDir: URL
        if let customDirectory {
            baseDir = customDirectory
        } else if let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupIdentifier) {
            baseDir = groupURL
        } else {
            baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
        }
        try? FileManager.default.createDirectory(at: baseDir, withIntermediateDirectories: true)
        return baseDir.appendingPathComponent(fileName)
    }

    public static func makeShared(
        groupIdentifier: String = BrandConfig.appGroupIdentifier,
        customDirectory: URL? = nil,
        inMemory: Bool = false
    ) throws -> ModelContainer {
        if inMemory {
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try ModelContainer(for: schema, configurations: [config])
        }
        let storeURL = resolvedStoreURL(groupIdentifier: groupIdentifier, customDirectory: customDirectory)
        let config = ModelConfiguration(schema: schema, url: storeURL)
        return try ModelContainer(for: schema, configurations: [config])
    }
}

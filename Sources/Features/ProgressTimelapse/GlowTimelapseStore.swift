import CoreGraphics
import Foundation
import UIKit

enum CheckInArea: String, Codable, CaseIterable, Identifiable, Sendable {
    case face = "Face & Glass Skin"
    case nails = "Hands & Nails"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .face: return "face.smiling.inverse"
        case .nails: return "hand.raised.fingers.spread.fill"
        }
    }
}

struct GlowCheckInFrame: Codable, Identifiable, Hashable, Sendable {
    var id: UUID = UUID()
    var capturedAt: Date
    var area: CheckInArea
    var streakDay: Int
    var harmonyScore: Int
    var imageFilename: String
    var note: String
}

/// Private on-device storage for Ghost-Aligned Glow Check-In frames.
/// Never uploads photos; stores JPEGs inside Application Support/MirrieTimelapse.
enum GlowTimelapseStore {
    private static let metadataFilename = "timelapse-frames.json"

    static var storageDirectory: URL {
        let base = (try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? FileManager.default.temporaryDirectory
        let dir = base.appendingPathComponent("MirrieTimelapse", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static func imageURL(for frame: GlowCheckInFrame) -> URL {
        storageDirectory.appendingPathComponent(frame.imageFilename)
    }

    static func loadFrames() -> [GlowCheckInFrame] {
        let url = storageDirectory.appendingPathComponent(metadataFilename)
        guard let data = try? Data(contentsOf: url) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([GlowCheckInFrame].self, from: data)) ?? []
    }

    static func saveFrames(_ frames: [GlowCheckInFrame]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(frames) else { return }
        try? data.write(to: storageDirectory.appendingPathComponent(metadataFilename), options: [.atomic])
    }

    @discardableResult
    static func appendFrame(
        image: UIImage,
        area: CheckInArea,
        streakDay: Int,
        harmonyScore: Int,
        note: String = "Post-routine glow check-in"
    ) -> GlowCheckInFrame? {
        let id = UUID()
        let filename = "checkin-\(id.uuidString).jpg"
        let url = storageDirectory.appendingPathComponent(filename)
        guard let jpeg = image.jpegData(compressionQuality: 0.86) else { return nil }
        do {
            try jpeg.write(to: url, options: [.atomic])
            let frame = GlowCheckInFrame(
                id: id,
                capturedAt: Date(),
                area: area,
                streakDay: streakDay,
                harmonyScore: harmonyScore,
                imageFilename: filename,
                note: note
            )
            var existing = loadFrames()
            existing.append(frame)
            saveFrames(existing)
            return frame
        } catch {
            return nil
        }
    }

    static func loadImage(for frame: GlowCheckInFrame) -> UIImage? {
        UIImage(contentsOfFile: imageURL(for: frame).path)
    }

    static func clearAll() {
        try? FileManager.default.removeItem(at: storageDirectory)
    }

    /// Seeds deterministic multi-day luminous synthetic frames for Simulator / Creator Mode.
    @discardableResult
    static func ensureDemoFrames(streak: Int = 14, harmonyScore: Int = 96) -> [GlowCheckInFrame] {
        let current = loadFrames()
        if current.count >= 4 { return current }
        let cal = Calendar.current
        let today = Date()
        let dayOffsets = [-12, -8, -4, 0]
        let scores = [78, 86, 92, harmonyScore]
        var seeded: [GlowCheckInFrame] = []

        for (index, offset) in dayOffsets.enumerated() {
            let date = cal.date(byAdding: .day, value: offset, to: today) ?? today
            let dayNum = max(1, streak + offset)
            let img = renderSyntheticGlowFrame(
                dayNumber: dayNum,
                harmonyScore: scores[index],
                warmth: CGFloat(index) / 3.0
            )
            let id = UUID()
            let filename = "demo-glow-day-\(dayNum)-\(index).jpg"
            let url = storageDirectory.appendingPathComponent(filename)
            if let data = img.jpegData(compressionQuality: 0.88) {
                try? data.write(to: url, options: [.atomic])
                seeded.append(GlowCheckInFrame(
                    id: id,
                    capturedAt: date,
                    area: .face,
                    streakDay: dayNum,
                    harmonyScore: scores[index],
                    imageFilename: filename,
                    note: index == dayOffsets.count - 1 ? "Glass Skin Peak" : "Day \(dayNum) Barrier Check-In"
                ))
            }
        }
        saveFrames(seeded)
        return seeded
    }

    static func renderSyntheticGlowFrame(dayNumber: Int, harmonyScore: Int, warmth: CGFloat) -> UIImage {
        let size = CGSize(width: 720, height: 1280)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size)
            let topColor = UIColor(
                red: 0.96 - warmth * 0.04,
                green: 0.90 + warmth * 0.03,
                blue: 0.94 + warmth * 0.02,
                alpha: 1
            )
            let bottomColor = UIColor(
                red: 0.10 + warmth * 0.05,
                green: 0.12 + warmth * 0.06,
                blue: 0.18 + warmth * 0.04,
                alpha: 1
            )
            let colors = [topColor.cgColor, bottomColor.cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                ctx.cgContext.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: size.width * 0.5, y: 0),
                    end: CGPoint(x: size.width * 0.5, y: size.height),
                    options: []
                )
            }

            // Soft luminous pearl glow silhouette representing face/skin check-in
            let ovalRect = CGRect(x: size.width * 0.22, y: size.height * 0.20, width: size.width * 0.56, height: size.height * 0.44)
            ctx.cgContext.setFillColor(UIColor.white.withAlphaComponent(0.24 + warmth * 0.14).cgColor)
            ctx.cgContext.fillEllipse(in: ovalRect)

            ctx.cgContext.setStrokeColor(UIColor.white.withAlphaComponent(0.55).cgColor)
            ctx.cgContext.setLineWidth(4)
            ctx.cgContext.strokeEllipse(in: ovalRect.insetBy(dx: 8, dy: 8))

            let title = "DAY \(dayNumber) • GLOW CHECK-IN" as NSString
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 32, weight: .heavy),
                .foregroundColor: UIColor.white
            ]
            let tSize = title.size(withAttributes: attrs)
            title.draw(at: CGPoint(x: (size.width - tSize.width) / 2, y: size.height * 0.72), withAttributes: attrs)

            let sub = "Barrier Harmony \(harmonyScore)%" as NSString
            let subAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .semibold),
                .foregroundColor: UIColor.white.withAlphaComponent(0.85)
            ]
            let sSize = sub.size(withAttributes: subAttrs)
            sub.draw(at: CGPoint(x: (size.width - sSize.width) / 2, y: size.height * 0.77), withAttributes: subAttrs)
        }
    }
}

import AVFoundation
import CoreGraphics
import CoreVideo
import Foundation
import UIKit

enum GlowTimelapseExportError: Error, LocalizedError, Sendable {
    case noFramesAvailable
    case writerInitializationFailed
    case pixelBufferCreationFailed
    case exportFailed(String)

    var errorDescription: String? {
        switch self {
        case .noFramesAvailable: return "Capture at least one Glow Check-In photo before exporting."
        case .writerInitializationFailed: return "Could not initialize the MP4 video writer."
        case .pixelBufferCreationFailed: return "Could not allocate a 9:16 video frame buffer."
        case .exportFailed(let reason): return "Timelapse export failed: \(reason)"
        }
    }
}

struct TimelapseExportConfig: Sendable {
    var width: Int = 720
    var height: Int = 1280
    var fps: Int32 = 30
    var durationSeconds: Double = 5.0
    var streakDays: Int
    var harmonyScore: Int
    var routineTitle: String

    var totalFrames: Int {
        max(30, Int(Double(fps) * durationSeconds))
    }
}

/// Off-@MainActor 9:16 MP4 timelapse video generator using AVAssetWriter + strictly monotonic CMTime.
struct GlowTimelapseExporter: Sendable {
    /// Exports a smooth 5-second 9:16 MP4 Glow Progress Reel overlaid with Streak & Harmony Ring badges.
    func exportReel(
        imageURLs: [URL],
        config: TimelapseExportConfig,
        outputURL: URL? = nil
    ) async throws -> URL {
        guard !imageURLs.isEmpty else {
            throw GlowTimelapseExportError.noFramesAvailable
        }

        let destination = outputURL ?? FileManager.default.temporaryDirectory
            .appendingPathComponent("Mirrie-Glow-Timelapse-\(UUID().uuidString).mp4")

        return try await Task.detached(priority: .userInitiated) {
            // Always pre-delete any existing output file before AVAssetWriter.startWriting()
            if FileManager.default.fileExists(atPath: destination.path) {
                try? FileManager.default.removeItem(at: destination)
            }

            let cgImages: [CGImage] = imageURLs.compactMap { url in
                UIImage(contentsOfFile: url.path)?.cgImage
            }
            guard !cgImages.isEmpty else {
                throw GlowTimelapseExportError.noFramesAvailable
            }

            let writer: AVAssetWriter
            do {
                writer = try AVAssetWriter(outputURL: destination, fileType: .mp4)
            } catch {
                throw GlowTimelapseExportError.writerInitializationFailed
            }

            let videoSettings: [String: Any] = [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: config.width,
                AVVideoHeightKey: config.height,
                AVVideoCompressionPropertiesKey: [
                    AVVideoAverageBitRateKey: 3_500_000,
                    AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
                ]
            ]

            let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
            writerInput.expectsMediaDataInRealTime = false

            let pixelAttributes: [String: Any] = [
                kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32ARGB),
                kCVPixelBufferWidthKey as String: config.width,
                kCVPixelBufferHeightKey as String: config.height
            ]

            let adaptor = AVAssetWriterInputPixelBufferAdaptor(
                assetWriterInput: writerInput,
                sourcePixelBufferAttributes: pixelAttributes
            )

            guard writer.canAdd(writerInput) else {
                throw GlowTimelapseExportError.writerInitializationFailed
            }
            writer.add(writerInput)

            guard writer.startWriting() else {
                throw GlowTimelapseExportError.exportFailed(writer.error?.localizedDescription ?? "startWriting failed")
            }
            writer.startSession(atSourceTime: .zero)

            let totalFrames = config.totalFrames
            let framesPerSlide = max(1, totalFrames / cgImages.count)

            for frameIndex in 0..<totalFrames {
                while !writerInput.isReadyForMoreMediaData {
                    try await Task.sleep(nanoseconds: 5_000_000)
                }

                let slideIndex = min(cgImages.count - 1, frameIndex / framesPerSlide)
                let nextSlideIndex = min(cgImages.count - 1, slideIndex + 1)
                let localFrame = frameIndex - (slideIndex * framesPerSlide)
                let blendStart = max(0, framesPerSlide - 8)
                let blendAlpha: CGFloat = (slideIndex != nextSlideIndex && localFrame >= blendStart)
                    ? CGFloat(localFrame - blendStart) / 8.0
                    : 0.0

                guard let buffer = Self.makePixelBuffer(
                    primary: cgImages[slideIndex],
                    secondary: blendAlpha > 0 ? cgImages[nextSlideIndex] : nil,
                    blendAlpha: blendAlpha,
                    config: config,
                    progress: Double(frameIndex) / Double(max(1, totalFrames - 1)),
                    pool: adaptor.pixelBufferPool
                ) else {
                    throw GlowTimelapseExportError.pixelBufferCreationFailed
                }

                // Strictly monotonic CMTime presentation timestamp
                let presentationTime = CMTime(value: CMTimeValue(frameIndex), timescale: config.fps)
                if !adaptor.append(buffer, withPresentationTime: presentationTime) {
                    throw GlowTimelapseExportError.exportFailed(writer.error?.localizedDescription ?? "append failed")
                }
            }

            writerInput.markAsFinished()
            await withCheckedContinuation { continuation in
                writer.finishWriting {
                    continuation.resume()
                }
            }

            if writer.status == .completed {
                return destination
            } else {
                throw GlowTimelapseExportError.exportFailed(writer.error?.localizedDescription ?? "unknown writer status")
            }
        }.value
    }

    private static func makePixelBuffer(
        primary: CGImage,
        secondary: CGImage?,
        blendAlpha: CGFloat,
        config: TimelapseExportConfig,
        progress: Double,
        pool: CVPixelBufferPool?
    ) -> CVPixelBuffer? {
        var pixelBuffer: CVPixelBuffer?
        let status: CVReturn
        if let pool {
            status = CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pixelBuffer)
        } else {
            let attrs = [
                kCVPixelBufferCGImageCompatibilityKey: true,
                kCVPixelBufferCGBitmapContextCompatibilityKey: true
            ] as CFDictionary
            status = CVPixelBufferCreate(
                kCFAllocatorDefault,
                config.width,
                config.height,
                kCVPixelFormatType_32ARGB,
                attrs,
                &pixelBuffer
            )
        }

        guard status == kCVReturnSuccess, let buffer = pixelBuffer else { return nil }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }

        guard let baseAddress = CVPixelBufferGetBaseAddress(buffer),
              let context = CGContext(
                data: baseAddress,
                width: config.width,
                height: config.height,
                bitsPerComponent: 8,
                bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
              )
        else { return nil }

        let canvas = CGRect(x: 0, y: 0, width: config.width, height: config.height)
        context.setFillColor(CGColor(red: 0.04, green: 0.05, blue: 0.07, alpha: 1))
        context.fill(canvas)

        context.draw(primary, in: canvas)
        if let secondary, blendAlpha > 0 {
            context.saveGState()
            context.setAlpha(blendAlpha)
            context.draw(secondary, in: canvas)
            context.restoreGState()
        }

        // Bottom frosted HUD card with Streak & Harmony Ring badge
        let cardRect = CGRect(x: 44, y: 56, width: config.width - 88, height: 156)
        let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 32, cornerHeight: 32, transform: nil)
        context.saveGState()
        context.setFillColor(CGColor(red: 0.07, green: 0.08, blue: 0.11, alpha: 0.78))
        context.addPath(cardPath)
        context.fillPath()
        context.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.22))
        context.setLineWidth(2)
        context.addPath(cardPath)
        context.strokePath()
        context.restoreGState()

        // Luminous Harmony Ring arc
        let ringCenter = CGPoint(x: cardRect.minX + 74, y: cardRect.midY)
        let ringRadius: CGFloat = 42
        context.setStrokeColor(CGColor(red: 0.20, green: 0.84, blue: 0.30, alpha: 0.24))
        context.setLineWidth(10)
        context.addArc(center: ringCenter, radius: ringRadius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.strokePath()

        let sweep = CGFloat(min(1.0, max(0.15, Double(config.harmonyScore) / 100.0 * (0.4 + 0.6 * progress)))) * .pi * 2
        context.setStrokeColor(CGColor(red: 0.20, green: 0.84, blue: 0.30, alpha: 1.0))
        context.setLineCap(.round)
        context.addArc(center: ringCenter, radius: ringRadius, startAngle: .pi / 2, endAngle: .pi / 2 - sweep, clockwise: true)
        context.strokePath()

        // Progress bar at top
        let barBg = CGRect(x: 44, y: config.height - 64, width: config.width - 88, height: 8)
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.25))
        context.fill(barBg)
        let barFill = CGRect(x: CGFloat(44), y: CGFloat(config.height - 64), width: CGFloat(config.width - 88) * CGFloat(progress), height: CGFloat(8))
        context.setFillColor(CGColor(red: 1, green: 0.30, blue: 0.47, alpha: 1))
        context.fill(barFill)

        return buffer
    }
}

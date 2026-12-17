import AVFoundation
import CoreHaptics
import UIKit

enum MirrieSound: Hashable, Sendable {
    case pop
    case select
    case lockOn
    case tick
    case complete
    case fanfare
    case none
}

/// Zero-asset sound design: every sound is synthesized procedurally with AVAudioEngine
/// (marimba partials, bubble pitch glides, chirps), paired with CoreHaptics patterns.
/// Everything fails soft so the iOS Simulator and CI never crash on missing hardware.
@MainActor
final class SoundAndHapticsEngine {
    static let shared = SoundAndHapticsEngine()

    var isSoundEnabled = true
    var isHapticsEnabled = true

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat?
    private var isConfigured = false
    private var didFailConfiguration = false
    private var buffers: [MirrieSound: AVAudioPCMBuffer] = [:]
    private var hapticEngine: CHHapticEngine?
    private let isRunningTests: Bool

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)
        isRunningTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    // MARK: Public API

    /// Touch-down feedback for tactile buttons: rigid impact + procedural pop.
    func tap(_ sound: MirrieSound = .pop) {
        impact(.rigid)
        play(sound)
    }

    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .rigid, intensity: CGFloat = 1) {
        guard isHapticsEnabled, !isRunningTests else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }

    func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        guard isHapticsEnabled, !isRunningTests else { return }
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }

    func lockOn() {
        play(.lockOn)
        playPattern([(0, 0.6, 0.9), (0.08, 1.0, 1.0)])
    }

    func timerTick() {
        play(.tick)
        impact(.light, intensity: 0.6)
    }

    func celebrate() {
        play(.complete)
        playPattern([(0, 0.7, 0.5), (0.1, 0.8, 0.6), (0.2, 0.9, 0.7), (0.32, 1.0, 1.0)])
    }

    func chestFanfare() {
        play(.fanfare)
        playPattern([(0, 1.0, 0.3), (0.12, 0.6, 0.8), (0.24, 1.0, 1.0), (0.5, 0.8, 0.4)])
    }

    func play(_ sound: MirrieSound) {
        guard isSoundEnabled, !isRunningTests, sound != .none else { return }
        configureIfNeeded()
        guard isConfigured, let format else { return }
        let buffer: AVAudioPCMBuffer
        if let cached = buffers[sound] {
            buffer = cached
        } else {
            guard let made = Self.render(Self.notes(for: sound), format: format) else { return }
            buffers[sound] = made
            buffer = made
        }
        if !engine.isRunning {
            do { try engine.start() } catch { return }
        }
        player.scheduleBuffer(buffer, at: nil, options: [.interrupts], completionHandler: nil)
        if !player.isPlaying { player.play() }
    }

    // MARK: Haptic patterns (time, intensity, sharpness)

    private func playPattern(_ taps: [(Double, Float, Float)]) {
        guard isHapticsEnabled, !isRunningTests else { return }
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            notify(.success)
            return
        }
        do {
            if hapticEngine == nil {
                let engine = try CHHapticEngine()
                engine.isAutoShutdownEnabled = true
                hapticEngine = engine
            }
            try hapticEngine?.start()
            let events = taps.map { tap in
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: tap.1),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: tap.2)
                    ],
                    relativeTime: tap.0
                )
            }
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try hapticEngine?.makePlayer(with: pattern)
            try player?.start(atTime: CHHapticTimeImmediate)
        } catch {
            notify(.success)
        }
    }

    // MARK: Audio engine

    private func configureIfNeeded() {
        guard !isConfigured, !didFailConfiguration, let format else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.55
        do {
            try engine.start()
            isConfigured = true
        } catch {
            didFailConfiguration = true
        }
    }

    // MARK: Procedural synthesis

    enum Timbre: Sendable { case marimba, bubble, chirp, bell }

    struct Note: Sendable {
        var frequency: Double
        var start: Double
        var duration: Double
        var timbre: Timbre
        var gain: Double = 0.5
    }

    static func notes(for sound: MirrieSound) -> [Note] {
        switch sound {
        case .pop:
            return [Note(frequency: 620, start: 0, duration: 0.09, timbre: .bubble, gain: 0.55)]
        case .select:
            return [Note(frequency: 783.99, start: 0, duration: 0.12, timbre: .marimba, gain: 0.45)]
        case .lockOn:
            return [
                Note(frequency: 1318.5, start: 0, duration: 0.07, timbre: .chirp, gain: 0.35),
                Note(frequency: 1760, start: 0.07, duration: 0.1, timbre: .chirp, gain: 0.35)
            ]
        case .tick:
            return [Note(frequency: 2093, start: 0, duration: 0.04, timbre: .marimba, gain: 0.25)]
        case .complete:
            return [523.25, 659.25, 783.99, 1046.5].enumerated().map { index, freq in
                Note(frequency: freq, start: Double(index) * 0.09, duration: 0.45, timbre: .marimba, gain: 0.4)
            }
        case .fanfare:
            return [
                Note(frequency: 392, start: 0, duration: 0.14, timbre: .bell, gain: 0.35),
                Note(frequency: 523.25, start: 0.12, duration: 0.14, timbre: .bell, gain: 0.35),
                Note(frequency: 659.25, start: 0.24, duration: 0.14, timbre: .bell, gain: 0.35),
                Note(frequency: 783.99, start: 0.36, duration: 0.6, timbre: .bell, gain: 0.3),
                Note(frequency: 1046.5, start: 0.36, duration: 0.6, timbre: .bell, gain: 0.25)
            ]
        case .none:
            return []
        }
    }

    static func render(_ notes: [Note], format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let total = notes.map { $0.start + $0.duration }.max() ?? 0.05
        let frameCount = AVAudioFrameCount(Int(total * sampleRate) + 512)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frameCount
        let count = Int(frameCount)
        for i in 0..<count { channel[i] = 0 }

        for note in notes {
            let startFrame = Int(note.start * sampleRate)
            let length = Int(note.duration * sampleRate)
            var phase = 0.0
            var overtonePhase = 0.0
            for n in 0..<length {
                let index = startFrame + n
                guard index < count else { break }
                let t = Double(n) / sampleRate
                let attack = min(1, t / 0.004)
                var sample = 0.0
                switch note.timbre {
                case .marimba:
                    phase += 2 * .pi * note.frequency / sampleRate
                    overtonePhase += 2 * .pi * note.frequency * 3.98 / sampleRate
                    sample = sin(phase) * exp(-t * 9) + 0.35 * sin(overtonePhase) * exp(-t * 38)
                case .bubble:
                    let glide = note.frequency * (1 + 0.9 * (1 - exp(-t * 45)))
                    phase += 2 * .pi * glide / sampleRate
                    sample = sin(phase) * exp(-t * 32)
                case .chirp:
                    let sweep = note.frequency * (1 + t * 6)
                    phase += 2 * .pi * sweep / sampleRate
                    sample = sin(phase) * exp(-t * 26)
                case .bell:
                    phase += 2 * .pi * note.frequency / sampleRate
                    overtonePhase += 2 * .pi * note.frequency * 2.76 / sampleRate
                    sample = (sin(phase) + 0.4 * sin(overtonePhase)) * exp(-t * 5)
                }
                channel[index] += Float(sample * attack * note.gain)
            }
        }
        for i in 0..<count { channel[i] = max(-0.95, min(0.95, channel[i])) }
        return buffer
    }
}

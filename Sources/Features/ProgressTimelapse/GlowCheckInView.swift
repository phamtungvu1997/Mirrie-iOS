import PhotosUI
import SwiftUI

/// Ghost-Aligned Progress Timelapse Check-In & 9:16 MP4 Reel Exporter.
struct GlowCheckInView: View {
    @Environment(\.dismiss) private var dismiss

    let streakDays: Int
    let harmonyScore: Int
    let routineTitle: String

    @State private var selectedArea: CheckInArea = .face
    @State private var ghostOpacity: Double = 0.36
    @State private var frames: [GlowCheckInFrame] = []
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var isExporting = false
    @State private var exportedReelURL: URL?
    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    areaPicker
                    ghostAlignmentStage
                    timelineStrip
                    exportSection
                }
                .padding(20)
            }
            .background(MirrieTheme.porcelain.ignoresSafeArea())
            .navigationTitle("Glow Timelapse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.subheadline, design: .default).weight(.bold))
                }
            }
        }
        .onAppear {
            frames = GlowTimelapseStore.ensureDemoFrames(streak: streakDays, harmonyScore: harmonyScore)
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    if let saved = GlowTimelapseStore.appendFrame(
                        image: image,
                        area: selectedArea,
                        streakDay: streakDays,
                        harmonyScore: harmonyScore
                    ) {
                        frames.append(saved)
                        statusMessage = "Saved private on-device check-in for Day \(streakDays)."
                        SoundAndHapticsEngine.shared.tap(.complete)
                    }
                }
            }
        }
    }

    private var areaPicker: some View {
        Picker("Check-In Area", selection: $selectedArea) {
            ForEach(CheckInArea.allCases) { area in
                Label(area.rawValue, systemImage: area.symbol).tag(area)
            }
        }
        .pickerStyle(.segmented)
    }

    private var ghostAlignmentStage: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.08, green: 0.10, blue: 0.14), Color(red: 0.14, green: 0.16, blue: 0.22)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 300)

                if let lastFrame = frames.last, let uiImage = GlowTimelapseStore.loadImage(for: lastFrame) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .opacity(ghostOpacity)
                }

                // Alignment guide oval / hand frame
                VStack(spacing: 8) {
                    Image(systemName: selectedArea == .face ? "face.dashed" : "hand.raised")
                        .font(.system(size: 74, weight: .ultraLight))
                        .foregroundStyle(Color.white.opacity(0.85))
                    Text("Align with Ghost Outline")
                        .font(.system(.caption, design: .default).weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())
                        .foregroundStyle(.white)
                }

                VStack {
                    HStack {
                        Label("On-Device Private", systemImage: "lock.fill")
                            .font(.system(.caption2, design: .default).weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.ultraThinMaterial, in: Capsule())
                            .foregroundStyle(.white)
                        Spacer()
                        Text("🔥 \(streakDays)d • \(harmonyScore)%")
                            .font(.system(.caption2, design: .default).weight(.heavy))
                            .monospacedDigit()
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.ultraThinMaterial, in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .padding(14)
                    Spacer()
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
            )

            HStack(spacing: 12) {
                Text("Ghost Guide")
                    .font(.system(.caption, design: .default).weight(.bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                Slider(value: $ghostOpacity, in: 0.1...0.8)
                    .tint(MirrieTheme.sorbetRose)
            }

            HStack(spacing: 12) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Label("Add Check-In Photo", systemImage: "camera.viewfinder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, cornerRadius: 18, minHeight: 50))

                Button {
                    let img = GlowTimelapseStore.renderSyntheticGlowFrame(
                        dayNumber: streakDays,
                        harmonyScore: harmonyScore,
                        warmth: 1.0
                    )
                    if let saved = GlowTimelapseStore.appendFrame(
                        image: img,
                        area: selectedArea,
                        streakDay: streakDays,
                        harmonyScore: harmonyScore,
                        note: "Day \(streakDays) Check-In"
                    ) {
                        frames.append(saved)
                        statusMessage = "Captured Day \(streakDays) check-in frame!"
                        SoundAndHapticsEngine.shared.tap(.complete)
                    }
                } label: {
                    Label("Snap Now", systemImage: "camera.aperture")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, cornerRadius: 18, minHeight: 50))
            }
        }
        .padding(16)
        .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(MirrieTheme.coolPearl, lineWidth: 1.5)
        )
    }

    private var timelineStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Saved Check-In Frames (\(frames.count))")
                    .font(.system(.headline, design: .default).weight(.heavy))
                    .foregroundStyle(MirrieTheme.ink)
                Spacer()
                Text("9:16 Reel Ready")
                    .font(.system(.caption, design: .default).weight(.bold))
                    .foregroundStyle(MirrieTheme.electricMatcha)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(frames) { frame in
                        VStack(spacing: 6) {
                            if let img = GlowTimelapseStore.loadImage(for: frame) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 72, height: 112)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            Text("Day \(frame.streakDay)")
                                .font(.system(.caption2, design: .default).weight(.bold))
                                .monospacedDigit()
                                .foregroundStyle(MirrieTheme.inkSecondary)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(MirrieTheme.coolPearl, lineWidth: 1.5)
        )
    }

    private var exportSection: some View {
        VStack(spacing: 12) {
            Button {
                exportTimelapse()
            } label: {
                HStack(spacing: 10) {
                    if isExporting {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "film.stack.fill")
                    }
                    Text(isExporting ? "Rendering 9:16 MP4 Reel…" : "Export 5s Glow Progress Reel (MP4)")
                }
                .frame(maxWidth: .infinity)
            }
            .disabled(isExporting || frames.isEmpty)
            .buttonStyle(Tactile3DButtonStyle(variant: .matcha, cornerRadius: 20, minHeight: 56))

            if let exportedReelURL {
                ShareLink(
                    item: exportedReelURL,
                    subject: Text("My Mirrie Glow Progress Reel"),
                    message: Text("🔥 \(streakDays)-day Mirrie Glow Streak • Harmony \(harmonyScore)%")
                ) {
                    Label("Share 9:16 Reel to TikTok / IG", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, cornerRadius: 20, minHeight: 54))
            }

            if let statusMessage {
                Text(statusMessage)
                    .font(.system(.caption, design: .default).weight(.semibold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func exportTimelapse() {
        isExporting = true
        statusMessage = nil
        let urls = frames.map { GlowTimelapseStore.imageURL(for: $0) }
        let config = TimelapseExportConfig(
            streakDays: streakDays,
            harmonyScore: harmonyScore,
            routineTitle: routineTitle
        )
        Task {
            do {
                let output = try await GlowTimelapseExporter().exportReel(imageURLs: urls, config: config)
                await MainActor.run {
                    exportedReelURL = output
                    isExporting = false
                    statusMessage = "9:16 MP4 exported cleanly (5.0s • 30fps) and ready to share!"
                    SoundAndHapticsEngine.shared.celebrate()
                }
            } catch {
                await MainActor.run {
                    isExporting = false
                    statusMessage = error.localizedDescription
                }
            }
        }
    }
}

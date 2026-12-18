import AVFoundation
import PhotosUI
import SwiftUI
import UIKit

/// Screen 10 — Cal AI Live Viewfinder Shelf Scanner.
/// Edge-to-edge camera/simulator viewfinder with 4 glowing mint breathing brackets, floating AR glass pills,
/// red dashed clash arc, mode pills (Full Shelf | Single Ingredient OCR | Photos), contextual camera permission
/// with "Open iOS Settings ↗" fallback, and tactile 3D circular shutter button.
struct ScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var mode: ScanMode = .fullShelf
    @State private var breathing = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var analysisResult: RoutineAnalysis?
    @State private var cameraAuthStatus: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    @State private var isLiveCameraActive = false
    @State private var camera = CameraController()

    enum ScanMode: String, CaseIterable, Identifiable {
        case fullShelf = "Full Shelf"
        case singleOCR = "Single Ingredient OCR"
        case photos = "Photos"
        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            // Edge-to-edge camera feed or rich simulated bathroom counter
            if isLiveCameraActive && CameraController.isCameraAvailable && cameraAuthStatus == .authorized {
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()
            } else {
                simulatedBathroomCounter
                    .ignoresSafeArea()
            }

            // Subtle dark vignette for crisp AR pill readability
            LinearGradient(
                colors: [Color.black.opacity(0.55), Color.clear, Color.black.opacity(0.72)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top HUD
                HStack {
                    Tactile3DCircleButton(
                        systemImage: "xmark",
                        size: 42,
                        fill: Color(hex: 0x151821).opacity(0.88),
                        lip: Color.black,
                        border: Color.white.opacity(0.25),
                        foreground: .white
                    ) {
                        camera.stop()
                        dismiss()
                    }
                    .accessibilityLabel("Close scanner")

                    Spacer()

                    HStack(spacing: 6) {
                        Circle().fill(MirrieTheme.electricMatcha).frame(width: 8, height: 8)
                        Text("MIRRIE AI LENS")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .tracking(1.0)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))

                    Spacer()

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 42, height: 42)
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
                    }
                    .accessibilityLabel("Pick photo from library")
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 12)

                // Denied camera permission fallback banner (only shown if explicitly denied)
                if cameraAuthStatus == .denied || cameraAuthStatus == .restricted {
                    HStack(spacing: 10) {
                        Text("Camera access is off.")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Button("Open iOS Settings ↗") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.system(.caption, design: .rounded).weight(.heavy))
                        .foregroundStyle(MirrieTheme.electricMatcha)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(hex: 0x151821).opacity(0.92), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(MirrieTheme.electricMatcha.opacity(0.5), lineWidth: 1.5))
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.top, 10)
                }

                Spacer()

                // Center Viewfinder with 4 thick glowing mint breathing brackets + AR Clash Pills
                ZStack {
                    ViewfinderBrackets(color: MirrieTheme.electricMatcha)
                        .frame(width: 300, height: 300)
                        .scaleEffect(breathing ? 1.02 : 0.98)

                    // Floating AR Glass Pills locked onto bathroom counter bottles
                    VStack(spacing: 18) {
                        HStack {
                            arGlassPill(text: "✓ CeraVe Cleanser", tint: MirrieTheme.electricMatcha, iconColor: MirrieTheme.electricMatcha)
                            Spacer()
                        }
                        .padding(.horizontal, 12)

                        // Clash pair connected by red dashed arc
                        ZStack {
                            // Red dashed arc connecting Glycolic Acid 7% <-> Tretinoin / Retinol
                            Path { path in
                                path.move(to: CGPoint(x: 78, y: 24))
                                path.addQuadCurve(to: CGPoint(x: 222, y: 24), control: CGPoint(x: 150, y: -22))
                            }
                            .stroke(MirrieTheme.sorbetRose, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [6, 5]))
                            .frame(width: 300, height: 48)

                            HStack(spacing: 10) {
                                arGlassPill(text: "⚠️ Glycolic Acid 7%", tint: MirrieTheme.sorbetRose, iconColor: MirrieTheme.sorbetRose)
                                Spacer()
                                arGlassPill(text: "⚠️ Retinol 0.5%", tint: MirrieTheme.sorbetRose, iconColor: MirrieTheme.sorbetRose)
                            }
                        }

                        // Floating Clash Detected pill
                        HStack(spacing: 8) {
                            Text("⚡")
                            Text("Clash Detected! Tap Shutter to Fix")
                                .font(.system(.caption, design: .rounded).weight(.heavy))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(MirrieTheme.sorbetRose, in: Capsule())
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.45), lineWidth: 1.5))
                        .shadow(color: MirrieTheme.sorbetRose.opacity(0.45), radius: 10, y: 4)
                    }
                    .frame(width: 320)
                }

                Spacer()

                // Bottom Mode Pills + Tactile 3D Circular Shutter Button
                VStack(spacing: 18) {
                    HStack(spacing: 8) {
                        ForEach(ScanMode.allCases) { item in
                            let selected = mode == item
                            Button {
                                SoundAndHapticsEngine.shared.tap(.select)
                                withAnimation(MirrieTheme.Motion.snappy) { mode = item }
                            } label: {
                                Text(item.rawValue)
                                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                                    .foregroundStyle(selected ? Color(hex: 0x0B0D12) : .white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selected ? MirrieTheme.electricMatcha : Color.white.opacity(0.14), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Tactile 3D Circular Shutter Button
                    Button {
                        SoundAndHapticsEngine.shared.lockOn()
                        triggerScan()
                    } label: {
                        ZStack {
                            Circle()
                                .strokeBorder(Color.white.opacity(0.85), lineWidth: 4)
                                .frame(width: 78, height: 78)
                            Circle()
                                .fill(MirrieTheme.electricMatcha)
                                .frame(width: 62, height: 62)
                                .overlay {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 24, weight: .heavy))
                                        .foregroundStyle(.white)
                                }
                        }
                    }
                    .buttonStyle(
                        Tactile3DCircleStyle(
                            fill: Color.clear,
                            lip: MirrieTheme.electricMatchaLip.opacity(0.75),
                            border: Color.clear,
                            lipDepth: 4
                        )
                    )
                    .accessibilityLabel("Scan Shelf & Fix Clashes")
                    .accessibilityIdentifier("scanner.shutter")
                }
                .padding(.bottom, 28)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.scanner")
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                breathing = true
            }
            if cameraAuthStatus == .authorized && CameraController.isCameraAvailable {
                isLiveCameraActive = true
                camera.start()
            }
        }
        .onDisappear { camera.stop() }
        .onChange(of: selectedPhotoItem) { _, item in
            guard let item else { return }
            Task {
                var detectedCodes: [String] = []
                if let data = try? await item.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data),
                   let cgImage = uiImage.cgImage {
                    detectedCodes = await VisionBarcodeScanner().detectBarcodes(in: cgImage)
                }
                let outcome = await FoundationModelAnalyzer().analyze(
                    rawText: DemoRoutines.ahaDemoCaption,
                    barcodes: detectedCodes,
                    platform: .shelfScan
                )
                await MainActor.run {
                    analysisResult = outcome.analysis
                }
            }
        }
        .sheet(item: $analysisResult) { result in
            AnalysisResultView(analysis: result) {
                dismiss()
            }
        }
    }

    private func triggerScan() {
        Task {
            if cameraAuthStatus == .notDetermined && CameraController.isCameraAvailable && !LaunchConfiguration.isRunningTests {
                let granted = await CameraController.requestAccess()
                await MainActor.run {
                    cameraAuthStatus = AVCaptureDevice.authorizationStatus(for: .video)
                    if granted {
                        isLiveCameraActive = true
                        camera.start()
                    }
                }
            }
            let demoBarcodes = CosmeticBarcodeCatalog.demoShelfBarcodes.map(\.barcode)
            let outcome = await FoundationModelAnalyzer().analyze(
                rawText: DemoRoutines.ahaDemoCaption,
                barcodes: demoBarcodes,
                platform: .shelfScan
            )
            await MainActor.run {
                analysisResult = outcome.analysis
            }
        }
    }

    private var simulatedBathroomCounter: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x161B26), Color(hex: 0x0F131C), Color(hex: 0x1B2130)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            // Soft bathroom vanity mirror glow & miniature shelf bottles in background
            VStack {
                Spacer()
                HStack(spacing: 26) {
                    GlossyBeautyTokenView(token: .cleanser, size: 78).opacity(0.85)
                    GlossyBeautyTokenView(token: .dropper, size: 74).opacity(0.90)
                    GlossyBeautyTokenView(token: .retinol, size: 80).opacity(0.92)
                    GlossyBeautyTokenView(token: .creamJar, size: 70).opacity(0.82)
                }
                .padding(.bottom, 220)
            }
        }
    }

    private func arGlassPill(text: String, tint: Color, iconColor: Color) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(tint, lineWidth: 1.8))
            .shadow(color: tint.opacity(0.35), radius: 8, y: 3)
    }
}

/// 4 thick, rounded glowing mint viewfinder brackets.
private struct ViewfinderBrackets: View {
    let color: Color
    var length: CGFloat = 38
    var thickness: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Path { p in
                // Top-left
                p.move(to: CGPoint(x: 0, y: length))
                p.addLine(to: CGPoint(x: 0, y: 12))
                p.addQuadCurve(to: CGPoint(x: 12, y: 0), control: .zero)
                p.addLine(to: CGPoint(x: length, y: 0))
                // Top-right
                p.move(to: CGPoint(x: w - length, y: 0))
                p.addLine(to: CGPoint(x: w - 12, y: 0))
                p.addQuadCurve(to: CGPoint(x: w, y: 12), control: CGPoint(x: w, y: 0))
                p.addLine(to: CGPoint(x: w, y: length))
                // Bottom-left
                p.move(to: CGPoint(x: 0, y: h - length))
                p.addLine(to: CGPoint(x: 0, y: h - 12))
                p.addQuadCurve(to: CGPoint(x: 12, y: h), control: CGPoint(x: 0, y: h))
                p.addLine(to: CGPoint(x: length, y: h))
                // Bottom-right
                p.move(to: CGPoint(x: w - length, y: h))
                p.addLine(to: CGPoint(x: w - 12, y: h))
                p.addQuadCurve(to: CGPoint(x: w, y: h - 12), control: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: w, y: h - length))
            }
            .stroke(color, style: StrokeStyle(lineWidth: thickness, lineCap: .round, lineJoin: .round))
            .shadow(color: color.opacity(0.65), radius: 10)
        }
    }
}

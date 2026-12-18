import AVFoundation
import PhotosUI
import SwiftUI
import UIKit

/// Live Shelf & Barcode Scanner in serene Lovi-caliber styling.
/// Preserves live AVFoundation camera, VNDetectBarcodesRequest, PhotosPicker, and FoundationModelAnalyzer.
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
        case singleOCR = "Ingredient Label"
        case barcode = "Barcode"
        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            if isLiveCameraActive && CameraController.isCameraAvailable && cameraAuthStatus == .authorized {
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()
            } else {
                sereneStudioCounter
                    .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                // Top HUD
                HStack {
                    Tactile3DCircleButton(systemImage: "xmark", size: 42) {
                        camera.stop()
                        dismiss()
                    }
                    .accessibilityLabel("Close scanner")

                    Spacer()

                    HStack(spacing: 7) {
                        Circle().fill(MirrieTheme.sageFit).frame(width: 8, height: 8)
                        Text("Mirrie Lens")
                            .font(.system(size: 14, weight: .semibold, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color.white.opacity(0.94), in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.black.opacity(0.05), lineWidth: 0.75))
                    .shadow(color: MirrieTheme.cardShadow, radius: 10, y: 3)

                    Spacer()

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(MirrieTheme.ink)
                            .frame(width: 42, height: 42)
                            .background(Color.white.opacity(0.94), in: Circle())
                            .overlay(Circle().strokeBorder(Color.black.opacity(0.05), lineWidth: 0.75))
                            .shadow(color: MirrieTheme.cardShadow, radius: 10, y: 3)
                    }
                    .accessibilityLabel("Pick photo from library")
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 12)

                // Numbered soft-pink guidance cue
                HStack(spacing: 14) {
                    stepCue(number: "1", text: "Frame bottles or barcode")
                    stepCue(number: "2", text: "Tap scan to check clashes")
                }
                .padding(.top, 14)

                if cameraAuthStatus == .denied || cameraAuthStatus == .restricted {
                    HStack(spacing: 10) {
                        Text("Camera access is off.")
                            .font(.system(size: 13.5, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                        Spacer()
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.system(size: 13.5, weight: .semibold, design: .default))
                        .foregroundStyle(MirrieTheme.iris)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.top, 10)
                }

                Spacer()

                // Center Viewfinder with soft iris brackets & crisp white clash pills
                ZStack {
                    ViewfinderBrackets(color: MirrieTheme.iris)
                        .frame(width: 292, height: 292)
                        .scaleEffect(breathing ? 1.018 : 0.985)

                    VStack(spacing: 16) {
                        HStack {
                            scanPill(text: "CeraVe Hydrating Cleanser", badge: "Safe", badgeColor: MirrieTheme.sageFit, badgeBg: MirrieTheme.sageTint)
                            Spacer()
                        }
                        .padding(.horizontal, 8)

                        ZStack {
                            Path { path in
                                path.move(to: CGPoint(x: 78, y: 24))
                                path.addQuadCurve(to: CGPoint(x: 214, y: 24), control: CGPoint(x: 146, y: -18))
                            }
                            .stroke(MirrieTheme.coralCaution, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 5]))
                            .frame(width: 292, height: 44)

                            HStack(spacing: 8) {
                                scanPill(text: "Glycolic 7%", badge: "AHA", badgeColor: MirrieTheme.coralCaution, badgeBg: MirrieTheme.coralTint)
                                Spacer()
                                scanPill(text: "Retinol 0.5%", badge: "Clash", badgeColor: MirrieTheme.coralCaution, badgeBg: MirrieTheme.coralTint)
                            }
                        }

                        Text("1 active clash spotted · Tap scan to separate nights")
                            .font(.system(size: 13, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.coralCaution)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.96), in: Capsule())
                            .overlay(Capsule().strokeBorder(MirrieTheme.coralCaution.opacity(0.35), lineWidth: 1))
                            .shadow(color: MirrieTheme.cardShadow, radius: 10, y: 3)
                    }
                    .frame(width: 316)
                }

                Spacer()

                // Bottom white sheet with mode pills + soft-halo shutter CTA
                VStack(spacing: 16) {
                    HStack(spacing: 8) {
                        ForEach(ScanMode.allCases) { item in
                            let selected = mode == item
                            Button {
                                SoundAndHapticsEngine.shared.tap(.tick)
                                withAnimation(MirrieTheme.Motion.snappy) { mode = item }
                            } label: {
                                Text(item.rawValue)
                                    .font(.system(size: 13, weight: selected ? .semibold : .medium, design: .default))
                                    .foregroundStyle(selected ? MirrieTheme.iris : MirrieTheme.inkSecondary)
                                    .padding(.horizontal, 13)
                                    .padding(.vertical, 8)
                                    .background(selected ? MirrieTheme.irisTint : MirrieTheme.mistInset, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button {
                        SoundAndHapticsEngine.shared.lockOn()
                        triggerScan()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "viewfinder")
                                .font(.system(size: 18, weight: .semibold))
                            Text("Scan & Check Clashes")
                        }
                    }
                    .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                    .accessibilityLabel("Scan Shelf & Fix Clashes")
                    .accessibilityIdentifier("scanner.shutter")
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 18)
                .padding(.bottom, 26)
                .background {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.06), radius: 20, y: -4)
                        .ignoresSafeArea(edges: .bottom)
                }
            }
        }
        .preferredColorScheme(.light)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.scanner")
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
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

    private var sereneStudioCounter: some View {
        ZStack {
            LinearGradient(
                colors: [MirrieTheme.cloudCanvas, MirrieTheme.mistLavender.opacity(0.60), MirrieTheme.sunriseCream.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack {
                Spacer()
                HStack(spacing: 24) {
                    GlossyBeautyTokenView(token: .cleanser, size: 70).opacity(0.92)
                    GlossyBeautyTokenView(token: .dropper, size: 68).opacity(0.94)
                    GlossyBeautyTokenView(token: .retinol, size: 72).opacity(0.94)
                    GlossyBeautyTokenView(token: .creamJar, size: 64).opacity(0.90)
                }
                .padding(.bottom, 180)
            }
        }
    }

    private func stepCue(number: String, text: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(MirrieTheme.roseBlushTint)
                .frame(width: 22, height: 22)
                .overlay {
                    Text(number)
                        .font(.system(size: 12, weight: .semibold, design: .default))
                        .foregroundStyle(MirrieTheme.roseBlush)
                }
            Text(text)
                .font(.system(size: 12.5, weight: .medium, design: .default))
                .foregroundStyle(MirrieTheme.ink)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.90), in: Capsule())
    }

    private func scanPill(text: String, badge: String, badgeColor: Color, badgeBg: Color) -> some View {
        HStack(spacing: 6) {
            Text(text)
                .font(.system(size: 12.5, weight: .medium, design: .default))
                .foregroundStyle(MirrieTheme.ink)
                .lineLimit(1)
            Text(badge)
                .font(.system(size: 11, weight: .semibold, design: .default))
                .foregroundStyle(badgeColor)
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(badgeBg, in: Capsule())
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(Color.white.opacity(0.96), in: Capsule())
        .overlay(Capsule().strokeBorder(badgeColor.opacity(0.28), lineWidth: 1))
        .shadow(color: MirrieTheme.cardShadow, radius: 8, y: 3)
    }
}

private struct ViewfinderBrackets: View {
    let color: Color
    var length: CGFloat = 34
    var thickness: CGFloat = 3.5

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Path { p in
                p.move(to: CGPoint(x: 0, y: length))
                p.addLine(to: CGPoint(x: 0, y: 14))
                p.addQuadCurve(to: CGPoint(x: 14, y: 0), control: .zero)
                p.addLine(to: CGPoint(x: length, y: 0))

                p.move(to: CGPoint(x: w - length, y: 0))
                p.addLine(to: CGPoint(x: w - 14, y: 0))
                p.addQuadCurve(to: CGPoint(x: w, y: 14), control: CGPoint(x: w, y: 0))
                p.addLine(to: CGPoint(x: w, y: length))

                p.move(to: CGPoint(x: 0, y: h - length))
                p.addLine(to: CGPoint(x: 0, y: h - 14))
                p.addQuadCurve(to: CGPoint(x: 14, y: h), control: CGPoint(x: 0, y: h))
                p.addLine(to: CGPoint(x: length, y: h))

                p.move(to: CGPoint(x: w - length, y: h))
                p.addLine(to: CGPoint(x: w - 14, y: h))
                p.addQuadCurve(to: CGPoint(x: w, y: h - 14), control: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: w, y: h - length))
            }
            .stroke(color.opacity(0.85), style: StrokeStyle(lineWidth: thickness, lineCap: .round, lineJoin: .round))
        }
    }
}

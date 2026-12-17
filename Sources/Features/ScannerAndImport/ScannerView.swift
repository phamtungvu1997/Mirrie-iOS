import PhotosUI
import SwiftData
import SwiftUI

/// Cal AI-style scanner: dark viewfinder with animated corner-lock brackets, laser sweep and
/// haptic lock-on. Uses AVCaptureSession on device and an illustrated product shelf on Simulator.
struct ScannerView: View {
    let onSaved: (RoutineRecord?, Bool) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var camera = CameraController()
    @State private var useLiveCamera = false
    @State private var mode: ScanMode = .shelf
    @State private var phase: Phase = .aiming
    @State private var locked = false
    @State private var laser = false
    @State private var analysis: RoutineAnalysis?
    @State private var photoItem: PhotosPickerItem?
    @State private var message: String?

    enum ScanMode: String, CaseIterable, Identifiable {
        case shelf = "Shelf"
        case label = "Label"
        var id: String { rawValue }
    }

    enum Phase { case aiming, scanning }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 18) {
                    topBar
                    viewfinder
                    Text(message ?? (phase == .scanning ? "Reading labels & checking clashes…" : "Fit your products inside the frame"))
                        .font(.mirrie(15, weight: .bold))
                        .foregroundStyle(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Picker("Mode", selection: $mode) {
                        ForEach(ScanMode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 220)
                    .colorScheme(.dark)
                    controls
                }
                .padding(.bottom, 20)
            }
            .navigationDestination(item: $analysis) { result in
                AnalysisResultView(analysis: result, isDemo: false, onSaved: onSaved)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            if CameraController.isCameraAvailable, await CameraController.requestAccess() {
                useLiveCamera = true
                camera.start()
            }
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { laser = true }
        }
        .onDisappear { camera.stop() }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task { @MainActor in
                if let data = try? await item.loadTransferable(type: Data.self) {
                    await analyze(imageData: data)
                }
                photoItem = nil
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(.white.opacity(0.15)))
            }
            Spacer()
            Text("Scan your shelf")
                .font(.mirrie(18, weight: .heavy))
                .foregroundStyle(.white)
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var viewfinder: some View {
        GeometryReader { geo in
            ZStack {
                Group {
                    if useLiveCamera {
                        CameraPreview(session: camera.session)
                    } else {
                        SimulatedShelfView()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

                if phase == .scanning {
                    LinearGradient(colors: [MirrieTheme.terracotta.opacity(0), MirrieTheme.terracotta.opacity(0.4)], startPoint: .top, endPoint: .bottom)
                        .frame(height: 90)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(MirrieTheme.terracotta).frame(height: 3).shadow(color: MirrieTheme.terracotta, radius: 10)
                        }
                        .frame(maxHeight: .infinity, alignment: .top)
                        .offset(y: laser ? geo.size.height - 90 : 0)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                }

                ViewfinderBrackets(locked: locked)
                    .padding(locked ? 18 : 6)
                    .animation(.spring(response: 0.35, dampingFraction: 0.6), value: locked)

                if phase == .scanning {
                    MirrieMascotView(mood: .scanningLaser, size: 60)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(16)
                }
            }
        }
        .aspectRatio(3 / 4, contentMode: .fit)
        .padding(.horizontal, 24)
    }

    private var controls: some View {
        HStack(alignment: .center) {
            PhotosPicker(selection: $photoItem, matching: .images) {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(Circle().fill(.white.opacity(0.15)))
            }
            Spacer()
            Button {
                Task { await shutter() }
            } label: {
                ZStack {
                    Circle().strokeBorder(.white, lineWidth: 5).frame(width: 82, height: 82)
                    Circle().fill(locked ? MirrieTheme.actives : .white).frame(width: 66, height: 66)
                }
            }
            .disabled(phase == .scanning)
            .accessibilityLabel("Scan")
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "link")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(Circle().fill(.white.opacity(0.15)))
            }
            .accessibilityLabel("Paste a link instead")
        }
        .padding(.horizontal, 36)
    }

    private func shutter() async {
        withAnimation { locked = true }
        SoundAndHapticsEngine.shared.lockOn()
        withAnimation(.easeInOut(duration: 0.2)) { phase = .scanning }
        if useLiveCamera, let data = await camera.capturePhoto() {
            await analyze(imageData: data)
        } else {
            try? await Task.sleep(for: .seconds(2))
            finish(SmartRoutineAnalyzer().analyzeShelf(productNames: DemoRoutines.sampleShelfProducts, preferredCategory: mode == .label ? .pm : .am))
        }
    }

    private func analyze(imageData: Data) async {
        withAnimation { phase = .scanning; locked = true }
        let lines = await SmartRoutineAnalyzer.recognizeText(in: imageData)
        let analyzer = SmartRoutineAnalyzer()
        let products = analyzer.productNames(fromOCR: lines)
        if products.isEmpty {
            message = "Couldn't read any labels — showing a sample shelf instead."
            finish(analyzer.analyzeShelf(productNames: DemoRoutines.sampleShelfProducts))
        } else {
            finish(analyzer.analyzeShelf(productNames: products))
        }
    }

    private func finish(_ result: RoutineAnalysis) {
        SoundAndHapticsEngine.shared.notify(result.conflicts.isEmpty ? .success : .warning)
        phase = .aiming
        locked = false
        analysis = result
    }
}

/// Four animated corner brackets that contract and turn green on lock-on.
struct ViewfinderBrackets: View {
    var locked: Bool
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let len = min(w, h) * 0.16
            Path { p in
                p.move(to: CGPoint(x: 0, y: len)); p.addLine(to: .zero); p.addLine(to: CGPoint(x: len, y: 0))
                p.move(to: CGPoint(x: w - len, y: 0)); p.addLine(to: CGPoint(x: w, y: 0)); p.addLine(to: CGPoint(x: w, y: len))
                p.move(to: CGPoint(x: w, y: h - len)); p.addLine(to: CGPoint(x: w, y: h)); p.addLine(to: CGPoint(x: w - len, y: h))
                p.move(to: CGPoint(x: len, y: h)); p.addLine(to: CGPoint(x: 0, y: h)); p.addLine(to: CGPoint(x: 0, y: h - len))
            }
            .stroke(locked ? MirrieTheme.actives : .white, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            .shadow(color: (locked ? MirrieTheme.actives : .white).opacity(0.6), radius: 6)
        }
    }
}

/// Illustrated bathroom shelf for the Simulator (no camera there).
struct SimulatedShelfView: View {
    private let bottles: [(String, Color, CGFloat, CGFloat)] = [
        ("Cleanser", Color(hex: 0xBDE8FF), 0.62, 0.17),
        ("Glycolic 7%", Color(hex: 0xFFD3A8), 0.78, 0.15),
        ("Retinol", Color(hex: 0xD9C2FF), 0.56, 0.13),
        ("Ceramide", Color(hex: 0xFFFFFF), 0.48, 0.2),
        ("SPF 50", Color(hex: 0xFFE680), 0.7, 0.15)
    ]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack(alignment: .bottom) {
                LinearGradient(colors: [Color(hex: 0x3A4250), Color(hex: 0x1E232B)], startPoint: .top, endPoint: .bottom)
                Rectangle().fill(Color(hex: 0x8C6A4F)).frame(height: h * 0.06).offset(y: -h * 0.18)
                HStack(alignment: .bottom, spacing: w * 0.025) {
                    ForEach(Array(bottles.enumerated()), id: \.offset) { _, bottle in
                        VStack(spacing: 0) {
                            RoundedRectangle(cornerRadius: 4).fill(Color(hex: 0x2A2A2E)).frame(width: w * bottle.3 * 0.45, height: h * 0.05)
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(bottle.1)
                                .frame(width: w * bottle.3, height: h * bottle.2 * 0.6)
                                .overlay(
                                    Text(bottle.0)
                                        .font(.mirrie(10, weight: .heavy))
                                        .foregroundStyle(Color(hex: 0x14151A))
                                        .rotationEffect(.degrees(-90))
                                        .fixedSize()
                                )
                        }
                    }
                }
                .offset(y: -h * 0.24)
            }
            .frame(width: w, height: h)
        }
    }
}

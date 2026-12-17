import SwiftData
import SwiftUI

/// ReciMe-style importer: paste a TikTok / Instagram Reel / YouTube Short link or caption and watch
/// Mirrie parse it into ordered, clash-checked steps.
struct ImportLinkView: View {
    let prefill: String?
    let onSaved: (RoutineRecord?, Bool) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var parsing = false
    @State private var stage = 0
    @State private var analysis: RoutineAnalysis?
    @FocusState private var focused: Bool

    private let stages = ["Opening link", "Reading caption", "Extracting steps & timers", "Checking 22 clash rules"]

    private var detectedURL: URL? { LinkDetector.firstURL(in: text) }
    private var platform: SocialPlatform? { detectedURL.map(SocialPlatform.detect) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Paste a TikTok, Reel or Short link — or the caption itself.")
                        .font(.mirrie(15, weight: .medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)

                    ZStack(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("https://www.tiktok.com/@creator/video/…\nor “AM routine: 1. cleanser 2. vitamin C…”")
                                .font(.mirrie(15, weight: .medium))
                                .foregroundStyle(MirrieTheme.inkSecondary.opacity(0.7))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                        }
                        TextEditor(text: $text)
                            .font(.mirrie(15, weight: .medium))
                            .scrollContentBackground(.hidden)
                            .focused($focused)
                            .frame(minHeight: 140)
                    }
                    .mirrieCard(padding: 12, lip: false)

                    HStack(spacing: 10) {
                        PasteButton(payloadType: String.self) { strings in
                            let pasted = strings.first ?? ""
                            Task { @MainActor in text = pasted }
                        }
                        .buttonBorderShape(.capsule)
                        .tint(MirrieTheme.hydration)
                        if let platform {
                            MirriePill(systemImage: platform.symbol, text: platform.displayName, tint: MirrieTheme.barrier)
                                .transition(.scale.combined(with: .opacity))
                        }
                        Spacer()
                    }

                    if parsing {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(stages.enumerated()), id: \.offset) { index, label in
                                HStack(spacing: 10) {
                                    if index < stage {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(MirrieTheme.actives)
                                    } else if index == stage {
                                        ProgressView().controlSize(.small)
                                    } else {
                                        Image(systemName: "circle").foregroundStyle(MirrieTheme.border)
                                    }
                                    Text(label)
                                        .font(.mirrie(15, weight: .semibold))
                                        .foregroundStyle(index <= stage ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                                }
                            }
                        }
                        .mirrieCard()
                        .transition(.opacity)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Pro tip").font(.mirrie(14, weight: .heavy)).foregroundStyle(MirrieTheme.ink)
                        Text("In TikTok or Instagram tap Share → Mirrie and the routine lands here automatically.")
                            .font(.mirrie(13, weight: .medium))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    .mirrieCard(padding: 12, lip: false)
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    Task { await importRoutine() }
                } label: {
                    Label(parsing ? "Building…" : "Build My Routine", systemImage: "wand.and.stars")
                }
                .buttonStyle(.tactile(MirrieTheme.hydration, sound: .lockOn))
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || parsing)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
                .background(MirrieTheme.background)
            }
            .background(MirrieTheme.background.ignoresSafeArea())
            .navigationTitle("Import Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .navigationDestination(item: $analysis) { result in
                AnalysisResultView(analysis: result, isDemo: false, onSaved: onSaved)
            }
        }
        .onAppear {
            if let prefill, text.isEmpty { text = prefill }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: parsing)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: platform)
    }

    private func importRoutine() async {
        focused = false
        parsing = true
        stage = 0
        let input = text
        let url = LinkDetector.firstURL(in: input)
        var caption = input
        if let url {
            caption = input.replacingOccurrences(of: url.absoluteString, with: " ")
        }
        try? await Task.sleep(for: .milliseconds(350))
        stage = 1
        if let url, caption.trimmingCharacters(in: .whitespacesAndNewlines).count < 20 {
            caption = await Self.fetchCaption(for: url) ?? SmartRoutineAnalyzer.fallbackCaption(for: url)
        }
        try? await Task.sleep(for: .milliseconds(350))
        stage = 2
        let analyzer = SmartRoutineAnalyzer()
        var result = analyzer.analyze(text: caption, sourceURL: url)
        if result.steps.count < 2, let url {
            result = analyzer.analyze(text: SmartRoutineAnalyzer.fallbackCaption(for: url), sourceURL: url)
        }
        try? await Task.sleep(for: .milliseconds(350))
        stage = 3
        try? await Task.sleep(for: .milliseconds(350))
        stage = 4
        SoundAndHapticsEngine.shared.notify(result.conflicts.isEmpty ? .success : .warning)
        parsing = false
        analysis = result
    }

    /// Best-effort Open Graph caption fetch (TikTok / Instagram / YouTube expose og:description).
    static func fetchCaption(for url: URL) async -> String? {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 5)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        guard let response = try? await URLSession.shared.data(for: request),
              let html = String(data: response.0, encoding: .utf8) else { return nil }
        return SmartRoutineAnalyzer.parseOpenGraphDescription(html: html)
    }
}

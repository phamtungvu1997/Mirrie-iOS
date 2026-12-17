import SwiftUI

struct ImportLinkView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var inputText: String
    @State private var analysis: RoutineAnalysis?

    init(initialText: String? = nil) {
        _inputText = State(initialValue: initialText ?? "")
        if let initialText, !initialText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            _analysis = State(initialValue: SmartRoutineAnalyzer().analyze(text: initialText))
        }
    }

    var body: some View {
        NavigationStack {
            if let analysis {
                AnalysisResultView(analysis: analysis) {
                    dismiss()
                }
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: MirrieTheme.verticalRhythm) {
                        HStack {
                            Text("Import Social Video")
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundStyle(MirrieTheme.ink)
                            Spacer()
                            Tactile3DCircleButton(systemImage: "xmark", size: 38) { dismiss() }
                        }

                        // Paste box with zero-banner SwiftUI PasteButton
                        Tactile3DCard(cornerRadius: 24, padding: 16) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("TikTok, IG Reel, YouTube Short or Caption")
                                        .font(.system(.caption, design: .rounded).weight(.heavy))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                    Spacer()
                                    PasteButton(payloadType: String.self) { strings in
                                        if let first = strings.first {
                                            inputText = first
                                        }
                                    }
                                    .buttonBorderShape(.capsule)
                                }

                                TextEditor(text: $inputText)
                                    .frame(minHeight: 110)
                                    .font(.system(.subheadline, design: .default))
                                    .scrollContentBackground(.hidden)
                                    .padding(10)
                                    .background(MirrieTheme.surfaceRaised, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                                Button("✨ PARSE & CHECK CLASHES") {
                                    let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? DemoRoutines.ahaDemoCaption
                                        : inputText
                                    analysis = SmartRoutineAnalyzer().analyze(text: text)
                                }
                                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 54))
                            }
                        }

                        // 6 Built-in 1-Tap Viral Templates
                        Text("1-Tap Viral Templates")
                            .font(.system(.headline, design: .rounded).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                            ForEach(DemoRoutines.all) { template in
                                Button {
                                    analysis = DemoRoutines.analysis(for: template)
                                } label: {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            GlossyBeautyTokenView(
                                                token: template.category == .nailPrep ? .nailBrush : (template.category == .washDay ? .hairComb : .dropper),
                                                size: 36
                                            )
                                            Spacer()
                                            Text(template.viralStat)
                                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                                .foregroundStyle(MirrieTheme.sorbetRose)
                                        }
                                        Text(template.title)
                                            .font(.system(.caption, design: .rounded).weight(.heavy))
                                            .foregroundStyle(MirrieTheme.ink)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.leading)
                                        Text(template.creator)
                                            .font(.system(.caption2, design: .default).weight(.medium))
                                            .foregroundStyle(MirrieTheme.inkSecondary)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
                                    .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: 2))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(MirrieTheme.outerPadding)
                }
                .background(MirrieTheme.background.ignoresSafeArea())
            }
        }
    }
}

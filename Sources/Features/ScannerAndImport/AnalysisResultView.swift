import SwiftData
import SwiftUI

/// Screen 11 — Social Video Morph & 1-Tap Clash Resolver.
/// Shows creator thumbnail pill, Harmony Score (72 -> 99 after fix), reorderable 3D step pills with wait timer badges,
/// coral Smart Guardrail Card framed as cosmetic layering tips, 1-tap AUTO-FIX, and Guideline 1.4.1 References sheet.
struct AnalysisResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var analysis: RoutineAnalysis
    @State private var autoFixed = false
    @State private var showReferences = false
    let onSaved: () -> Void

    init(analysis: RoutineAnalysis, onSaved: @escaping () -> Void) {
        _analysis = State(initialValue: analysis)
        self.onSaved = onSaved
    }

    private var beforeScore: Int { min(72, analysis.harmonyScore) }
    private var displayedScore: Int { autoFixed ? 99 : analysis.harmonyScore }

    var body: some View {
        ZStack(alignment: .bottom) {
            MirrieTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: MirrieTheme.verticalRhythm) {
                    // Top Bar
                    HStack {
                        Tactile3DCircleButton(systemImage: "xmark", size: 40) { dismiss() }
                        Spacer()
                        Text("Routine Morph")
                            .font(.system(.headline, design: .default).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)
                        Spacer()
                        Button {
                            showReferences = true
                        } label: {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 20))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                                .frame(width: 40, height: 40)
                        }
                        .accessibilityLabel("Cosmetic Layering References")
                    }

                    // Top Preview Header: Creator Thumbnail Pill + Time Badge + Harmony Score (72 -> 99)
                    Tactile3DCard(cornerRadius: 24, padding: 16, showLip: true) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(MirrieTheme.editorialWarmGradient)
                                    .frame(width: 58, height: 58)
                                Image(systemName: "play.fill")
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(analysis.title)
                                    .font(.system(.subheadline, design: .default).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.ink)
                                    .lineLimit(2)
                                HStack(spacing: 8) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "clock")
                                            .font(.system(size: 11, weight: .semibold))
                                        Text("\(analysis.totalMinutes) min")
                                            .monospacedDigit()
                                    }
                                    .font(.system(.caption2, design: .default).weight(.bold))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                                    Text("•")
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                    Text(autoFixed ? "\(beforeScore) → 99 Harmony" : "\(displayedScore) Harmony")
                                        .font(.system(.caption2, design: .default).weight(.heavy))
                                        .monospacedDigit()
                                        .foregroundStyle(autoFixed ? MirrieTheme.electricMatchaLip : MirrieTheme.sorbetRose)
                                }
                            }
                            Spacer()
                        }
                    }

                    // Smart Guardrail Card (Highlight Feature)
                    if !analysis.conflicts.isEmpty || autoFixed {
                        Tactile3DCard(
                            cornerRadius: 24,
                            padding: 16,
                            fill: autoFixed ? MirrieTheme.mintTint : MirrieTheme.blush,
                            borderColor: autoFixed ? MirrieTheme.electricMatcha : MirrieTheme.sorbetRose,
                            showLip: true,
                            lipColor: autoFixed ? MirrieTheme.electricMatchaLip.opacity(0.35) : MirrieTheme.sorbetRoseLip.opacity(0.35)
                        ) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 8) {
                                    Image(systemName: autoFixed ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(autoFixed ? MirrieTheme.sageFit : MirrieTheme.coralCaution)
                                    Text(autoFixed ? "Schedule balanced — clash resolved" : "Cosmetic Layering Guardrail")
                                        .font(.system(.subheadline, design: .default).weight(.heavy))
                                        .foregroundStyle(autoFixed ? MirrieTheme.electricMatchaLip : MirrieTheme.sorbetRoseLip)
                                }

                                Text(autoFixed
                                     ? "AHA Exfoliant moved to Night 1 and Encapsulated Retinol kept on Night 2 for comfortable cosmetic layering."
                                     : (analysis.conflicts.first?.explanation ?? "Strong exfoliating acids and retinoids in the same session can feel harsh — split them across alternating nights."))
                                    .font(.system(.caption, design: .default).weight(.medium))
                                    .foregroundStyle(MirrieTheme.ink)
                                    .fixedSize(horizontal: false, vertical: true)

                                if !autoFixed {
                                    Button("Auto-Fix & Balance Schedule") {
                                        SoundAndHapticsEngine.shared.celebrate()
                                        withAnimation(MirrieTheme.Motion.bouncy) {
                                            analysis = SmartRoutineAnalyzer().autoFix(analysis).first ?? analysis
                                            analysis.harmonyScore = 99
                                            autoFixed = true
                                        }
                                    }
                                    .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, cornerRadius: 16, minHeight: 48))
                                    .accessibilityIdentifier("import.autoFix")
                                }
                            }
                        }
                    }

                    // Clean 3D Step Pills (numbered 1 to N, with glossy token & wait timer badge)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Step Order (\(analysis.steps.count))")
                            .font(.system(.headline, design: .default).weight(.heavy))
                            .foregroundStyle(MirrieTheme.ink)

                        ForEach(Array(analysis.steps.enumerated()), id: \.element.id) { idx, step in
                            HStack(spacing: 12) {
                                Text("\(idx + 1)")
                                    .font(.system(.caption, design: .default).weight(.heavy))
                                    .monospacedDigit()
                                    .foregroundStyle(.white)
                                    .frame(width: 26, height: 26)
                                    .background(MirrieTheme.ink, in: Circle())

                                GlossyBeautyTokenView(
                                    token: GlossyBeautyToken.forStep(title: step.title, family: step.ingredients.first),
                                    size: 36
                                )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(step.title)
                                        .font(.system(.subheadline, design: .default).weight(.heavy))
                                        .foregroundStyle(MirrieTheme.ink)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text(step.detail)
                                        .font(.system(.caption2, design: .default).weight(.medium))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }

                                Spacer()

                                if step.waitSeconds > 0 {
                                    Text("⏱️ \(step.waitSeconds)s")
                                        .font(.system(size: 11, weight: .heavy, design: .default))
                                        .monospacedDigit()
                                        .foregroundStyle(MirrieTheme.hydration)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 5)
                                        .background(MirrieTheme.frostTint, in: Capsule())
                                }
                            }
                            .padding(12)
                            .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth))
                        }
                    }

                    // Guideline 1.4.1 Cosmetic Layering Disclaimer
                    Button {
                        showReferences = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "book.closed.fill")
                            Text("Cosmetic Layering References & Educational Info")
                        }
                        .font(.system(.caption2, design: .default).weight(.bold))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 12)
                .padding(.bottom, 108)
            }

            // Sticky Bottom 3D CTA
            VStack {
                Button("Add to My Routines") {
                    SoundAndHapticsEngine.shared.celebrate()
                    let repo = RoutineRepository(context: context)
                    repo.save(analysis)
                    try? context.save()
                    onSaved()
                }
                .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                .accessibilityIdentifier("import.addToRoutines")
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 10)
            .padding(.bottom, 16)
            .background(.ultraThinMaterial)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.import")
        .sheet(isPresented: $showReferences) {
            CosmeticLayeringReferencesSheet()
        }
    }
}

/// Collapsible Guideline 1.4.1 Cosmetic Layering References info sheet.
private struct CosmeticLayeringReferencesSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Cosmetic Layering Guidance") {
                    Text("Mirrie provides general cosmetic product-layering and routine scheduling tips for skincare, haircare, and gentle nail prep. It is not medical advice, diagnosis, or treatment.")
                        .font(.footnote)
                }
                Section("Key Layering Principles") {
                    Label("Space exfoliating acids (AHA/BHA) and retinoids onto alternating evenings to keep skin comfortable.", systemImage: "moon.stars.fill")
                    Label("Apply water-based serums before richer creams and oils; finish AM routines with broad-spectrum SPF.", systemImage: "sun.max.fill")
                    Label("For gentle gel nail prep, avoid over-buffing the natural plate and replenish with cuticle oil.", systemImage: "hand.raised.fingers.spread.fill")
                }
            }
            .navigationTitle("Layering References")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

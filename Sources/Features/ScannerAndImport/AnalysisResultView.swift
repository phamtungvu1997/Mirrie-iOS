import SwiftData
import SwiftUI

/// The Cal AI "reveal": Harmony Score + 3 Beauty Rings, clash cards with fixes, ordered steps with
/// timers and a ReciMe-style checkable Vanity & Restock list.
struct AnalysisResultView: View {
    let analysis: RoutineAnalysis
    var isDemo: Bool = false
    let onSaved: (RoutineRecord?, Bool) -> Void

    @Environment(\.modelContext) private var context
    @State private var checked: Set<String> = []
    @State private var revealed = false
    @State private var saving = false

    private var fixable: Bool {
        analysis.conflicts.contains { [FixKind.skinCycling, .splitAMPM, .alternateNights].contains($0.fixKind) } || analysis.hasConflict("missing_am_spf")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                BeautyRingsCard(
                    score: analysis.harmonyScore,
                    rings: analysis.rings,
                    subtitle: analysis.conflicts.isEmpty ? "No clashes found — this routine is skin-safe." : "\(analysis.conflicts.count) issue\(analysis.conflicts.count == 1 ? "" : "s") caught before they hit your skin."
                )
                .opacity(revealed ? 1 : 0)
                .scaleEffect(revealed ? 1 : 0.94)

                if !analysis.conflicts.isEmpty {
                    sectionTitle("Clash check")
                    ForEach(analysis.conflicts) { conflict in
                        ConflictCard(conflict: conflict)
                    }
                }

                sectionTitle("Steps")
                VStack(spacing: 10) {
                    ForEach(analysis.steps) { step in
                        StepRow(step: step, flagged: analysis.conflicts.contains { !Set($0.involved).isDisjoint(with: Set(step.ingredients)) && $0.severity == .high })
                    }
                }

                if !analysis.shoppingList.isEmpty {
                    sectionTitle("Vanity & Restock list")
                    VStack(spacing: 0) {
                        ForEach(analysis.shoppingList, id: \.self) { item in
                            Button {
                                SoundAndHapticsEngine.shared.tap(.select)
                                if checked.contains(item) { checked.remove(item) } else { checked.insert(item) }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: checked.contains(item) ? "checkmark.square.fill" : "square")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundStyle(checked.contains(item) ? MirrieTheme.actives : MirrieTheme.borderStrong)
                                    Text(item)
                                        .font(.mirrie(15, weight: .semibold))
                                        .strikethrough(checked.contains(item))
                                        .foregroundStyle(checked.contains(item) ? MirrieTheme.inkSecondary : MirrieTheme.ink)
                                    Spacer()
                                    Text(checked.contains(item) ? "Own it" : "To buy")
                                        .font(.mirrie(12, weight: .bold))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }
                                .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .mirrieCard(padding: 12)
                }
            }
            .padding(20)
            .padding(.bottom, 150)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if fixable {
                    Button {
                        save(fixed: true)
                    } label: {
                        Label("Auto-Fix & Save", systemImage: "wand.and.stars")
                    }
                    .buttonStyle(.tactile(MirrieTheme.actives, sound: .complete))
                }
                Button {
                    save(fixed: false)
                } label: {
                    Label(fixable ? "Save as-is & Start" : "Save & Start Routine", systemImage: "play.fill")
                }
                .buttonStyle(fixable ? Tactile3DButtonStyle.tactileSecondary : Tactile3DButtonStyle.tactile(MirrieTheme.hydration, sound: .complete))
            }
            .disabled(saving)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)
            .background(MirrieTheme.background)
        }
        .background(MirrieTheme.background.ignoresSafeArea())
        .navigationTitle(analysis.platform.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            checked = []
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.1)) { revealed = true }
            SoundAndHapticsEngine.shared.impact(.medium)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: analysis.category.symbol)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(analysis.category.tint)
                .frame(width: 50, height: 50)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(analysis.category.tint.opacity(0.15)))
            VStack(alignment: .leading, spacing: 3) {
                Text(analysis.title)
                    .font(.mirrie(22, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)
                    .lineLimit(2)
                Text("\(analysis.category.title) · \(analysis.steps.count) steps · ~\(analysis.totalMinutes) min")
                    .font(.mirrie(13, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            Spacer()
            MirriePill(systemImage: "bolt.fill", text: "+\(analysis.glowXP) XP", tint: MirrieTheme.gold)
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.mirrie(19, weight: .heavy))
            .foregroundStyle(MirrieTheme.ink)
            .padding(.top, 4)
    }

    private func save(fixed: Bool) {
        saving = true
        let repository = RoutineRepository(context: context)
        let toSave = fixed ? SmartRoutineAnalyzer().autoFix(analysis) : [analysis]
        var first: RoutineRecord?
        for item in toSave {
            let record = repository.save(item, isDemo: isDemo)
            if first == nil { first = record }
        }
        let profile = repository.profile()
        profile.totalXP += analysis.glowXP
        try? context.save()
        repository.publishWidgetSnapshot()
        SoundAndHapticsEngine.shared.celebrate()
        onSaved(first, true)
    }
}

struct StepRow: View {
    let step: ParsedStep
    var flagged: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(step.order)")
                .tabularRounded(15)
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Circle().fill(flagged ? MirrieTheme.danger : MirrieTheme.hydration))
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: step.kind.symbol).foregroundStyle(MirrieTheme.inkSecondary)
                    Text(step.kind.title.uppercased())
                        .font(.mirrie(11, weight: .black))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
                Text(step.title)
                    .font(.mirrie(16, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)
                if !step.detail.isEmpty {
                    Text(step.detail)
                        .font(.mirrie(13, weight: .medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
                if !step.ingredients.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(step.ingredients.prefix(3), id: \.self) { family in
                            Text(family.displayName)
                                .font(.mirrie(11, weight: .bold))
                                .foregroundStyle(MirrieTheme.ink)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Capsule().fill(MirrieTheme.surfaceRaised))
                        }
                    }
                }
            }
            Spacer()
            if step.waitSeconds > 0 {
                Label(Self.format(step.waitSeconds), systemImage: "timer")
                    .font(.mirrie(13, weight: .heavy))
                    .foregroundStyle(MirrieTheme.hydration)
            }
        }
        .mirrieCard(padding: 12, corner: 18)
    }

    static func format(_ seconds: Int) -> String {
        seconds >= 60 ? "\(seconds / 60)m\(seconds % 60 == 0 ? "" : " \(seconds % 60)s")" : "\(seconds)s"
    }
}

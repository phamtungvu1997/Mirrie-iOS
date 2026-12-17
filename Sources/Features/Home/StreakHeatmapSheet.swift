import SwiftData
import SwiftUI

/// Duolingo-style streak calendar heatmap + Rest-Day Freeze Shield modal.
struct StreakHeatmapSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfileRecord]
    @Query(sort: \StreakLogRecord.day) private var logs: [StreakLogRecord]
    @State private var boughtShield = false

    private var profile: UserProfileRecord? { profiles.first }

    private var weeks: [[Date]] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let offsetToWeekStart = (weekday - calendar.firstWeekday + 7) % 7
        guard let thisWeekStart = calendar.date(byAdding: .day, value: -offsetToWeekStart, to: today),
              let start = calendar.date(byAdding: .day, value: -28, to: thisWeekStart) else { return [] }
        return (0..<5).map { week in
            (0..<7).compactMap { day in calendar.date(byAdding: .day, value: week * 7 + day, to: start) }
        }
    }

    private func state(for day: Date) -> StreakLogRecord.Kind? {
        let calendar = Calendar.current
        let dayLogs = logs.filter { calendar.isDate($0.day, inSameDayAs: day) }
        if dayLogs.contains(where: { $0.kind == .completed }) { return .completed }
        if dayLogs.contains(where: { $0.kind == .frozen }) { return .frozen }
        return nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 64, weight: .bold))
                            .foregroundStyle(LinearGradient(colors: [MirrieTheme.gold, MirrieTheme.flame], startPoint: .top, endPoint: .bottom))
                            .symbolEffect(.bounce, value: profile?.currentStreak ?? 0)
                        Text("\(profile?.currentStreak ?? 0) day Glow Streak")
                            .font(.mirrie(28, weight: .heavy))
                            .foregroundStyle(MirrieTheme.ink)
                        Text("Longest: \(profile?.longestStreak ?? 0) days · \(profile?.totalXP ?? 0) XP")
                            .font(.mirrie(14, weight: .bold))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    .padding(.top, 10)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            ForEach(Array(Calendar.current.veryShortWeekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                                Text(symbol)
                                    .font(.mirrie(12, weight: .bold))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                            HStack(spacing: 6) {
                                ForEach(week, id: \.self) { day in
                                    let kind = state(for: day)
                                    let isFuture = day > Date()
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(kind == .completed ? MirrieTheme.flame : (kind == .frozen ? MirrieTheme.frost : MirrieTheme.surfaceRaised))
                                        .opacity(isFuture ? 0.35 : 1)
                                        .frame(height: 36)
                                        .overlay {
                                            if kind == .frozen {
                                                Image(systemName: "snowflake").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                                            } else {
                                                Text(day.formatted(.dateTime.day()))
                                                    .font(.mirrie(12, weight: .bold))
                                                    .foregroundStyle(kind == .completed ? .white : MirrieTheme.inkSecondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity)
                                }
                            }
                        }
                        HStack(spacing: 14) {
                            LegendDot(color: MirrieTheme.flame, label: "Glowed")
                            LegendDot(color: MirrieTheme.frost, label: "Frozen")
                            LegendDot(color: MirrieTheme.surfaceRaised, label: "Missed")
                        }
                        .padding(.top, 4)
                    }
                    .mirrieCard()

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            Image(systemName: "shield.lefthalf.filled")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundStyle(MirrieTheme.frost)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(profile?.freezeShields ?? 0) of \(StreakEngine.maxShields) Freeze Shields")
                                    .font(.mirrie(18, weight: .heavy))
                                Text("Rest days happen. A shield auto-protects your streak when you miss a day.")
                                    .font(.mirrie(13, weight: .medium))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Button(boughtShield ? "Shield equipped!" : "Get a Shield · 200 XP") {
                            buyShield()
                        }
                        .buttonStyle(.tactile(MirrieTheme.frost, sound: .select))
                        .disabled(!canBuy || boughtShield)
                    }
                    .mirrieCard()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .background(MirrieTheme.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(.mirrie(16, weight: .heavy))
                }
            }
        }
    }

    private var canBuy: Bool {
        guard let profile else { return false }
        return StreakEngine().buyShield(profile.streakState) != nil
    }

    private func buyShield() {
        guard let profile, let updated = StreakEngine().buyShield(profile.streakState) else { return }
        profile.streakState = updated
        try? context.save()
        SoundAndHapticsEngine.shared.chestFanfare()
        withAnimation(.spring) { boughtShield = true }
        RoutineRepository(context: context).publishWidgetSnapshot()
    }
}

private struct LegendDot: View {
    let color: Color
    let label: String
    var body: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 14, height: 14)
            Text(label).font(.mirrie(12, weight: .bold)).foregroundStyle(MirrieTheme.inkSecondary)
        }
    }
}

/// Picker for the 6 built-in viral demo routines.
struct DemoPickerView: View {
    let onSaved: (RoutineRecord?, Bool) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tap a viral routine to see its Harmony Score, clashes and steps.")
                        .font(.mirrie(15, weight: .medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                    ForEach(DemoRoutines.all) { demo in
                        NavigationLink {
                            AnalysisResultView(analysis: DemoRoutines.analysis(for: demo), isDemo: true, onSaved: onSaved)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: demo.symbol)
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(demo.category.tint)
                                    .frame(width: 48, height: 48)
                                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(demo.category.tint.opacity(0.15)))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(demo.title).font(.mirrie(17, weight: .heavy)).foregroundStyle(MirrieTheme.ink)
                                    Text("\(demo.creator) · \(demo.platform.displayName) · \(demo.viralStat)")
                                        .font(.mirrie(12, weight: .semibold))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(MirrieTheme.inkSecondary)
                            }
                            .mirrieCard(padding: 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            .background(MirrieTheme.background.ignoresSafeArea())
            .navigationTitle("Viral Demo Routines")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

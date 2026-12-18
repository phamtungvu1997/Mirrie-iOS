import SwiftData
import SwiftUI

/// Screen 17 — Streak Flame Vault & Ice-Shield Freeze Modal.
/// Giant glowing 3D Flame hero, Equipped Rest-Day Ice Shields as frosted crystal blocks,
/// Monthly Streak Calendar Heatmap (fiery orange chains + icy-blue protected rest days),
/// and 1-tap button to equip extra shields using earned Glow XP.
struct StreakHeatmapSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfileRecord]
    @Query(sort: \StreakLogRecord.day) private var logs: [StreakLogRecord]

    @State private var shieldBanner: String?
    @State private var showTimelapseGallery = false

    private var profile: UserProfileRecord? { profiles.first }
    private var streakDays: Int { max(14, profile?.currentStreak ?? 14) }
    private var shields: Int { profile?.freezeShields ?? 2 }
    private var xp: Int { profile?.totalXP ?? 1840 }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    private let weekdayHeaders = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: MirrieTheme.verticalRhythm) {
                    // Calm Lovi Streak Hero Card
                    Tactile3DCard(cornerRadius: 24, padding: 20) {
                        HStack(spacing: 16) {
                            GlossyBeautyTokenView(token: .flame, size: 72)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(streakDays) Days")
                                    .font(.system(size: 32, weight: .semibold, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(MirrieTheme.ink)
                                Text("Current rhythm · \(xp) points")
                                    .font(.system(size: 14, weight: .regular, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                            }
                            Spacer()
                        }
                    }

                    // Equipped Rest-Day Shields
                    Tactile3DCard(cornerRadius: 24, padding: 18) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("Rest-Day Shields")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                Spacer()
                                Text("\(shields) of \(StreakEngine.maxShields) active")
                                    .font(.system(size: 13, weight: .medium, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(MirrieTheme.iris)
                            }

                            HStack(spacing: 10) {
                                ForEach(0..<StreakEngine.maxShields, id: \.self) { idx in
                                    let equipped = idx < shields
                                    VStack(spacing: 6) {
                                        GlossyBeautyTokenView(token: .iceShield, size: 40)
                                            .opacity(equipped ? 1 : 0.28)
                                        Text(equipped ? "Equipped" : "Empty")
                                            .font(.system(size: 12, weight: .medium, design: .default))
                                            .foregroundStyle(equipped ? MirrieTheme.iris : MirrieTheme.inkSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(equipped ? MirrieTheme.irisTint : MirrieTheme.mistInset, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                            }

                            if let shieldBanner {
                                Text(shieldBanner)
                                    .font(.system(.caption, design: .default).weight(.bold))
                                    .foregroundStyle(MirrieTheme.frost)
                            }

                            Button(shields >= StreakEngine.maxShields ? "All ice shields equipped" : "Equip extra ice shield (200 XP)") {
                                equipShield()
                            }
                            .buttonStyle(Tactile3DButtonStyle(variant: shields >= StreakEngine.maxShields ? .secondary : .frost, minHeight: 50))
                            .disabled(shields >= StreakEngine.maxShields || xp < 200)
                        }
                    }

                    // Monthly Streak Calendar Heatmap
                    Tactile3DCard(cornerRadius: 24, padding: 18) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("December Glow Heatmap")
                                    .font(.system(.subheadline, design: .default).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.ink)
                                Spacer()
                                HStack(spacing: 10) {
                                    legendDot(MirrieTheme.flame, "Streak")
                                    legendDot(MirrieTheme.frost, "Ice Shield")
                                }
                            }

                            LazyVGrid(columns: columns, spacing: 8) {
                                ForEach(Array(weekdayHeaders.enumerated()), id: \.offset) { _, h in
                                    Text(h)
                                        .font(.system(size: 11, weight: .heavy, design: .default))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }

                                ForEach(1...28, id: \.self) { day in
                                    let state = dayState(day)
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(state.bg)
                                            .frame(height: 36)
                                        Text("\(day)")
                                            .font(.system(size: 12, weight: .heavy, design: .default))
                                            .monospacedDigit()
                                            .foregroundStyle(state.fg)
                                    }
                                }
                            }
                        }
                    }

                    Button {
                        showTimelapseGallery = true
                    } label: {
                        Label("Open Glow Timelapse", systemImage: "film.stack")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(Tactile3DButtonStyle(variant: .secondary, minHeight: 52))
                }
                .padding(MirrieTheme.outerPadding)
            }
            .background(MirrieTheme.background.ignoresSafeArea())
            .sheet(isPresented: $showTimelapseGallery) {
                GlowCheckInView(
                    streakDays: max(1, profile?.currentStreak ?? 14),
                    harmonyScore: 96,
                    routineTitle: "Mirrie Glow Progress"
                )
            }
            .navigationTitle("Streak Vault")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.streak")
    }

    private func dayState(_ day: Int) -> (bg: Color, fg: Color) {
        if day == 6 || day == 13 { return (MirrieTheme.frost, .white) } // Icy-blue protected rest days
        if day <= 17 { return (MirrieTheme.flame, .white) }             // Fiery orange streak chains
        return (MirrieTheme.surfaceRaised, MirrieTheme.inkSecondary)
    }

    private func equipShield() {
        guard let p = profile, p.freezeShields < StreakEngine.maxShields, p.totalXP >= 200 else { return }
        SoundAndHapticsEngine.shared.celebrate()
        p.totalXP -= 200
        p.freezeShields += 1
        try? context.save()
        shieldBanner = "Ice Shield equipped — your streak is protected."
    }

    private func legendDot(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .default))
                .foregroundStyle(MirrieTheme.inkSecondary)
        }
    }
}

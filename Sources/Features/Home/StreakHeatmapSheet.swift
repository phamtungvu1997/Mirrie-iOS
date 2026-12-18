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
                    // Giant Glowing 3D Flame Hero Card
                    Tactile3DCard(
                        cornerRadius: 28,
                        padding: 22,
                        fill: MirrieTheme.flameTint,
                        borderColor: MirrieTheme.flame,
                        showLip: true,
                        lipColor: MirrieTheme.flameLip
                    ) {
                        HStack(spacing: 16) {
                            GlossyBeautyTokenView(token: .flame, size: 78)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(streakDays) Days")
                                    .font(.system(size: 36, weight: .heavy, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(Color(hex: 0x1A1200))
                                Text("GLOW STREAK VAULT")
                                    .font(.system(size: 11, weight: .heavy, design: .default))
                                    .tracking(0.9)
                                    .foregroundStyle(Color(hex: 0xB85600))
                                Text("⚡ \(xp) Glow XP earned")
                                    .font(.system(.caption, design: .default).weight(.bold))
                                    .monospacedDigit()
                                    .foregroundStyle(Color(hex: 0x6B3B00))
                            }
                            Spacer()
                        }
                    }

                    // Equipped Rest-Day Shields (Frosted Crystal Blocks)
                    Tactile3DCard(cornerRadius: 24, padding: 18, borderColor: MirrieTheme.frost) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Equipped Rest-Day Shields")
                                    .font(.system(.subheadline, design: .default).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.ink)
                                Spacer()
                                Text("\(shields) / \(StreakEngine.maxShields) Ice Shields")
                                    .font(.system(.caption, design: .default).weight(.heavy))
                                    .monospacedDigit()
                                    .foregroundStyle(MirrieTheme.frost)
                            }

                            HStack(spacing: 10) {
                                ForEach(0..<StreakEngine.maxShields, id: \.self) { idx in
                                    let equipped = idx < shields
                                    VStack(spacing: 6) {
                                        GlossyBeautyTokenView(token: .iceShield, size: 42)
                                            .opacity(equipped ? 1 : 0.25)
                                        Text(equipped ? "Equipped" : "Empty Slot")
                                            .font(.system(size: 10, weight: .heavy, design: .default))
                                            .foregroundStyle(equipped ? MirrieTheme.frost : MirrieTheme.inkSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(equipped ? MirrieTheme.frostTint : MirrieTheme.surfaceRaised, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(equipped ? MirrieTheme.frost : MirrieTheme.border, lineWidth: 2))
                                }
                            }

                            if let shieldBanner {
                                Text(shieldBanner)
                                    .font(.system(.caption, design: .default).weight(.bold))
                                    .foregroundStyle(MirrieTheme.frost)
                            }

                            Button(shields >= StreakEngine.maxShields ? "MAX ICE SHIELDS EQUIPPED ✓" : "EQUIP EXTRA ICE SHIELD (200 XP)") {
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
                        Label("Open Glow Timelapse Gallery (9:16 MP4)", systemImage: "film.stack.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, cornerRadius: 20, minHeight: 54))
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
        shieldBanner = "❄️ Frosted Ice Shield equipped! Your streak is protected."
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

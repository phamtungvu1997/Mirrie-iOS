import SwiftData
import SwiftUI

/// Screen 18 — Viral System Touchpoints (3-in-1 Showcase Frame) + Profile Settings,
/// JSON Backup Export, Guideline 5.1.1 Delete All Data, and Triple-Tap Creator TikTok Filming Mode.
struct SystemTouchpointsShowcaseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfileRecord]
    @Query private var routines: [RoutineRecord]

    @State private var soundEnabled = SoundAndHapticsEngine.shared.isSoundEnabled
    @State private var hapticsEnabled = SoundAndHapticsEngine.shared.isHapticsEnabled
    @State private var showResetConfirm = false
    @State private var versionTapCount = 0
    @State private var creatorModeBanner: String?

    private var exportJSON: String {
        let titles = routines.map(\.title)
        let payload: [String: Any] = [
            "app": "Mirrie",
            "streak": profiles.first?.currentStreak ?? 14,
            "xp": profiles.first?.totalXP ?? 1840,
            "routines": titles
        ]
        if let data = try? JSONSerialization.data(withJSONObject: payload, options: .prettyPrinted),
           let str = String(data: data, encoding: .utf8) {
            return str
        }
        return "{}"
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: MirrieTheme.verticalRhythm) {
                    Text("Widgets & Shortcuts")
                        .font(.system(size: 24, weight: .heavy, design: .default))
                        .foregroundStyle(MirrieTheme.ink)

                    // 1. TikTok / IG Native iOS Share Sheet Drawer Preview
                    Tactile3DCard(cornerRadius: 24, padding: 16, showLip: true) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("1 · TikTok and Instagram share sheet")
                                .font(.system(size: 10, weight: .heavy, design: .default))
                                .tracking(0.8)
                                .foregroundStyle(MirrieTheme.sorbetRose)

                            HStack(spacing: 12) {
                                GlossyBeautyTokenView(token: .hairComb, size: 46)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("4-Step Hair Gloss Routine Ready")
                                        .font(.system(.subheadline, design: .default).weight(.heavy))
                                        .foregroundStyle(MirrieTheme.ink)
                                    Text("@silk.press.sam • 4 steps • Clash-Free ✓")
                                        .font(.system(.caption2, design: .default).weight(.medium))
                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                }
                            }

                            Button("Save to Mirrie") {
                                SoundAndHapticsEngine.shared.celebrate()
                            }
                            .buttonStyle(Tactile3DButtonStyle(variant: .matcha, cornerRadius: 16, minHeight: 46))
                        }
                    }

                    // 2. Dynamic Island & Lock Screen Live Activity Preview
                    Tactile3DCard(cornerRadius: 24, padding: 16, fill: MirrieTheme.velvetObsidian, borderColor: MirrieTheme.darkBorder) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("2 · Dynamic Island and Lock Screen Live Activity")
                                .font(.system(size: 10, weight: .heavy, design: .default))
                                .tracking(0.8)
                                .foregroundStyle(MirrieTheme.hydration)

                            HStack(spacing: 12) {
                                GlossyBeautyTokenView(token: .retinol, size: 38)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Retinol Absorbing • 00:24 left")
                                        .font(.system(.subheadline, design: .default).weight(.heavy))
                                        .monospacedDigit()
                                        .foregroundStyle(.white)
                                    Text("Next: Ceramide Barrier Cream")
                                        .font(.system(.caption2, design: .default).weight(.medium))
                                        .foregroundStyle(Color(hex: 0x99A3B8))
                                }
                                Spacer()
                                SingleBeautyRing(progress: 0.54, color: MirrieTheme.hydration, lineWidth: 5, size: 34)
                            }
                        }
                    }

                    // 3. Duolingo-Style Evening Guilt Widget (Small & Medium Side-by-Side)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("3 · Evening reminder widgets")
                            .font(.system(size: 10, weight: .heavy, design: .default))
                            .tracking(0.8)
                            .foregroundStyle(MirrieTheme.flame)

                        HStack(spacing: 12) {
                            // Daytime Happy Mascot
                            VStack(spacing: 8) {
                                MirrieMascotView(mood: .happy, size: 46)
                                Text("15-Day Rhythm Safe")
                                    .font(.system(.caption, design: .default).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.ink)
                                    .multilineTextAlignment(.center)
                                Text("Daytime • Calm")
                                    .font(.system(size: 10, weight: .bold, design: .default))
                                    .foregroundStyle(MirrieTheme.electricMatchaLip)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, minHeight: 146)
                            .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: 2))

                            // 10:45 PM Dramatic Sweating Mascot on fiery amber gradient
                            VStack(spacing: 8) {
                                MirrieMascotView(mood: .dramaticGuilt, size: 46)
                                Text("Don't sleep in your sunscreen!")
                                    .font(.system(.caption, design: .default).weight(.heavy))
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.center)
                                Text("75m left · 15-day streak")
                                    .font(.system(size: 10, weight: .heavy, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(Color(hex: 0xFFF2A6))
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, minHeight: 146)
                            .background(MirrieTheme.guiltAmberGradient, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.white.opacity(0.35), lineWidth: 2))
                        }
                    }

                    // Profile & Settings Controls (Sound/Haptics, Smart Cues, JSON Backup, Guideline 5.1.1 Reset)
                    Tactile3DCard(cornerRadius: 24, padding: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("App Preferences & Data")
                                .font(.system(.subheadline, design: .default).weight(.heavy))
                                .foregroundStyle(MirrieTheme.ink)

                            Toggle("Gentle Sound Chimes", isOn: $soundEnabled)
                                .tint(MirrieTheme.electricMatcha)
                                .onChange(of: soundEnabled) { _, val in
                                    SoundAndHapticsEngine.shared.isSoundEnabled = val
                                }

                            Toggle("Tactile Haptics", isOn: $hapticsEnabled)
                                .tint(MirrieTheme.electricMatcha)
                                .onChange(of: hapticsEnabled) { _, val in
                                    SoundAndHapticsEngine.shared.isHapticsEnabled = val
                                }

                            HStack(spacing: 10) {
                                ShareLink(item: exportJSON) {
                                    Label("Export Backup", systemImage: "square.and.arrow.up")
                                        .font(.system(size: 13.5, weight: .semibold, design: .default))
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                }
                                .buttonStyle(.bordered)
                                .tint(MirrieTheme.ink)

                                Button {
                                    Task {
                                        if await NotificationScheduler.shared.requestAuthorization() {
                                            NotificationScheduler.shared.scheduleDailyCues(streak: profiles.first?.currentStreak ?? 14)
                                        }
                                    }
                                } label: {
                                    Text("Enable Reminders")
                                        .font(.system(size: 13.5, weight: .semibold, design: .default))
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(MirrieTheme.iris)
                            }

                            Button(role: .destructive) {
                                showResetConfirm = true
                            } label: {
                                Label("Delete All Data & Reset App", systemImage: "trash.fill")
                                    .font(.system(.caption, design: .default).weight(.heavy))
                                    .frame(maxWidth: .infinity, minHeight: 42)
                            }
                            .buttonStyle(.bordered)
                        }
                    }

                    if let creatorModeBanner {
                        Text(creatorModeBanner)
                            .font(.system(.caption, design: .default).weight(.heavy))
                            .foregroundStyle(MirrieTheme.electricMatchaLip)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }

                    // Triple-tap version footer for Creator TikTok Filming Mode
                    Text("Mirrie v2.0 • Liquid Glass + Tactile 3D Candy")
                        .font(.system(.caption2, design: .default).weight(.bold))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 6)
                        .onTapGesture {
                            versionTapCount += 1
                            if versionTapCount >= 3 {
                                versionTapCount = 0
                                DemoRoutines.seedCreatorFilmingMode(in: context)
                                SoundAndHapticsEngine.shared.chestFanfare()
                                creatorModeBanner = "Creator preview mode enabled (24-day rhythm, 98% harmony)"
                            }
                        }
                }
                .padding(MirrieTheme.outerPadding)
            }
            .background(MirrieTheme.background.ignoresSafeArea())
            .navigationTitle("Widgets & Shortcuts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog("Delete all routines, vanity items, and streaks?", isPresented: $showResetConfirm, titleVisibility: .visible) {
                Button("Delete All Data & Reset", role: .destructive) {
                    resetAllData()
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.touchpoints")
    }

    private func resetAllData() {
        try? context.delete(model: RoutineRecord.self)
        try? context.delete(model: RoutineStepRecord.self)
        try? context.delete(model: VanityProductRecord.self)
        try? context.delete(model: ShoppingItemRecord.self)
        try? context.delete(model: StreakLogRecord.self)
        try? context.delete(model: UserProfileRecord.self)
        try? context.save()
    }
}

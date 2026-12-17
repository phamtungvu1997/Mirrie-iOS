import SwiftUI

/// Top Sticky Liquid Glass HUD: Mirrie rounded logo + avatar (opens Touchpoints/Profile), right 🔥 Streak & 🛡️ Freeze Shield 3D pills.
struct TopGlassHUD: View {
    let streak: Int
    let shields: Int
    let onTapAvatar: () -> Void
    let onTapStreak: () -> Void
    let onTapShields: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onTapAvatar) {
                HStack(spacing: 9) {
                    MirrieMascotView(mood: .happy, size: 32)
                    Text("Mirrie")
                        .font(.system(size: 21, weight: .heavy, design: .rounded))
                        .foregroundStyle(MirrieTheme.ink)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .liquidGlassChrome(cornerRadius: 22)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mirrie Profile and System Touchpoints")
            .accessibilityIdentifier("hud.profile")

            Spacer()

            Button(action: onTapStreak) {
                HStack(spacing: 5) {
                    Text("🔥")
                    Text("\(streak)")
                        .monospacedDigit()
                }
            }
            .buttonStyle(
                Tactile3DPillButtonStyle(
                    fill: MirrieTheme.flameTint,
                    lip: MirrieTheme.flameLip,
                    border: MirrieTheme.flame,
                    foreground: Color(hex: 0xB85600)
                )
            )
            .accessibilityLabel("Glow streak \(streak) days")
            .accessibilityIdentifier("hud.streak")

            Button(action: onTapShields) {
                HStack(spacing: 5) {
                    Text("🛡️")
                    Text("\(shields)")
                        .monospacedDigit()
                }
            }
            .buttonStyle(
                Tactile3DPillButtonStyle(
                    fill: MirrieTheme.frostTint,
                    lip: MirrieTheme.frostLip,
                    border: MirrieTheme.frost,
                    foreground: Color(hex: 0x096696)
                )
            )
            .accessibilityLabel("\(shields) Ice Freeze Shields")
            .accessibilityIdentifier("hud.shields")
        }
    }
}

/// Interactive 7-Day Cycle Strip: M T W T F S S capsules with miniature flame + cycle dot.
struct SevenDayCycleStrip: View {
    @Binding var selectedDayIndex: Int

    private struct DayCycleItem: Identifiable {
        let id: Int
        let letter: String
        let cycleName: String
        let dotColor: Color
        let completed: Bool
        let isToday: Bool
    }

    private let days: [DayCycleItem] = [
        DayCycleItem(id: 0, letter: "M", cycleName: "Exfoliate", dotColor: MirrieTheme.hydration, completed: true, isToday: false),
        DayCycleItem(id: 1, letter: "T", cycleName: "Retinol", dotColor: MirrieTheme.flame, completed: true, isToday: false),
        DayCycleItem(id: 2, letter: "W", cycleName: "Recovery", dotColor: MirrieTheme.electricMatcha, completed: true, isToday: false),
        DayCycleItem(id: 3, letter: "T", cycleName: "Retinoid", dotColor: MirrieTheme.flame, completed: true, isToday: true),
        DayCycleItem(id: 4, letter: "F", cycleName: "Recovery", dotColor: MirrieTheme.electricMatcha, completed: false, isToday: false),
        DayCycleItem(id: 5, letter: "S", cycleName: "Nail Care", dotColor: MirrieTheme.sorbetRose, completed: false, isToday: false),
        DayCycleItem(id: 6, letter: "S", cycleName: "Hair Gloss", dotColor: MirrieTheme.gold, completed: false, isToday: false)
    ]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(days) { day in
                let isSelected = selectedDayIndex == day.id
                Button {
                    SoundAndHapticsEngine.shared.tap(.select)
                    withAnimation(MirrieTheme.Motion.snappy) { selectedDayIndex = day.id }
                } label: {
                    VStack(spacing: 5) {
                        Text(day.letter)
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundStyle(isSelected ? .white : MirrieTheme.inkSecondary)

                        Image(systemName: day.completed ? "flame.fill" : "circle.dashed")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(
                                isSelected ? .white : (day.completed ? MirrieTheme.flame : MirrieTheme.borderStrong)
                            )

                        Circle()
                            .fill(isSelected ? Color.white : day.dotColor)
                            .frame(width: 6, height: 6)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        isSelected ? MirrieTheme.ink : MirrieTheme.surface,
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(
                                day.isToday && !isSelected ? MirrieTheme.electricMatcha : (isSelected ? MirrieTheme.ink : MirrieTheme.border),
                                lineWidth: MirrieTheme.borderWidth
                            )
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Shaking golden 3-Day Streak Bonus Chest card.
struct BonusChestCard: View {
    let claimed: Bool
    let onClaim: () -> Void
    @State private var wiggle: Double = 0

    var body: some View {
        Tactile3DCard(
            cornerRadius: 22,
            padding: 14,
            fill: claimed ? MirrieTheme.surface : Color(light: 0xFFFBF0, dark: 0x262011),
            borderColor: claimed ? MirrieTheme.border : MirrieTheme.gold
        ) {
            HStack(spacing: 12) {
                GlossyBeautyTokenView(token: .chest, size: 46)
                    .rotationEffect(.degrees(claimed ? 0 : wiggle))

                VStack(alignment: .leading, spacing: 2) {
                    Text(claimed ? "Bonus Chest Claimed" : "3-Day Streak Bonus Chest")
                        .font(.system(.subheadline, design: .rounded).weight(.heavy))
                        .foregroundStyle(MirrieTheme.ink)
                    Text(claimed ? "+75 Glow XP added to your vault" : "Tap to unlock +75 Glow XP & Shield progress")
                        .font(.system(.caption2, design: .default).weight(.medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }

                Spacer()

                if !claimed {
                    Button("OPEN", action: onClaim)
                        .buttonStyle(
                            Tactile3DPillButtonStyle(
                                fill: MirrieTheme.gold,
                                lip: MirrieTheme.goldLip,
                                border: MirrieTheme.goldLip,
                                foreground: Color(hex: 0x1A1200)
                            )
                        )
                } else {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title3)
                        .foregroundStyle(MirrieTheme.electricMatcha)
                }
            }
        }
        .onAppear {
            guard !claimed else { return }
            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                wiggle = 5
            }
        }
    }
}

import SwiftUI

/// Centered subtle section divider label (calm editorial rhythm, no ALL-CAPS eyebrows).
struct MirrieSectionLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 13.5, weight: .medium, design: .default))
            .foregroundStyle(MirrieTheme.inkSecondary)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 6)
    }
}

/// Clean 7-day circular strip (Day 1 .. Day 7) right under the editorial greeting.
/// Active day has a pure white circle + soft shadow + #5965E8 numeral; completed days have #ECEEFF fill + checkmark.
struct SevenDayCycleStrip: View {
    @Binding var selectedDayIndex: Int

    private let days: [(label: String, number: String, completed: Bool)] = [
        ("Day 1", "1", true),
        ("Day 2", "2", true),
        ("Day 3", "3", true),
        ("Day 4", "4", false),
        ("Day 5", "5", false),
        ("Day 6", "6", false),
        ("Day 7", "7", false)
    ]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(days.enumerated()), id: \.offset) { idx, item in
                let isSelected = idx == selectedDayIndex
                let isDone = item.completed && !isSelected

                Button {
                    SoundAndHapticsEngine.shared.tap(.tick)
                    withAnimation(MirrieTheme.Motion.snappy) {
                        selectedDayIndex = idx
                    }
                } label: {
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(
                                    isSelected
                                        ? Color.white
                                        : (isDone ? MirrieTheme.irisTint : Color.white.opacity(0.60))
                                )
                                .frame(width: 40, height: 40)
                                .overlay {
                                    Circle()
                                        .strokeBorder(
                                            isSelected ? MirrieTheme.iris.opacity(0.22) : Color.black.opacity(0.04),
                                            lineWidth: isSelected ? 1.2 : 0.75
                                        )
                                }
                                .shadow(
                                    color: isSelected ? MirrieTheme.iris.opacity(0.14) : Color.clear,
                                    radius: 10,
                                    y: 4
                                )

                            if isDone {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(MirrieTheme.iris)
                            } else {
                                Text(item.number)
                                    .font(.system(size: 15, weight: isSelected ? .semibold : .medium, design: .default))
                                    .monospacedDigit()
                                    .foregroundStyle(isSelected ? MirrieTheme.iris : MirrieTheme.inkSecondary)
                            }
                        }

                        Text(item.label)
                            .font(.system(size: 10.5, weight: isSelected ? .semibold : .regular, design: .default))
                            .foregroundStyle(isSelected ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Clean spacious daily plan checklist row with animated circular checkbox.
struct DailyPlanChecklistRow: View {
    let title: String
    let subtitle: String
    let isCompleted: Bool
    let trailingSymbol: String
    let trailingTint: Color
    var accessibilityID: String? = nil
    let onToggle: () -> Void
    let onOpen: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? MirrieTheme.iris : Color.clear)
                        .frame(width: 28, height: 28)
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    isCompleted ? MirrieTheme.iris : Color(hex: 0xC5C5CE),
                                    lineWidth: 1.75
                                )
                        }
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundStyle(.white)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 36, height: 36)
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isCompleted ? "Mark \(title) incomplete" : "Mark \(title) complete")

            Button(action: onOpen) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.system(size: 16.5, weight: .medium, design: .default))
                            .foregroundStyle(isCompleted ? MirrieTheme.inkSecondary : MirrieTheme.ink)
                            .strikethrough(isCompleted, color: MirrieTheme.inkSecondary.opacity(0.6))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(subtitle)
                            .font(.system(size: 13.5, weight: .regular, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    ZStack {
                        Circle()
                            .fill(trailingTint.opacity(0.14))
                            .frame(width: 38, height: 38)
                        Image(systemName: trailingSymbol)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(trailingTint)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(accessibilityID ?? "")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.04), lineWidth: 0.75)
                }
                .shadow(color: MirrieTheme.cardShadow, radius: 14, y: 4)
        }
        .animation(MirrieTheme.Motion.bouncy, value: isCompleted)
    }
}

/// Skin Diary card: "How does your skin feel today?" with 5 minimal circular face buttons.
struct SkinDiaryCard: View {
    @Binding var selectedMood: Int?

    private let moods: [(label: String, mouthCurve: CGFloat)] = [
        ("Bad", -0.7),
        ("Not great", -0.3),
        ("Okay", 0.0),
        ("Good", 0.45),
        ("Awesome", 0.85)
    ]

    var body: some View {
        Tactile3DCard(cornerRadius: 22, padding: 18) {
            VStack(spacing: 16) {
                Text("How does your skin feel today?")
                    .font(.system(size: 16, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 8) {
                    ForEach(Array(moods.enumerated()), id: \.offset) { idx, mood in
                        let isSelected = selectedMood == idx
                        Button {
                            SoundAndHapticsEngine.shared.tap(.pop)
                            withAnimation(MirrieTheme.Motion.bouncy) {
                                selectedMood = idx
                            }
                        } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    Circle()
                                        .fill(isSelected ? MirrieTheme.irisTint : MirrieTheme.mistInset)
                                        .frame(width: 48, height: 48)
                                        .overlay {
                                            Circle()
                                                .strokeBorder(
                                                    isSelected ? MirrieTheme.iris : Color.clear,
                                                    lineWidth: 1.5
                                                )
                                        }

                                    MinimalMoodFace(
                                        curve: mood.mouthCurve,
                                        color: isSelected ? MirrieTheme.iris : MirrieTheme.inkSecondary
                                    )
                                    .frame(width: 24, height: 24)
                                }
                                .scaleEffect(isSelected ? 1.06 : 1.0)

                                Text(mood.label)
                                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular, design: .default))
                                    .foregroundStyle(isSelected ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

private struct MinimalMoodFace: View {
    let curve: CGFloat
    let color: Color

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let eyeY = h * 0.34
            let eyeR: CGFloat = 1.9

            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.28 - eyeR, y: eyeY - eyeR, width: eyeR * 2, height: eyeR * 2)), with: .color(color))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.72 - eyeR, y: eyeY - eyeR, width: eyeR * 2, height: eyeR * 2)), with: .color(color))

            var mouth = Path()
            let left = CGPoint(x: w * 0.26, y: h * 0.66)
            let right = CGPoint(x: w * 0.74, y: h * 0.66)
            let ctrl = CGPoint(x: w * 0.50, y: h * 0.66 + curve * h * 0.26)
            mouth.move(to: left)
            mouth.addQuadCurve(to: right, control: ctrl)
            ctx.stroke(mouth, with: .color(color), style: StrokeStyle(lineWidth: 1.75, lineCap: .round))
        }
    }
}

/// Crisp white product/step card with fit & clash-free badges and #F3F3F6 "Why we picked it" inset.
struct RoutineRecommendationCard: View {
    let stepIndex: Int
    let step: RoutineStepRecord
    let fitPercent: Int
    let hasConflict: Bool
    let onStart: () -> Void

    var body: some View {
        Button(action: onStart) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(MirrieTheme.mistInset)
                            .frame(width: 58, height: 58)
                        GlossyBeautyTokenView(
                            token: GlossyBeautyToken.forStep(title: step.title, family: step.ingredients.first),
                            size: 38
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Text("\(fitPercent)% fit")
                                .font(.system(size: 12, weight: .semibold, design: .default))
                                .monospacedDigit()
                                .foregroundStyle(MirrieTheme.sageFit)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(MirrieTheme.sageTint, in: Capsule())

                            Text(hasConflict ? "Check pairing" : "Clash-Free")
                                .font(.system(size: 12, weight: .medium, design: .default))
                                .foregroundStyle(hasConflict ? MirrieTheme.coralCaution : MirrieTheme.iris)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(hasConflict ? MirrieTheme.coralTint : MirrieTheme.irisTint, in: Capsule())
                        }

                        Text(step.title)
                            .font(.system(size: 16.5, weight: .semibold, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("Step \(stepIndex) · \(step.waitSeconds > 0 ? "\(step.waitSeconds)s absorption" : "Apply gently")")
                            .font(.system(size: 13, weight: .regular, design: .default))
                            .monospacedDigit()
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }

                    Spacer(minLength: 0)
                }

                // Concentric #F3F3F6 "Why we picked it" inset box (outer 22 - padding 16 = inner 14)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Why we picked it")
                        .font(.system(size: 12, weight: .semibold, design: .default))
                        .foregroundStyle(MirrieTheme.ink)
                    Text(step.detail.isEmpty ? "Sequenced by viscosity and active tolerance so your skin barrier stays calm." : step.detail)
                        .font(.system(size: 13.5, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(MirrieTheme.mistInset, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(Color.black.opacity(0.04), lineWidth: 0.75)
                    }
                    .shadow(color: MirrieTheme.cardShadow, radius: 14, y: 4)
            }
        }
        .buttonStyle(.plain)
    }
}

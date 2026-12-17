import SwiftData
import SwiftUI

extension RoutineCategory {
    var tint: Color {
        switch self {
        case .am: return MirrieTheme.flame
        case .pm: return MirrieTheme.terracotta
        case .washDay: return MirrieTheme.hydration
        case .nailPrep: return MirrieTheme.barrier
        }
    }
}

/// Sticky header: wordmark + Glow Streak flame pill + Freeze Shield pill.
struct HomeHeader: View {
    let streak: Int
    let shields: Int
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            MirrieWordmark(size: 28)
            Spacer()
            Button(action: onTap) {
                HStack(spacing: 8) {
                    MirriePill(systemImage: "flame.fill", text: "\(streak)", tint: MirrieTheme.flame)
                    MirriePill(systemImage: "snowflake", text: "\(shields)", tint: MirrieTheme.frost)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(streak) day Glow Streak, \(shields) Freeze Shields")
        }
        .padding(.top, 4)
    }
}

/// Horizontal 7-day week strip (Cal AI style) with streak flames on completed days.
struct WeekStrip: View {
    @Binding var selected: Date
    let completedDays: Set<Date>
    let frozenDays: Set<Date>

    private var days: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (-3...3).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(days, id: \.self) { day in
                let calendar = Calendar.current
                let isSelected = calendar.isDate(day, inSameDayAs: selected)
                let isToday = calendar.isDateInToday(day)
                let done = completedDays.contains(day)
                let frozen = frozenDays.contains(day)
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { selected = day }
                } label: {
                    VStack(spacing: 6) {
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(.mirrie(12, weight: .bold))
                            .foregroundStyle(isSelected ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                        ZStack {
                            Circle()
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: done || frozen ? [] : [3, 3]))
                                .foregroundStyle(done ? (frozen ? MirrieTheme.frost : MirrieTheme.flame) : MirrieTheme.borderStrong)
                                .background(Circle().fill(done ? (frozen ? MirrieTheme.frost.opacity(0.15) : MirrieTheme.flame.opacity(0.15)) : .clear))
                            if done {
                                Image(systemName: frozen ? "snowflake" : "flame.fill")
                                    .font(.system(size: 13, weight: .heavy))
                                    .foregroundStyle(frozen ? MirrieTheme.frost : MirrieTheme.flame)
                            } else {
                                Text(day.formatted(.dateTime.day()))
                                    .tabularRounded(14, weight: .bold)
                                    .foregroundStyle(isToday ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                            }
                        }
                        .frame(width: 36, height: 36)
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isSelected ? MirrieTheme.surface : .clear)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(isSelected ? MirrieTheme.border : .clear, lineWidth: MirrieTheme.borderWidth)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct RoutineCard: View {
    let routine: RoutineRecord
    let isDone: Bool
    let onStart: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(routine.category.tint.opacity(0.15))
                Image(systemName: routine.category.symbol)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(routine.category.tint)
            }
            .frame(width: 50, height: 50)

            VStack(alignment: .leading, spacing: 4) {
                Text(routine.category.shortTitle.uppercased())
                    .font(.mirrie(11, weight: .black))
                    .foregroundStyle(routine.category.tint)
                Text(routine.title)
                    .font(.mirrie(17, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Label("\(routine.steps.count) steps", systemImage: "list.number")
                    Label("\(routine.estimatedMinutes) min", systemImage: "timer")
                    if !routine.conflictTitles.isEmpty {
                        Label("\(routine.conflictTitles.count)", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(MirrieTheme.danger)
                    }
                }
                .font(.mirrie(12, weight: .bold))
                .foregroundStyle(MirrieTheme.inkSecondary)
            }
            Spacer(minLength: 4)
            if isDone {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(MirrieTheme.actives)
            } else {
                Button("Start") { onStart() }
                    .buttonStyle(Tactile3DButtonStyle(fill: routine.category.tint, sound: .pop, fullWidth: false, verticalPadding: 9))
                    .frame(width: 84)
            }
        }
        .mirrieCard(padding: 14)
    }
}

/// Shaking Duolingo-style daily bonus chest.
struct DailyChestCard: View {
    let profile: UserProfileRecord?
    @Environment(\.modelContext) private var context
    @State private var reward: Int?

    private var available: Bool {
        guard let profile else { return false }
        guard let last = profile.lastBonusChestDay else { return true }
        return !Calendar.current.isDateInToday(last)
    }

    var body: some View {
        HStack(spacing: 16) {
            TreasureChest(open: !available || reward != nil)
                .frame(width: 64, height: 56)
                .phaseAnimator(available && reward == nil ? [0.0, -8, 8, -6, 6, 0, 0, 0] : [0.0]) { chest, angle in
                    chest.rotationEffect(.degrees(angle), anchor: .bottom)
                } animation: { _ in .easeInOut(duration: 0.09) }
            VStack(alignment: .leading, spacing: 4) {
                Text(reward != nil ? "+\(reward ?? 0) XP claimed!" : (available ? "Daily Bonus Chest" : "Chest opened"))
                    .font(.mirrie(17, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)
                    .contentTransition(.numericText())
                Text(available ? "Finish a routine or tap to open today's chest." : "Come back tomorrow for another chest.")
                    .font(.mirrie(13, weight: .medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            Spacer(minLength: 0)
        }
        .mirrieCard(padding: 14)
        .contentShape(Rectangle())
        .onTapGesture {
            guard available, reward == nil else { return }
            if let xp = RoutineRepository(context: context).claimDailyChest() {
                SoundAndHapticsEngine.shared.chestFanfare()
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { reward = xp }
            }
        }
    }
}

struct TreasureChest: View {
    var open: Bool
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack(alignment: .bottom) {
                if open {
                    Image(systemName: "sparkles")
                        .font(.system(size: h * 0.4, weight: .bold))
                        .foregroundStyle(MirrieTheme.gold)
                        .offset(y: -h * 0.62)
                }
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(hex: 0xC97B2A))
                    .frame(width: w, height: h * 0.58)
                    .overlay(Rectangle().fill(MirrieTheme.gold).frame(width: w * 0.14))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color(hex: 0x8A4F14), lineWidth: 3))
                UnevenRoundedRectangle(topLeadingRadius: 14, bottomLeadingRadius: 3, bottomTrailingRadius: 3, topTrailingRadius: 14, style: .continuous)
                    .fill(Color(hex: 0xE09A45))
                    .frame(width: w, height: h * 0.42)
                    .overlay(UnevenRoundedRectangle(topLeadingRadius: 14, bottomLeadingRadius: 3, bottomTrailingRadius: 3, topTrailingRadius: 14, style: .continuous).strokeBorder(Color(hex: 0x8A4F14), lineWidth: 3))
                    .rotationEffect(.degrees(open ? -24 : 0), anchor: .bottomLeading)
                    .offset(y: -h * 0.56)
                Circle().fill(MirrieTheme.gold).frame(width: w * 0.18).offset(y: -h * 0.42)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

struct ImportToast: View {
    let symbol: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(MirrieTheme.editorialWarmGradient))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.mirrie(15, weight: .heavy)).foregroundStyle(MirrieTheme.ink)
                    Text(subtitle).font(.mirrie(12, weight: .medium)).foregroundStyle(MirrieTheme.inkSecondary).lineLimit(1)
                }
                Spacer()
                Text("Import")
                    .font(.mirrie(14, weight: .heavy))
                    .foregroundStyle(MirrieTheme.hydration)
            }
            .mirrieCard(padding: 12, corner: 18)
        }
        .buttonStyle(.plain)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

enum FABAction: CaseIterable {
    case scan, importLink, demo

    var title: String {
        switch self {
        case .scan: return "Scan Shelf / Product"
        case .importLink: return "Import TikTok / IG Link"
        case .demo: return "Try a Viral Demo Routine"
        }
    }

    var symbol: String {
        switch self {
        case .scan: return "camera.viewfinder"
        case .importLink: return "link"
        case .demo: return "sparkles"
        }
    }

    var tint: Color {
        switch self {
        case .scan: return MirrieTheme.hydration
        case .importLink: return MirrieTheme.barrier
        case .demo: return MirrieTheme.terracotta
        }
    }
}

/// Floating "+" FAB that fans out into Scan / Import / Demo actions.
struct FloatingActionMenu: View {
    @Binding var isOpen: Bool
    let onSelect: (FABAction) -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: 12) {
            if isOpen {
                ForEach(Array(FABAction.allCases.enumerated()), id: \.offset) { index, action in
                    Button {
                        onSelect(action)
                    } label: {
                        HStack(spacing: 10) {
                            Text(action.title).font(.mirrie(15, weight: .heavy))
                            Image(systemName: action.symbol).font(.system(size: 16, weight: .bold))
                        }
                    }
                    .buttonStyle(Tactile3DButtonStyle(fill: action.tint, sound: .select, fullWidth: false, verticalPadding: 12))
                    .transition(.move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.8, anchor: .bottomTrailing)))
                    .animation(.spring(response: 0.35, dampingFraction: 0.7).delay(Double(FABAction.allCases.count - index) * 0.04), value: isOpen)
                }
            }
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { isOpen.toggle() }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .heavy))
                    .rotationEffect(.degrees(isOpen ? 45 : 0))
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(Tactile3DButtonStyle(fill: MirrieTheme.hydration, cornerRadius: 22, sound: .pop, fullWidth: false, verticalPadding: 14))
            .accessibilityLabel(isOpen ? "Close menu" : "Add routine")
        }
    }
}

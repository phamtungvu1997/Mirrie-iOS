import ActivityKit
import SwiftUI
import WidgetKit

struct MirrieEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct MirrieProvider: TimelineProvider {
    func placeholder(in context: Context) -> MirrieEntry {
        MirrieEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (MirrieEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MirrieEntry>) -> Void) {
        let entry = currentEntry()
        let refresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }

    private func currentEntry() -> MirrieEntry {
        MirrieEntry(date: Date(), snapshot: SharedAppGroupStore.loadSnapshot() ?? .placeholder)
    }
}

private enum WidgetPalette {
    static let hydration = Color(red: 0.110, green: 0.690, blue: 0.965)
    static let actives = Color(red: 0.196, green: 0.843, blue: 0.294)
    static let barrier = Color(red: 1.0, green: 0.420, blue: 0.545)
    static let flame = Color(red: 1.0, green: 0.584, blue: 0.0)
    static let guiltGradient = LinearGradient(
        colors: [Color(red: 1.0, green: 0.42, blue: 0.0), Color(red: 1.0, green: 0.23, blue: 0.19)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct MirrieStreakWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MirrieEntry

    private var isEveningGuilt: Bool {
        let hour = Calendar.current.component(.hour, from: entry.date)
        return !entry.snapshot.completedToday && hour >= 21
    }

    var body: some View {
        Group {
            if isEveningGuilt {
                eveningGuiltContent
            } else {
                daytimeHappyContent
            }
        }
        .containerBackground(for: .widget) {
            if isEveningGuilt {
                WidgetPalette.guiltGradient
            } else {
                Color(red: 0.973, green: 0.976, blue: 0.988)
            }
        }
    }

    private var daytimeHappyContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("🔥 \(entry.snapshot.streak) Streak Safe ✨")
                    .font(.system(.caption, design: .rounded).weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(WidgetPalette.flame)
                Spacer()
                Text("🛡️ \(entry.snapshot.freezeShields)")
                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                    .monospacedDigit()
            }

            if family == .systemMedium {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.snapshot.nextRoutineTitle)
                            .font(.system(.headline, design: .rounded).weight(.heavy))
                            .lineLimit(2)
                        Text("Harmony \(entry.snapshot.harmonyScore)% • Ready")
                            .font(.system(.caption2, design: .rounded).weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        miniRing(entry.snapshot.hydration, WidgetPalette.hydration)
                        miniRing(entry.snapshot.actives, WidgetPalette.actives)
                        miniRing(entry.snapshot.barrier, WidgetPalette.barrier)
                    }
                }
            } else {
                Spacer()
                Text(entry.snapshot.nextRoutineTitle)
                    .font(.system(.subheadline, design: .rounded).weight(.heavy))
                    .lineLimit(2)
                Text("Harmony \(entry.snapshot.harmonyScore)%")
                    .font(.system(.caption2, design: .rounded).weight(.bold))
                    .foregroundStyle(WidgetPalette.actives)
            }
        }
        .padding(4)
    }

    private var eveningGuiltContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("😰 10:45 PM")
                .font(.system(.caption2, design: .rounded).weight(.heavy))
                .foregroundStyle(Color.white.opacity(0.85))
            Text("Don't sleep in your sunscreen!")
                .font(.system(.headline, design: .rounded).weight(.heavy))
                .foregroundStyle(.white)
                .lineLimit(2)
            Spacer()
            Text("75m left to save \(entry.snapshot.streak)🔥")
                .font(.system(.caption, design: .rounded).weight(.heavy))
                .monospacedDigit()
                .foregroundStyle(Color(red: 1.0, green: 0.95, blue: 0.65))
        }
        .padding(4)
    }

    private func miniRing(_ progress: Double, _ color: Color) -> some View {
        ZStack {
            Circle().stroke(color.opacity(0.22), lineWidth: 5)
            Circle()
                .trim(from: 0, to: max(0.05, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 28, height: 28)
    }
}

struct MirrieStreakWidget: Widget {
    let kind: String = "MirrieStreakWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MirrieProvider()) { entry in
            MirrieStreakWidgetView(entry: entry)
        }
        .configurationDisplayName("Mirrie Glow Streak")
        .description("Track your Harmony Score, Glow Streak, and evening barrier reminder.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

/// Real Dynamic Island & Lock Screen Live Activity for absorption / nail-cure timers.
struct RoutineTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RoutineTimerAttributes.self) { context in
            HStack(spacing: 12) {
                Text(context.attributes.emoji)
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(context.state.stepTitle) • \(format(context.state.secondsRemaining)) left")
                        .font(.system(.subheadline, design: .rounded).weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                    Text("Next: \(context.state.nextStepTitle)")
                        .font(.system(.caption2, design: .rounded).weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.75))
                }
                Spacer()
            }
            .padding(14)
            .activityBackgroundTint(Color(red: 0.043, green: 0.051, blue: 0.071))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.attributes.emoji).font(.title3)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(format(context.state.secondsRemaining))
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(WidgetPalette.hydration)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("\(context.state.stepTitle) — Next: \(context.state.nextStepTitle)")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .lineLimit(1)
                }
            } compactLeading: {
                Text(context.attributes.emoji)
            } compactTrailing: {
                Text(format(context.state.secondsRemaining))
                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(WidgetPalette.hydration)
            } minimal: {
                Text(context.attributes.emoji)
            }
        }
    }

    private func format(_ secs: Int) -> String {
        String(format: "%02d:%02d", secs / 60, secs % 60)
    }
}

@main
struct MirrieWidgetBundle: WidgetBundle {
    var body: some Widget {
        MirrieStreakWidget()
        RoutineTimerLiveActivity()
    }
}

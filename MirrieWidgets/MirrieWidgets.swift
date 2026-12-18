import ActivityKit
import AppIntents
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
    static let hydration = Color(red: 0.039, green: 0.518, blue: 1.0)
    static let actives = Color(red: 0.188, green: 0.820, blue: 0.345)
    static let barrier = Color(red: 1.0, green: 0.216, blue: 0.373)
    static let flame = Color(red: 1.0, green: 0.624, blue: 0.039)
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
            if family == .accessoryCircular {
                lockScreenCircularContent
            } else if isEveningGuilt {
                eveningGuiltContent
            } else {
                daytimeHappyContent
            }
        }
        .containerBackground(for: .widget) {
            if family == .accessoryCircular {
                Color.clear
            } else if isEveningGuilt {
                WidgetPalette.guiltGradient
            } else {
                Color(red: 0.961, green: 0.961, blue: 0.969)
            }
        }
    }

    private var lockScreenCircularContent: some View {
        Gauge(value: Double(entry.snapshot.harmonyScore), in: 0...100) {
            Text("🔥")
        } currentValueLabel: {
            Text("\(entry.snapshot.streak)")
                .font(.system(.headline, design: .rounded).weight(.heavy))
                .monospacedDigit()
        }
        .gaugeStyle(.accessoryCircular)
    }

    private var daytimeHappyContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("🔥 \(entry.snapshot.streak) Streak Safe")
                    .font(.system(.caption, design: .rounded).weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(WidgetPalette.flame)
                Spacer()
                Text("🛡️ \(entry.snapshot.freezeShields)")
                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                    .monospacedDigit()
            }

            if family == .systemMedium {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(entry.snapshot.nextRoutineTitle)
                            .font(.system(.subheadline, design: .rounded).weight(.heavy))
                            .lineLimit(1)
                        Text("Harmony \(entry.snapshot.harmonyScore)% • \(entry.snapshot.completedToday ? "Done Today" : "Ready")")
                            .font(.system(.caption2, design: .rounded).weight(.bold))
                            .foregroundStyle(.secondary)

                        HStack(spacing: 8) {
                            Button(intent: CompleteNextStepIntent()) {
                                Label("Next Step", systemImage: "checkmark.circle.fill")
                                    .font(.system(.caption2, design: .rounded).weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(WidgetPalette.actives.opacity(0.18), in: Capsule())
                                    .foregroundStyle(WidgetPalette.actives)
                            }
                            .buttonStyle(.plain)

                            Button(intent: LogQuickRoutineIntent()) {
                                Label(entry.snapshot.completedToday ? "Logged" : "Log All", systemImage: "checkmark.circle")
                                    .font(.system(.caption2, design: .rounded).weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(WidgetPalette.barrier.opacity(0.16), in: Capsule())
                                    .foregroundStyle(WidgetPalette.barrier)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Spacer()
                    HStack(spacing: 6) {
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
            HStack {
                Text("75m left to save \(entry.snapshot.streak)🔥")
                    .font(.system(.caption, design: .rounded).weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(Color(red: 1.0, green: 0.95, blue: 0.65))
                if family == .systemMedium {
                    Spacer()
                    Button(intent: LogQuickRoutineIntent()) {
                        Text("Log Now")
                            .font(.system(.caption2, design: .rounded).weight(.heavy))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.white, in: Capsule())
                            .foregroundStyle(Color(red: 1.0, green: 0.25, blue: 0.20))
                    }
                    .buttonStyle(.plain)
                }
            }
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
        .frame(width: 26, height: 26)
    }
}

struct MirrieStreakWidget: Widget {
    let kind: String = "MirrieStreakWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MirrieProvider()) { entry in
            MirrieStreakWidgetView(entry: entry)
        }
        .configurationDisplayName("Mirrie Glow Streak")
        .description("Track your Harmony Score, Glow Streak, and check off routines right from Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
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

/// iOS 18+ Control Center & iPhone Action Button quick routine logger.
@available(iOS 18.0, *)
struct MirrieQuickLogControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.mirrie.control.quicklog") {
            ControlWidgetButton(action: LogQuickRoutineIntent()) {
                Label("Log Mirrie Glow", systemImage: "checkmark.circle")
            }
        }
        .displayName("Log Mirrie Routine")
        .description("1-tap routine check-in from Control Center or the Action Button.")
    }
}

@main
struct MirrieWidgetBundle: WidgetBundle {
    var body: some Widget {
        MirrieStreakWidget()
        RoutineTimerLiveActivity()
        if #available(iOS 18.0, *) {
            MirrieQuickLogControl()
        }
    }
}

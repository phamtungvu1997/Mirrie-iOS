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
    static let actives = Color(red: 0.204, green: 0.780, blue: 0.349)
    static let barrier = Color(red: 1.0, green: 0.420, blue: 0.545)
    static let flame = Color(red: 1.0, green: 0.588, blue: 0.0)
    static let frost = Color(red: 0.196, green: 0.678, blue: 0.902)
}

private struct WidgetRing: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.2), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
    }
}

private struct TripleRings: View {
    let snapshot: WidgetSnapshot
    var lineWidth: CGFloat = 9

    var body: some View {
        ZStack {
            WidgetRing(progress: snapshot.hydration, color: WidgetPalette.hydration, lineWidth: lineWidth)
            WidgetRing(progress: snapshot.actives, color: WidgetPalette.actives, lineWidth: lineWidth)
                .padding(lineWidth + 2)
            WidgetRing(progress: snapshot.barrier, color: WidgetPalette.barrier, lineWidth: lineWidth)
                .padding((lineWidth + 2) * 2)
        }
    }
}

struct MirrieRingsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MirrieEntry

    var body: some View {
        switch family {
        case .systemMedium:
            HStack(spacing: 16) {
                ZStack {
                    TripleRings(snapshot: entry.snapshot, lineWidth: 10)
                    VStack(spacing: 0) {
                        Text("\(entry.snapshot.harmonyScore)")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .monospacedDigit()
                        Text("glow").font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 120, height: 120)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill").foregroundStyle(WidgetPalette.flame)
                        Text("\(entry.snapshot.streak) day streak")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "snowflake").foregroundStyle(WidgetPalette.frost)
                        Text("\(entry.snapshot.freezeShields) shields")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 2)
                    Text(entry.snapshot.completedToday ? "Glowed today ✨" : "Up next")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundStyle(.secondary)
                    Text(entry.snapshot.nextRoutineTitle)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
        default:
            ZStack {
                TripleRings(snapshot: entry.snapshot, lineWidth: 9)
                VStack(spacing: 0) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(WidgetPalette.flame)
                    Text("\(entry.snapshot.streak)")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .monospacedDigit()
                }
            }
            .padding(2)
        }
    }
}

struct MirrieRingsWidget: Widget {
    let kind = "MirrieRingsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MirrieProvider()) { entry in
            MirrieRingsWidgetView(entry: entry)
                .containerBackground(for: .widget) { Color(uiColor: .systemBackground) }
                .widgetURL(URL(string: "mirrie://play-next"))
        }
        .configurationDisplayName("Glow Rings")
        .description("Your 3 Beauty Rings, Harmony Score and Glow Streak.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct MirrieStreakLockWidgetView: View {
    let entry: MirrieEntry

    var body: some View {
        let nextGoal = [3, 7, 14, 30, 50, 100, 180, 365].first { $0 > entry.snapshot.streak } ?? (entry.snapshot.streak + 100)
        Gauge(value: Double(entry.snapshot.streak), in: 0...Double(nextGoal)) {
            Image(systemName: "flame.fill")
        } currentValueLabel: {
            Text("\(entry.snapshot.streak)")
                .font(.system(size: 16, weight: .black, design: .rounded))
        }
        .gaugeStyle(.accessoryCircular)
    }
}

struct MirrieStreakLockWidget: Widget {
    let kind = "MirrieStreakLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MirrieProvider()) { entry in
            MirrieStreakLockWidgetView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
                .widgetURL(URL(string: "mirrie://play-next"))
        }
        .configurationDisplayName("Glow Streak")
        .description("Keep your streak alive from the Lock Screen.")
        .supportedFamilies([.accessoryCircular])
    }
}

@main
struct MirrieWidgetsBundle: WidgetBundle {
    var body: some Widget {
        MirrieRingsWidget()
        MirrieStreakLockWidget()
    }
}

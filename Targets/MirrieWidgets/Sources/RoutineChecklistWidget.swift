import AppIntents
import MirrieCore
import SwiftData
import SwiftUI
import WidgetKit

public struct ToggleRoutineStepIntent: AppIntent {
    public static let title: LocalizedStringResource = "Toggle Routine Step"
    public static let description = IntentDescription("Checks off the next Mirrie routine step right from your Home Screen.")

    @Parameter(title: "Step Index")
    public var stepIndex: Int

    public init() {
        self.stepIndex = 1
    }

    public init(stepIndex: Int) {
        self.stepIndex = stepIndex
    }

    @MainActor
    public func perform() async throws -> some IntentResult {
        if let container = try? MirrieModelContainer.makeShared() {
            let context = ModelContext(container)
            if let routines = try? context.fetch(FetchDescriptor<Routine>()),
               let target = routines.first(where: { $0.timeSlot == .pm }) ?? routines.first {
                let sorted = target.sortedSteps
                if let match = sorted.first(where: { $0.orderIndex == stepIndex }) {
                    match.isCompleted.toggle()
                    try? context.save()
                }
            }
        }
        return .result()
    }
}

struct RoutineChecklistEntry: TimelineEntry {
    let date: Date
    let title: String
    let items: [(order: Int, name: String, dosage: String, done: Bool)]
}

struct RoutineChecklistProvider: TimelineProvider {
    func placeholder(in context: Context) -> RoutineChecklistEntry {
        sampleEntry()
    }

    func getSnapshot(in context: Context, completion: @escaping (RoutineChecklistEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RoutineChecklistEntry>) -> Void) {
        let entry = loadEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> RoutineChecklistEntry {
        guard let container = try? MirrieModelContainer.makeShared() else {
            return sampleEntry()
        }
        let context = ModelContext(container)
        guard let routines = try? context.fetch(FetchDescriptor<Routine>()),
              let pm = routines.first(where: { $0.timeSlot == .pm }) ?? routines.first,
              !pm.steps.isEmpty else {
            return sampleEntry()
        }
        let mapped = pm.sortedSteps.prefix(3).map {
            (order: $0.orderIndex, name: $0.title, dosage: $0.dosage, done: $0.isCompleted)
        }
        return RoutineChecklistEntry(date: Date(), title: pm.title, items: mapped)
    }

    private func sampleEntry() -> RoutineChecklistEntry {
        RoutineChecklistEntry(
            date: Date(),
            title: "PM Glass-Skin Cycle",
            items: [
                (1, "Velvet Cleanse", "1 pump", true),
                (2, "Retinal 0.1%", "pea-size", false),
                (3, "Ceramide Seal", "1 scoop", false)
            ]
        )
    }
}

struct RoutineChecklistWidgetView: View {
    let entry: RoutineChecklistEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(BrandConfig.appName.uppercased())
                    .font(PeachGlazeTypography.monoMetric(10, weight: .bold))
                    .foregroundStyle(PeachGlazePalette.softSpecularRose)
                Spacer()
                Text(entry.title)
                    .font(PeachGlazeTypography.controlLabel(11))
                    .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                    .lineLimit(1)
            }

            ForEach(entry.items, id: \.order) { item in
                Button(intent: ToggleRoutineStepIntent(stepIndex: item.order)) {
                    HStack(spacing: 8) {
                        Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(item.done ? PeachGlazePalette.peachRoseGlaze : PeachGlazePalette.softSpecularRose.opacity(0.6))
                        Text(item.name)
                            .font(PeachGlazeTypography.controlLabel(12))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            .lineLimit(1)
                        Spacer()
                        Text(item.dosage)
                            .font(PeachGlazeTypography.monoMetric(10))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                    }
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(PeachGlazePalette.darkAubergine.opacity(0.55), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .environment(\.peachGlazeMetalEnabled, false)
        .containerBackground(for: .widget) {
            ZStack {
                LinearGradient(
                    colors: [PeachGlazePalette.deepPlumViolet, PeachGlazePalette.darkAubergine],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [PeachGlazePalette.peachRoseGlaze.opacity(0.20), .clear],
                    center: .topLeading,
                    startRadius: 8,
                    endRadius: 180
                )
            }
        }
    }
}

struct RoutineChecklistWidget: Widget {
    let kind: String = "MirrieRoutineChecklistWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RoutineChecklistProvider()) { entry in
            RoutineChecklistWidgetView(entry: entry)
        }
        .configurationDisplayName("Mirrie Glaze Checklist")
        .description("Check off your AM/PM beauty routine steps right from your Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

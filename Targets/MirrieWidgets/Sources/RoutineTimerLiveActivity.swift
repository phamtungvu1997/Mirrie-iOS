import ActivityKit
import MirrieCore
import SwiftUI
import WidgetKit

struct RoutineTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RoutineTimerAttributes.self) { context in
            // Lock Screen / Banner Live Activity in Peach Glaze 3D
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(context.attributes.domainLabel.uppercased())
                        .font(PeachGlazeTypography.monoMetric(10, weight: .bold))
                        .foregroundStyle(PeachGlazePalette.softSpecularRose)
                    Text(context.state.stepTitle)
                        .font(PeachGlazeTypography.editorialTitle(17))
                        .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                    Text(context.state.productName)
                        .font(PeachGlazeTypography.bodyCopy(12))
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(context.state.endsAt, style: .timer)
                        .font(PeachGlazeTypography.monoMetric(20, weight: .bold))
                        .foregroundStyle(PeachGlazePalette.peachRoseGlaze)
                        .monospacedDigit()
                    Text(context.state.activeBadge)
                        .font(PeachGlazeTypography.monoMetric(10))
                        .foregroundStyle(PeachGlazePalette.softSpecularRose)
                }
            }
            .padding(16)
            .activityBackgroundTint(PeachGlazePalette.darkAubergine)
            .activitySystemActionForegroundColor(PeachGlazePalette.softSpecularRose)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.stepTitle)
                        .font(PeachGlazeTypography.controlLabel(13))
                        .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.endsAt, style: .timer)
                        .font(PeachGlazeTypography.monoMetric(15, weight: .bold))
                        .foregroundStyle(PeachGlazePalette.peachRoseGlaze)
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("\(context.state.productName) · \(context.state.activeBadge)")
                        .font(PeachGlazeTypography.bodyCopy(12))
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                }
            } compactLeading: {
                Image(systemName: "drop.fill")
                    .foregroundStyle(PeachGlazePalette.peachRoseGlaze)
            } compactTrailing: {
                Text(context.state.endsAt, style: .timer)
                    .font(PeachGlazeTypography.monoMetric(12, weight: .bold))
                    .foregroundStyle(PeachGlazePalette.softSpecularRose)
                    .monospacedDigit()
            } minimal: {
                Image(systemName: "sparkles")
                    .foregroundStyle(PeachGlazePalette.peachRoseGlaze)
            }
            .keylineTint(PeachGlazePalette.peachRoseGlaze)
        }
    }
}

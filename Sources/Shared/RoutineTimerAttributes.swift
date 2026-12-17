import ActivityKit
import Foundation

/// Shared ActivityKit attributes for Mirrie's Dynamic Island & Lock Screen wait-timer Live Activity.
/// Compiled into both Mirrie and MirrieWidgets.
struct RoutineTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        var stepTitle: String
        var nextStepTitle: String
        var secondsRemaining: Int
        var totalSeconds: Int
        var endDate: Date
        var isPaused: Bool
    }

    var routineTitle: String
    var emoji: String
}

/// Safe ActivityKit controller that no-ops gracefully on simulator or when Live Activities are disabled.
@MainActor
final class MirrieLiveActivityController {
    static let shared = MirrieLiveActivityController()
    private var currentActivity: Activity<RoutineTimerAttributes>?

    private init() {}

    func start(routineTitle: String, emoji: String, stepTitle: String, nextStepTitle: String, seconds: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        end()
        let attrs = RoutineTimerAttributes(routineTitle: routineTitle, emoji: emoji)
        let state = RoutineTimerAttributes.ContentState(
            stepTitle: stepTitle,
            nextStepTitle: nextStepTitle,
            secondsRemaining: seconds,
            totalSeconds: max(1, seconds),
            endDate: Date().addingTimeInterval(TimeInterval(seconds)),
            isPaused: false
        )
        let content = ActivityContent(state: state, staleDate: state.endDate.addingTimeInterval(60))
        currentActivity = try? Activity<RoutineTimerAttributes>.request(attributes: attrs, content: content, pushType: nil)
    }

    func update(stepTitle: String, nextStepTitle: String, secondsRemaining: Int, totalSeconds: Int, isPaused: Bool) {
        guard let currentActivity else { return }
        let state = RoutineTimerAttributes.ContentState(
            stepTitle: stepTitle,
            nextStepTitle: nextStepTitle,
            secondsRemaining: max(0, secondsRemaining),
            totalSeconds: max(1, totalSeconds),
            endDate: Date().addingTimeInterval(TimeInterval(max(0, secondsRemaining))),
            isPaused: isPaused
        )
        let content = ActivityContent(state: state, staleDate: state.endDate.addingTimeInterval(60))
        Task { await currentActivity.update(content) }
    }

    func end() {
        guard let currentActivity else { return }
        self.currentActivity = nil
        Task { await currentActivity.end(nil, dismissalPolicy: .immediate) }
    }
}

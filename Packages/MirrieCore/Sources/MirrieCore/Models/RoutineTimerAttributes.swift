import Foundation
#if canImport(ActivityKit)
import ActivityKit

public struct RoutineTimerAttributes: ActivityAttributes, Sendable {
    public struct ContentState: Codable, Hashable, Sendable {
        public var stepTitle: String
        public var productName: String
        public var endsAt: Date
        public var totalSeconds: Int
        public var activeBadge: String

        public init(
            stepTitle: String,
            productName: String,
            endsAt: Date,
            totalSeconds: Int,
            activeBadge: String
        ) {
            self.stepTitle = stepTitle
            self.productName = productName
            self.endsAt = endsAt
            self.totalSeconds = totalSeconds
            self.activeBadge = activeBadge
        }
    }

    public var routineTitle: String
    public var domainLabel: String

    public init(routineTitle: String, domainLabel: String) {
        self.routineTitle = routineTitle
        self.domainLabel = domainLabel
    }
}
#endif

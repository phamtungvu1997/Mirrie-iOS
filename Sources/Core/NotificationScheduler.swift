import Foundation
import UserNotifications

/// Smart local notification scheduler for AM Cue, PM Cue, Wash/Nail Day Cue, Day-5 Trial Reminder,
/// and 22:30 Duolingo Streak-Rescue Alert (auto-canceled for tonight once today's routine completes).
@MainActor
final class NotificationScheduler {
    static let shared = NotificationScheduler()

    enum CategoryID {
        static let routineCue = "MIRRIE_ROUTINE_CUE"
    }

    enum ActionID {
        static let startNow = "MIRRIE_ACTION_START_NOW"
        static let snooze30m = "MIRRIE_ACTION_SNOOZE_30M"
        static let useFreezeShield = "MIRRIE_ACTION_FREEZE_SHIELD"
    }

    enum RequestID {
        static let amCue = "mirrie.cue.am"
        static let pmCue = "mirrie.cue.pm"
        static let ritualCue = "mirrie.cue.ritual"
        static let streakRescue = "mirrie.cue.streakRescue"
        static let trialReminder = "mirrie.trial.day5"
    }

    private let center = UNUserNotificationCenter.current()

    private init() {}

    func registerCategories() {
        let start = UNNotificationAction(identifier: ActionID.startNow, title: "▶ Start Now", options: [.foreground])
        let snooze = UNNotificationAction(identifier: ActionID.snooze30m, title: "⏰ Snooze 30m", options: [])
        let shield = UNNotificationAction(identifier: ActionID.useFreezeShield, title: "🛡️ Use Freeze Shield", options: [])
        let category = UNNotificationCategory(
            identifier: CategoryID.routineCue,
            actions: [start, snooze, shield],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        guard !LaunchConfiguration.isRunningTests else { return true }
        registerCategories()
        do {
            return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func scheduleTrialReminder(daysFromNow: Int = 5) {
        guard !LaunchConfiguration.isRunningTests else { return }
        let content = UNMutableNotificationContent()
        content.title = "Heads up: 2 days left in your Glow Trial ✨"
        content.body = "Your 7-day Mirrie Super trial ends in 48 hours. Cancel anytime in Settings."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(max(60, daysFromNow * 86_400)),
            repeats: false
        )
        let req = UNNotificationRequest(identifier: RequestID.trialReminder, content: content, trigger: trigger)
        center.add(req)
    }

    func scheduleDailyCues(amHour: Int = 8, pmHour: Int = 21, streak: Int = 14) {
        guard !LaunchConfiguration.isRunningTests else { return }
        registerCategories()
        scheduleRepeating(
            id: RequestID.amCue,
            hour: amHour,
            minute: 0,
            title: "Morning Dewy SPF Prep ☀️",
            body: "3 minutes to lock in hydration & UV protection."
        )
        scheduleRepeating(
            id: RequestID.pmCue,
            hour: pmHour,
            minute: 0,
            title: "PM Retinol & Barrier Sandwich 🌙",
            body: "Dark-mode guided player is ready on your sink."
        )
        scheduleStreakRescue(streak: streak)
    }

    func scheduleStreakRescue(streak: Int) {
        guard !LaunchConfiguration.isRunningTests else { return }
        let content = UNMutableNotificationContent()
        content.title = "Don't sleep in your sunscreen! 🔥"
        content.body = "90m left to save your \(max(1, streak))-day Glow Streak — or equip an Ice Shield."
        content.sound = .default
        content.categoryIdentifier = CategoryID.routineCue

        var comps = DateComponents()
        comps.hour = 22
        comps.minute = 30
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        center.add(UNNotificationRequest(identifier: RequestID.streakRescue, content: content, trigger: trigger))
    }

    func cancelTonightsStreakRescue() {
        center.removePendingNotificationRequests(withIdentifiers: [RequestID.streakRescue])
    }

    private func scheduleRepeating(id: String, hour: Int, minute: Int, title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = CategoryID.routineCue

        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}

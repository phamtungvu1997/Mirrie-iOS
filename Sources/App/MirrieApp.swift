import SwiftData
import SwiftUI

enum UIVerifyScreen: String {
    case onboarding
    case clash
    case paywall
    case dashboard
    case launcher
    case scanner
    case importFlow
    case player
    case timer
    case scorecard
    case vanity
    case streak
    case touchpoints
    case goals
    case sensitivity
    case plan
    case shareGuide
    case insights
    case profile
}

enum LaunchConfiguration {
    static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static var isAnyUIVerifyMode: Bool { uiVerifyScreen != nil }

    static var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil || uiVerifyScreen != nil
    }

    static var uiVerifyScreen: UIVerifyScreen? {
        if arguments.contains("--ui-verify-01-onboarding") || arguments.contains("--ui-verify-onboarding") { return .onboarding }
        if arguments.contains("--ui-verify-clash") { return .clash }
        if arguments.contains("--ui-verify-paywall") { return .paywall }
        if arguments.contains("--ui-verify-02-today-rings") || arguments.contains("--ui-verify-dashboard") || arguments.contains("--ui-verify-today") { return .dashboard }
        if arguments.contains("--ui-verify-launcher") { return .launcher }
        if arguments.contains("--ui-verify-03-camera-clash") || arguments.contains("--ui-verify-scanner") { return .scanner }
        if arguments.contains("--ui-verify-import") { return .importFlow }
        if arguments.contains("--ui-verify-04-dark-player") || arguments.contains("--ui-verify-player") || arguments.contains("--ui-verify-dark-player") { return .player }
        if arguments.contains("--ui-verify-timer") { return .timer }
        if arguments.contains("--ui-verify-05-glow-receipt") || arguments.contains("--ui-verify-scorecard") || arguments.contains("--ui-verify-glow-receipt") { return .scorecard }
        if arguments.contains("--ui-verify-06-vanity-streaks") || arguments.contains("--ui-verify-vanity") { return .vanity }
        if arguments.contains("--ui-verify-streak") { return .streak }
        if arguments.contains("--ui-verify-touchpoints") { return .touchpoints }
        if arguments.contains("--ui-verify-goals") { return .goals }
        if arguments.contains("--ui-verify-sensitivity") { return .sensitivity }
        if arguments.contains("--ui-verify-plan") { return .plan }
        if arguments.contains("--ui-verify-share-guide") { return .shareGuide }
        if arguments.contains("--ui-verify-insights") { return .insights }
        if arguments.contains("--ui-verify-profile") { return .profile }
        return nil
    }

    static var isUIVerifyDashboard: Bool {
        guard let screen = uiVerifyScreen else { return false }
        switch screen {
        case .dashboard, .launcher, .scanner, .importFlow, .player, .timer, .scorecard, .vanity, .streak, .touchpoints, .insights, .profile:
            return true
        case .onboarding, .clash, .paywall, .goals, .sensitivity, .plan, .shareGuide:
            return false
        }
    }

    static var usesInMemoryStore: Bool {
        isRunningTests || uiVerifyScreen != nil || arguments.contains("--in-memory")
    }
}

@main
struct MirrieApp: App {
    @State private var router: AppRouter
    @State private var store = StoreKitManager()
    @State private var growth = GrowthFunnelTracker()
    private let container: ModelContainer

    init() {
        container = MirrieSchema.makeContainer(inMemory: LaunchConfiguration.usesInMemoryStore)
        let initialRouter = AppRouter()
        if LaunchConfiguration.isUIVerifyDashboard {
            DemoRoutines.seedDashboard(in: container.mainContext)
        }
        switch LaunchConfiguration.uiVerifyScreen {
        case .launcher:
            initialRouter.isMagicLauncherPresented = true
        case .scanner:
            initialRouter.isScannerPresented = true
        case .importFlow:
            initialRouter.importPrefill = DemoRoutines.ahaDemoCaption
            initialRouter.isImporterPresented = true
        case .player:
            initialRouter.playNextRequested = true
        case .timer:
            initialRouter.playTimerPreviewRequested = true
        case .scorecard:
            initialRouter.isScorecardPreviewPresented = true
        case .vanity:
            initialRouter.selectedTab = .vanity
        case .insights:
            initialRouter.selectedTab = .insights
        case .profile:
            initialRouter.selectedTab = .profile
        case .streak:
            initialRouter.isStreakVaultPresented = true
        case .touchpoints:
            initialRouter.isTouchpointsPresented = true
        default:
            break
        }
        _router = State(initialValue: initialRouter)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
                .environment(store)
                .environment(growth)
                .tint(MirrieTheme.iris)
                .onOpenURL { url in
                    router.handle(url: url)
                }
                .onAppear {
                    if WidgetIntentCoordinator.consumePendingLaunchAction() == "play-next" {
                        router.selectedTab = .today
                        router.playNextRequested = true
                    }
                }
        }
        .modelContainer(container)
    }
}

/// App-wide navigation state, deep links (mirrie://import, mirrie://share, mirrie://onboarding, mirrie://play-next, mirrie://scan), and overlays.
@MainActor
@Observable
final class AppRouter {
    var importPrefill: String?
    var onboardingPreset: OnboardingPresetPayload?
    var isMagicLauncherPresented = false
    var isImporterPresented = false
    var isScannerPresented = false
    var isDemoPickerPresented = false
    var isPaywallPresented = false
    var isScorecardPreviewPresented = false
    var isStreakVaultPresented = false
    var isTouchpointsPresented = false
    var playNextRequested = false
    var playTimerPreviewRequested = false
    var selectedTab: MainTab = .today

    enum MainTab: Hashable { case today, vanity, insights, profile }

    func handle(url: URL) {
        guard url.scheme?.lowercased() == SharedAppGroupStore.urlScheme else { return }
        switch url.host?.lowercased() {
        case "import":
            if let item = SharedAppGroupStore.parseImportDeepLink(url) {
                SharedAppGroupStore.removePending(id: item.id)
                openImporter(prefill: item.importText)
            } else if let latest = SharedAppGroupStore.pendingImports().last {
                SharedAppGroupStore.removePending(id: latest.id)
                openImporter(prefill: latest.importText)
            } else {
                openImporter(prefill: nil)
            }
        case "share":
            if let payload = RoutineShareCodec.decodeShareURL(url) {
                openImporter(prefill: RoutineShareCodec.captionText(from: payload))
            }
        case "onboarding":
            if let preset = RoutineShareCodec.decodeOnboardingPresetURL(url) {
                onboardingPreset = preset
                if !preset.products.isEmpty {
                    let lines = preset.products.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")
                    openImporter(prefill: "Web Quiz Routine (Harmony \(preset.harmonyScore)%)\n" + lines)
                }
            }
        case "play-next":
            selectedTab = .today
            playNextRequested = true
        case "scan":
            isScannerPresented = true
        default:
            break
        }
    }

    func openImporter(prefill: String?) {
        selectedTab = .today
        importPrefill = prefill
        isMagicLauncherPresented = false
        isImporterPresented = true
    }

    func consumePendingShareImports() {
        if let latest = SharedAppGroupStore.pendingImports().last {
            SharedAppGroupStore.removePending(id: latest.id)
            openImporter(prefill: latest.importText)
        }
    }
}

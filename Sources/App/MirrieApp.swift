import SwiftData
import SwiftUI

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
        case .scanner:
            initialRouter.isScannerPresented = true
        case .player:
            initialRouter.playNextRequested = true
        case .scorecard:
            initialRouter.isScorecardPreviewPresented = true
        case .vanity:
            initialRouter.selectedTab = .vanity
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
                .tint(MirrieTheme.terracotta)
                .onOpenURL { url in
                    router.handle(url: url)
                }
        }
        .modelContainer(container)
    }
}

/// App-wide navigation state, deep links (mirrie://import, mirrie://play-next), hard-paywall gating, and pending imports.
@MainActor
@Observable
final class AppRouter {
    var importPrefill: String?
    var isImporterPresented = false
    var isScannerPresented = false
    var isDemoPickerPresented = false
    var isPaywallPresented = false
    var isScorecardPreviewPresented = false
    var playNextRequested = false
    var selectedTab: MainTab = .today

    enum MainTab: Hashable { case today, vanity }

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
        isImporterPresented = true
    }

    /// Disciplined hard-paywall gating (Jake Castillo playbook): after the 1 free onboarding Aha! scan,
    /// non-Pro users see the paywall before launching additional shelf scans.
    func requestScanner(isPro: Bool, growth: GrowthFunnelTracker) {
        if growth.consumeScanAllowanceIfNeeded(isPro: isPro) {
            isScannerPresented = true
        } else {
            isPaywallPresented = true
        }
    }
}

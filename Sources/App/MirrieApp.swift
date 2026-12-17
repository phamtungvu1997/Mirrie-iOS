import SwiftData
import SwiftUI

@main
struct MirrieApp: App {
    @State private var router = AppRouter()
    @State private var store = StoreKitManager()
    private let container: ModelContainer

    init() {
        container = MirrieSchema.makeContainer(inMemory: LaunchConfiguration.usesInMemoryStore)
        if LaunchConfiguration.isUIVerifyDashboard {
            DemoRoutines.seedDashboard(in: container.mainContext)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
                .environment(store)
                .tint(MirrieTheme.hydration)
                .onOpenURL { url in
                    router.handle(url: url)
                }
        }
        .modelContainer(container)
    }
}

/// App-wide navigation state, deep links (mirrie://import, mirrie://play-next) and pending imports.
@MainActor
@Observable
final class AppRouter {
    var importPrefill: String?
    var isImporterPresented = false
    var isScannerPresented = false
    var isDemoPickerPresented = false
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
}

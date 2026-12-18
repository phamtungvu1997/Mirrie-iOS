import MirrieCore
import SwiftData
import SwiftUI

@main
struct MirrieApp: App {
    @State private var appState = AppState()
    private let modelContainer: ModelContainer
    private let monetizationBridge = LiveMonetizationBridge()

    init() {
        if let container = try? MirrieModelContainer.makeShared() {
            self.modelContainer = container
        } else {
            self.modelContainer = try! MirrieModelContainer.makeShared(inMemory: true)
        }

        let rcKey = Bundle.main.object(forInfoDictionaryKey: "REVENUECAT_IOS_API_KEY") as? String ?? ""
        let swKey = Bundle.main.object(forInfoDictionaryKey: "SUPERWALL_API_KEY") as? String ?? ""
        MonetizationCoordinator.shared.sdkBridge = monetizationBridge
        MonetizationCoordinator.shared.configure(revenueCatAPIKey: rcKey, superwallAPIKey: swKey)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.showOnboarding {
                    OnboardingFlowView(appState: appState)
                } else {
                    RootShellView(appState: appState)
                }
            }
            .modelContainer(modelContainer)
            .preferredColorScheme(.dark)
            .onAppear {
                appState.seedDemoDataIfNeeded(in: modelContainer.mainContext)
            }
            .onOpenURL { url in
                Task {
                    if await MonetizationCoordinator.shared.handleDeepLink(url) {
                        appState.showOnboarding = false
                    }
                }
            }
        }
    }
}

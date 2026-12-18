import MirrieCore
import SwiftUI

struct RootShellView: View {
    @Bindable var appState: AppState
    @Namespace private var tabNamespace

    var body: some View {
        VelvetStudioScreen(
            warmth: appState.selectedTimeSlot == .am ? 0.16 : 0.11,
            animateDrift: !appState.isUIVerifyMode
        ) {
            ZStack(alignment: .bottom) {
                Group {
                    switch appState.selectedTab {
                    case .routine:
                        RoutineTabView(appState: appState)
                    case .importHub:
                        ImportTabView(appState: appState)
                    case .vanity:
                        VanityTabView(appState: appState)
                    case .rhythm:
                        RhythmTabView(appState: appState)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                floatingGlazeTabBar
                    .padding(.horizontal, 18)
                    .padding(.bottom, 10)
            }
        }
    }

    private var floatingGlazeTabBar: some View {
        FrostedIridescentCard(cornerRadius: 30, padding: 8) {
            HStack(spacing: 4) {
                ForEach(MirrieTab.allCases) { tab in
                    let isSelected = appState.selectedTab == tab
                    Button {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                            appState.selectedTab = tab
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: tab.symbolName)
                                .font(.system(size: 14, weight: .semibold))
                            if isSelected {
                                Text(tab.rawValue)
                                    .font(PeachGlazeTypography.controlLabel(13, weight: .semibold))
                                    .lineLimit(1)
                            }
                        }
                        .foregroundStyle(isSelected ? PeachGlazePalette.darkAubergine : PeachGlazePalette.plumSecondaryInk)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .padding(.horizontal, isSelected ? 12 : 6)
                        .background {
                            if isSelected {
                                SubsurfaceGlazeSurface(cornerRadius: 22, isPressed: false)
                                    .matchedGeometryEffect(id: "ActiveGlazePill", in: tabNamespace)
                                    .overlay(
                                        Capsule()
                                            .strokeBorder(PeachGlazePalette.softSpecularRose.opacity(0.85), lineWidth: 1.0)
                                    )
                            }
                        }
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

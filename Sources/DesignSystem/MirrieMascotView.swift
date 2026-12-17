import SwiftUI

/// Bridges MirrieMascotView to the sculptural iridescent LuminousPearlView liquid-glass companion
/// across Onboarding, Dashboard HUD, Guided Player, Breathing Timer, Victory, and Touchpoints.
struct MirrieMascotView: View {
    enum Mood {
        case happy
        case peeking
        case cheering
        case towelChill
        case celebrating
        case dramaticGuilt
    }

    var mood: Mood = .happy
    var size: CGFloat = 64

    var body: some View {
        LuminousPearlView(mode: pearlMode, size: size)
    }

    private var pearlMode: LuminousPearlView.StateMode {
        switch mood {
        case .happy: return .calm
        case .peeking: return .peeking
        case .cheering: return .scanning
        case .towelChill: return .breathing
        case .celebrating: return .celebrating
        case .dramaticGuilt: return .urgentAmber
        }
    }
}

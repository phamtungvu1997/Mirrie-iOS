import AVFoundation
import SwiftUI
import UIKit

/// Serene soft-halo diffused pill CTA button & clean tactile button system.
struct Tactile3DButtonStyle: ButtonStyle {
    enum Variant {
        case primary
        case matcha
        case rose
        case secondary
        case darkGlass
        case custom(fill: Color, lip: Color, foreground: Color)
        static let sorbetRose: Variant = .rose
        static let frost: Variant = .primary
        static let flame: Variant = .rose
        static let gold: Variant = .primary

        var fillStyle: AnyShapeStyle {
            switch self {
            case .primary, .matcha:
                return AnyShapeStyle(MirrieTheme.iris)
            case .rose:
                return AnyShapeStyle(MirrieTheme.roseBlush)
            case .secondary:
                return AnyShapeStyle(MirrieTheme.cardSurface)
            case .darkGlass:
                return AnyShapeStyle(MirrieTheme.ink)
            case .custom(let fill, _, _):
                return AnyShapeStyle(fill)
            }
        }

        var foreground: Color {
            switch self {
            case .primary, .matcha, .rose, .darkGlass:
                return .white
            case .secondary:
                return MirrieTheme.ink
            case .custom(_, _, let fg):
                return fg
            }
        }

        var shadowColor: Color {
            switch self {
            case .primary, .matcha:
                return MirrieTheme.iris.opacity(0.35)
            case .rose:
                return MirrieTheme.roseBlush.opacity(0.32)
            case .secondary:
                return Color.black.opacity(0.05)
            case .darkGlass:
                return Color.black.opacity(0.16)
            case .custom(let fill, _, _):
                return fill.opacity(0.20)
            }
        }

        var isLightNeutral: Bool {
            if case .secondary = self { return true }
            return false
        }
    }

    var variant: Variant = .primary
    var cornerRadius: CGFloat = 28
    var minHeight: CGFloat = 56
    var lipDepth: CGFloat = 0

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(.system(size: 17, weight: .medium, design: .default))
            .foregroundStyle(variant.foreground)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .padding(.horizontal, 20)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(variant.fillStyle)
                    .overlay {
                        if variant.isLightNeutral {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
                        }
                    }
                    .shadow(
                        color: variant.shadowColor,
                        radius: pressed ? 6 : 14,
                        y: pressed ? 2 : 4
                    )
            }
            .scaleEffect(pressed ? 0.975 : 1.0)
            .animation(MirrieTheme.Motion.snappy, value: pressed)
            .onChange(of: pressed) { _, isDown in
                if isDown { SoundAndHapticsEngine.shared.tap(.pop) }
            }
    }
}

/// Clean subtle pill button for secondary actions and segmented chips.
struct Tactile3DPillButtonStyle: ButtonStyle {
    var fill: Color = MirrieTheme.cardSurface
    var lip: Color = .clear
    var border: Color = Color.black.opacity(0.06)
    var foreground: Color = MirrieTheme.ink
    var lipDepth: CGFloat = 0

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .foregroundStyle(foreground)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background {
                Capsule(style: .continuous)
                    .fill(fill)
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(border, lineWidth: 0.75)
                    }
                    .shadow(color: Color.black.opacity(0.04), radius: pressed ? 2 : 8, y: pressed ? 1 : 3)
            }
            .scaleEffect(pressed ? 0.97 : 1.0)
            .animation(MirrieTheme.Motion.snappy, value: pressed)
    }
}

/// Clean circular icon button (back, close, gift/streak).
struct Tactile3DCircleButton: View {
    let systemImage: String
    var size: CGFloat = 42
    var fill: Color = MirrieTheme.cardSurface
    var lip: Color = .clear
    var border: Color = Color.black.opacity(0.05)
    var foreground: Color = MirrieTheme.ink
    let action: () -> Void

    var body: some View {
        Button {
            SoundAndHapticsEngine.shared.tap(.pop)
            action()
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: size * 0.40, weight: .medium))
                .foregroundStyle(foreground)
                .frame(width: size, height: size)
                .background {
                    Circle()
                        .fill(fill)
                        .overlay {
                            Circle().strokeBorder(border, lineWidth: 0.75)
                        }
                        .shadow(color: Color.black.opacity(0.05), radius: 10, y: 3)
                }
        }
        .buttonStyle(.plain)
    }
}

/// Pure-white serene card with ultra-subtle hairline border and soft shadow.
struct Tactile3DCard<Content: View>: View {
    var cornerRadius: CGFloat = MirrieTheme.cardCorner
    var padding: CGFloat = 18
    var fill: Color = MirrieTheme.cardSurface
    var border: Color = Color.black.opacity(0.04)
    var showLip: Bool = false
    @ViewBuilder let content: () -> Content

    init(
        cornerRadius: CGFloat = MirrieTheme.cardCorner,
        padding: CGFloat = 18,
        fill: Color = MirrieTheme.cardSurface,
        border: Color = Color.black.opacity(0.04),
        showLip: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.fill = fill
        self.border = border
        self.showLip = showLip
        self.content = content
    }

    init(
        cornerRadius: CGFloat = MirrieTheme.cardCorner,
        padding: CGFloat = 18,
        fill: Color = MirrieTheme.cardSurface,
        borderColor: Color,
        showLip: Bool = false,
        lipColor: Color = .clear,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.fill = fill
        self.border = borderColor
        self.showLip = showLip
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(border, lineWidth: 0.75)
                    }
                    .shadow(color: MirrieTheme.cardShadow, radius: 14, y: 4)
            }
    }
}

/// Minimal calm horizontal progress bar for onboarding steps.
struct ShimmerProgressBar: View {
    let progress: Double
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            let clamped = max(0.06, min(1.0, progress))
            let width = geo.size.width * clamped
            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.06))
                Capsule(style: .continuous)
                    .fill(MirrieTheme.iris)
                    .frame(width: width)
                    .animation(MirrieTheme.Motion.editorial, value: progress)
            }
        }
        .frame(height: height)
    }
}

/// Tactile "Slide to commit" pill with smooth spring drag physics and haptic detent.
struct SlideToCommitPill: View {
    var title: String = "Slide to commit"
    var completedTitle: String = "Committed"
    @Binding var isCommitted: Bool
    var onCommit: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var hasTriggeredMidHaptic = false

    private let pillHeight: CGFloat = 62
    private let knobSize: CGFloat = 52
    private let inset: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            let maxDrag = max(1, geo.size.width - knobSize - inset * 2)
            let currentOffset = isCommitted ? maxDrag : dragOffset
            let fraction = min(1, max(0, currentOffset / maxDrag))

            ZStack(alignment: .leading) {
                // Soft mist track
                Capsule(style: .continuous)
                    .fill(MirrieTheme.irisTint)
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(MirrieTheme.iris.opacity(0.16), lineWidth: 1)
                    }

                // Progressive iris fill trail
                Capsule(style: .continuous)
                    .fill(MirrieTheme.iris)
                    .frame(width: knobSize + inset * 2 + currentOffset)

                // Label
                HStack {
                    Spacer()
                    Text(isCommitted ? completedTitle : title)
                        .font(.system(size: 16, weight: .medium, design: .default))
                        .foregroundStyle(isCommitted ? Color.white : MirrieTheme.iris.opacity(max(0.25, 1.0 - fraction * 1.1)))
                    Spacer()
                }
                .allowsHitTesting(false)

                // Sliding pure-white handle
                Circle()
                    .fill(Color.white)
                    .frame(width: knobSize, height: knobSize)
                    .overlay {
                        Image(systemName: isCommitted ? "checkmark" : "arrow.right")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(MirrieTheme.iris)
                    }
                    .shadow(color: MirrieTheme.iris.opacity(0.24), radius: 8, y: 3)
                    .offset(x: inset + currentOffset)
                    .gesture(
                        DragGesture(minimumDistance: 2)
                            .onChanged { value in
                                guard !isCommitted else { return }
                                let clamped = min(maxDrag, max(0, value.translation.width))
                                dragOffset = clamped
                                if clamped > maxDrag * 0.5 && !hasTriggeredMidHaptic {
                                    hasTriggeredMidHaptic = true
                                    SoundAndHapticsEngine.shared.tap(.tick)
                                }
                            }
                            .onEnded { value in
                                guard !isCommitted else { return }
                                let clamped = min(maxDrag, max(0, value.translation.width))
                                if clamped >= maxDrag * 0.72 {
                                    withAnimation(MirrieTheme.Motion.bouncy) {
                                        dragOffset = maxDrag
                                        isCommitted = true
                                    }
                                    SoundAndHapticsEngine.shared.tap(.complete)
                                    onCommit()
                                } else {
                                    hasTriggeredMidHaptic = false
                                    withAnimation(MirrieTheme.Motion.snappy) {
                                        dragOffset = 0
                                    }
                                }
                            }
                    )
            }
            .contentShape(Capsule())
            .onTapGesture {
                guard !isCommitted else { return }
                withAnimation(MirrieTheme.Motion.bouncy) {
                    dragOffset = maxDrag
                    isCommitted = true
                }
                SoundAndHapticsEngine.shared.tap(.complete)
                onCommit()
            }
        }
        .frame(height: pillHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

/// Subtle pastel confetti burst when completing a daily plan or routine.
struct CelebrationConfettiView: View {
    let trigger: Int
    @State private var animate = false

    private struct Piece: Identifiable {
        let id: Int
        let angle: Double
        let distance: CGFloat
        let size: CGFloat
        let color: Color
        let isCircle: Bool
    }

    private let pieces: [Piece] = {
        let colors: [Color] = [
            MirrieTheme.iris,
            MirrieTheme.roseBlush,
            MirrieTheme.sageFit,
            MirrieTheme.warmSunlight,
            MirrieTheme.irisLight
        ]
        return (0..<24).map { idx in
            let angle = (Double(idx) / 24.0) * Double.pi * 2.0 + (idx.isMultiple(of: 2) ? 0.12 : -0.10)
            let dist = CGFloat(68 + (idx * 17) % 86)
            let sz = CGFloat(6 + (idx % 4) * 2)
            return Piece(id: idx, angle: angle, distance: dist, size: sz, color: colors[idx % colors.count], isCircle: idx.isMultiple(of: 3))
        }
    }()

    var body: some View {
        ZStack {
            if trigger > 0 {
                ForEach(pieces) { p in
                    Group {
                        if p.isCircle {
                            Circle().fill(p.color)
                        } else {
                            RoundedRectangle(cornerRadius: 2, style: .continuous).fill(p.color)
                        }
                    }
                    .frame(width: p.size, height: p.isCircle ? p.size : p.size * 1.6)
                    .offset(
                        x: animate ? cos(p.angle) * p.distance : 0,
                        y: animate ? sin(p.angle) * p.distance - 18 : 0
                    )
                    .rotationEffect(.degrees(animate ? Double(p.id * 35) : 0))
                    .opacity(animate ? 0 : 0.92)
                    .scaleEffect(animate ? 0.7 : 1.0)
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, newVal in
            guard newVal > 0 else { return }
            animate = false
            withAnimation(.easeOut(duration: 0.95)) {
                animate = true
            }
        }
    }
}

/// Looping silent AVPlayer video card for Resources/mirrie-onboarding-ritual.mp4
/// with a serene animated fallback if the video asset is unavailable.
struct LoopingRitualVideoCard: View {
    var resourceName: String = "mirrie-onboarding-ritual"
    var resourceExtension: String = "mp4"
    var cornerRadius: CGFloat = 26

    private var videoURL: URL? {
        Bundle.main.url(forResource: resourceName, withExtension: resourceExtension)
    }

    var body: some View {
        ZStack {
            if let url = videoURL {
                LoopingAVPlayerLayerView(url: url)
            } else {
                fallbackCanvas
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private var fallbackCanvas: some View {
        LinearGradient(
            colors: [MirrieTheme.sunriseCream, MirrieTheme.eveningBlush, MirrieTheme.mistLavender],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct LoopingAVPlayerLayerView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.configure(with: url)
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {}

    final class PlayerContainerView: UIView {
        private var playerLooper: AVPlayerLooper?
        private var queuePlayer: AVQueuePlayer?
        private let playerLayer = AVPlayerLayer()

        override init(frame: CGRect) {
            super.init(frame: frame)
            backgroundColor = .clear
            playerLayer.videoGravity = .resizeAspectFill
            layer.addSublayer(playerLayer)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        func configure(with url: URL) {
            let item = AVPlayerItem(url: url)
            let player = AVQueuePlayer(playerItem: item)
            player.isMuted = true
            player.actionAtItemEnd = .none
            let looper = AVPlayerLooper(player: player, templateItem: item)
            self.queuePlayer = player
            self.playerLooper = looper
            playerLayer.player = player
            player.play()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            playerLayer.frame = bounds
        }
    }
}

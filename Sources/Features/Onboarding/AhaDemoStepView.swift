import SwiftUI

/// Step 5: Filmable 2-Second "Aha!" Magic Moment (Cal AI playbook).
/// Scans a viral TikTok PM routine -> sweeping laser + corner-lock brackets -> instant 0-100 Harmony Score ->
/// unmistakable crimson "Retinol + AHA Conflict Caught" callout -> 3 Beauty Rings spring-fill -> +25 Glow XP.
struct AhaDemoStepView: View {
    let onContinue: (RoutineAnalysis) -> Void

    @State private var phase: Phase = .ready
    @State private var scanY: CGFloat = 0
    @State private var locked = false
    @State private var analysis: RoutineAnalysis?
    @State private var appeared = false

    enum Phase { case ready, scanning, revealed }

    private let demo = DemoRoutines.skinCycling

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("THE 2-SECOND MIRRIE CHECK")
                        .font(.mirrie(11, weight: .black))
                        .tracking(1.1)
                        .foregroundStyle(MirrieTheme.terracotta)
                        .staggeredEntrance(index: 0, appeared: appeared)

                    HStack(alignment: .center, spacing: 14) {
                        MirrieMascotView(
                            mood: phase == .scanning ? .scanningLaser : (phase == .revealed ? .celebratingJump : .idle),
                            size: 70
                        )
                        .frame(width: 74, height: 80)
                        MascotSpeechBubble(text: mascotCopy)
                    }
                    .staggeredEntrance(index: 1, appeared: appeared)

                    if phase != .revealed {
                        SocialPostCard(
                            handle: demo.handle,
                            platform: demo.platform,
                            title: demo.title,
                            caption: demo.caption,
                            scanning: phase == .scanning,
                            locked: locked,
                            scanY: scanY
                        )
                        .staggeredEntrance(index: 2, appeared: appeared)
                    }

                    if phase == .revealed, let analysis {
                        revealedCard(analysis)
                            .transition(.scale(scale: 0.94).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 10) {
                switch phase {
                case .ready:
                    Button {
                        runScan()
                    } label: {
                        Label("Scan This Viral Routine", systemImage: "viewfinder")
                    }
                    .buttonStyle(.tactile(MirrieTheme.terracotta, sound: .lockOn))
                    .accessibilityIdentifier("onboarding.aha.scanButton")
                case .scanning:
                    Button("Checking 22 clash rules…") {}
                        .buttonStyle(.tactile(MirrieTheme.terracotta.opacity(0.65)))
                        .disabled(true)
                case .revealed:
                    Button {
                        if let analysis { onContinue(analysis) }
                    } label: {
                        Label("Claim +25 Glow XP & Continue", systemImage: "sparkles")
                    }
                    .buttonStyle(.tactile(MirrieTheme.actives, sound: .complete))
                    .accessibilityIdentifier("onboarding.aha.continueButton")
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .onAppear { appeared = true }
    }

    private var mascotCopy: String {
        switch phase {
        case .ready:
            return "Watch how Mirrie checks a viral TikTok routine in 2 seconds flat."
        case .scanning:
            return "Locking onto ingredients, timers and active-layer clashes…"
        case .revealed:
            return "Caught it! Retinol + Glycolic on the same night wrecks your barrier."
        }
    }

    private func runScan() {
        phase = .scanning
        SoundAndHapticsEngine.shared.lockOn()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { locked = true }
        withAnimation(.easeInOut(duration: 0.85).repeatCount(2, autoreverses: true)) {
            scanY = 1
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1650))
            let result = DemoRoutines.analysis(for: demo)
            SoundAndHapticsEngine.shared.celebrate()
            withAnimation(MirrieTheme.Motion.bouncy) {
                analysis = result
                phase = .revealed
            }
        }
    }

    @ViewBuilder
    private func revealedCard(_ analysis: RoutineAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                MirriePill(systemImage: "sparkles", text: "+\(analysis.glowXP) Glow XP", tint: MirrieTheme.gold)
                Spacer()
                if !analysis.conflicts.isEmpty {
                    MirriePill(systemImage: "exclamationmark.triangle.fill", text: "\(analysis.conflicts.count) Clash Caught", tint: MirrieTheme.danger)
                }
            }

            BeautyRingsCard(
                score: analysis.harmonyScore,
                rings: analysis.rings,
                subtitle: "4 steps parsed · 1 red-flag clash caught before it touched your skin."
            )

            ForEach(analysis.conflicts) { conflict in
                ConflictCard(conflict: conflict)
            }
        }
    }
}

struct SocialPostCard: View {
    let handle: String
    let platform: SourcePlatform
    let title: String
    let caption: String
    let scanning: Bool
    let locked: Bool
    let scanY: CGFloat

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: platform.symbol)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(MirrieTheme.ink))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(handle)
                            .font(.mirrie(15, weight: .heavy))
                            .foregroundStyle(MirrieTheme.ink)
                        Text("\(platform.title) · 2.4M views")
                            .font(.mirrie(12, weight: .semibold))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    Spacer()
                    Text("VIRAL")
                        .font(.mirrie(10, weight: .black))
                        .tracking(0.8)
                        .foregroundStyle(MirrieTheme.terracotta)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(MirrieTheme.terracotta.opacity(0.14)))
                }

                Text(title)
                    .font(.mirrie(19, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)

                Text(caption)
                    .font(.mirrie(14, weight: .medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .mirrieCard(padding: 18)

            if scanning {
                GeometryReader { geo in
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: MirrieTheme.cardCorner, style: .continuous)
                            .strokeBorder(MirrieTheme.terracotta, lineWidth: 3)
                            .scaleEffect(locked ? 1.0 : 1.03)
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [MirrieTheme.terracotta.opacity(0), MirrieTheme.barrier, MirrieTheme.terracotta.opacity(0)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(height: 4)
                            .shadow(color: MirrieTheme.barrier, radius: 10)
                            .offset(y: 16 + scanY * max(0, geo.size.height - 32))
                    }
                }
                .allowsHitTesting(false)
            }
        }
    }
}

struct ConflictCard: View {
    let conflict: RoutineConflict

    private var tint: Color {
        switch conflict.severity {
        case .high: return MirrieTheme.danger
        case .caution: return MirrieTheme.flame
        case .info: return MirrieTheme.hydration
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: conflict.severity == .high ? "exclamationmark.triangle.fill" : "info.circle.fill")
                Text(conflict.severity == .high ? "CONFLICT CAUGHT" : conflict.severity.label.uppercased())
                    .font(.mirrie(11, weight: .black))
                    .tracking(0.8)
                Spacer()
                ForEach(conflict.involved, id: \.self) { family in
                    Text(family.displayName)
                        .font(.mirrie(11, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(tint.opacity(0.14)))
                }
            }
            .foregroundStyle(tint)

            Text(conflict.title)
                .font(.mirrie(18, weight: .heavy))
                .foregroundStyle(MirrieTheme.ink)

            Text(conflict.explanation)
                .font(.mirrie(14, weight: .medium))
                .foregroundStyle(MirrieTheme.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "wand.and.stars")
                    .foregroundStyle(MirrieTheme.actives)
                Text(conflict.fix)
                    .font(.mirrie(14, weight: .bold))
                    .foregroundStyle(MirrieTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(MirrieTheme.actives.opacity(0.10)))
        }
        .padding(15)
        .background(RoundedRectangle(cornerRadius: MirrieTheme.cardCorner, style: .continuous).fill(MirrieTheme.surface))
        .overlay(RoundedRectangle(cornerRadius: MirrieTheme.cardCorner, style: .continuous).strokeBorder(tint.opacity(0.65), lineWidth: MirrieTheme.borderWidth))
    }
}

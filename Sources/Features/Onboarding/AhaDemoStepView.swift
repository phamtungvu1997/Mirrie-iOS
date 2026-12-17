import SwiftUI

/// Step 5: interactive "Aha!" moment — scan a viral routine, watch the laser, catch the clash, earn XP.
struct AhaDemoStepView: View {
    @Bindable var model: OnboardingModel
    @State private var phase: Phase = .intro
    @State private var laserDown = false
    @State private var xpPop = false

    enum Phase { case intro, scanning, result }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    switch phase {
                    case .intro, .scanning:
                        SocialPostCard(caption: DemoRoutines.ahaDemoCaption, handle: "@glow.with.jen", platform: .tiktok)
                            .overlay { if phase == .scanning { scanOverlay } }
                            .clipShape(RoundedRectangle(cornerRadius: MirrieTheme.cardCorner, style: .continuous))
                    case .result:
                        if let analysis = model.ahaAnalysis { resultView(analysis) }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            footer
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            MirrieMascotView(mood: phase == .scanning ? .scanningLaser : (phase == .result ? .celebratingJump : .idle), size: 64)
                .frame(width: 72, height: 80)
            VStack(alignment: .leading, spacing: 4) {
                Text(phase == .result ? "Clash caught!" : "Try the magic")
                    .font(.mirrie(26, weight: .heavy))
                    .foregroundStyle(MirrieTheme.ink)
                Text(phase == .result ? "Mirrie found a combo that would irritate your skin." : "Here's a viral PM routine. Let Mirrie check it.")
                    .font(.mirrie(15, weight: .medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
        }
    }

    private var scanOverlay: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                Color.black.opacity(0.08)
                LinearGradient(colors: [MirrieTheme.hydration.opacity(0), MirrieTheme.hydration.opacity(0.35)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 70)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(MirrieTheme.hydration).frame(height: 3)
                            .shadow(color: MirrieTheme.hydration, radius: 8)
                    }
                    .offset(y: laserDown ? geo.size.height - 70 : -10)
                ViewfinderBrackets(locked: false)
                    .padding(10)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { laserDown = true }
        }
    }

    @ViewBuilder
    private func resultView(_ analysis: RoutineAnalysis) -> some View {
        HStack(spacing: 16) {
            HarmonyScoreRing(score: analysis.harmonyScore, size: 110, lineWidth: 11)
            VStack(alignment: .leading, spacing: 8) {
                Text("\(analysis.steps.count) steps imported")
                    .font(.mirrie(18, weight: .heavy))
                Text("\(analysis.conflicts.count) clash caught")
                    .font(.mirrie(15, weight: .bold))
                    .foregroundStyle(MirrieTheme.danger)
                MirriePill(systemImage: "bolt.fill", text: "+\(analysis.glowXP) Glow XP", tint: MirrieTheme.gold)
                    .scaleEffect(xpPop ? 1 : 0.4)
                    .opacity(xpPop ? 1 : 0)
            }
            Spacer(minLength: 0)
        }
        .mirrieCard()

        ForEach(analysis.conflicts) { conflict in
            ConflictCard(conflict: conflict)
        }

        VStack(alignment: .leading, spacing: 10) {
            ForEach(analysis.steps) { step in
                HStack(spacing: 12) {
                    Text("\(step.order)")
                        .tabularRounded(15)
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(step.ingredients.contains(.retinoid) || step.ingredients.contains(.aha) ? MirrieTheme.danger : MirrieTheme.hydration))
                    Text(step.title)
                        .font(.mirrie(16, weight: .bold))
                    Spacer()
                    if step.waitSeconds > 0 {
                        Label("\(step.waitSeconds)s", systemImage: "timer")
                            .font(.mirrie(13, weight: .bold))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                }
            }
        }
        .mirrieCard()
    }

    @ViewBuilder
    private var footer: some View {
        switch phase {
        case .intro:
            Button {
                startScan()
            } label: {
                Label("Scan this routine", systemImage: "sparkles")
            }
            .buttonStyle(.tactile(MirrieTheme.hydration, sound: .lockOn))
        case .scanning:
            Button {} label: {
                Text("Checking 22 clash rules…")
            }
            .buttonStyle(.tactile(MirrieTheme.hydration))
            .disabled(true)
        case .result:
            Button("Continue") { model.advance() }
                .buttonStyle(.tactile(MirrieTheme.actives))
        }
    }

    private func startScan() {
        SoundAndHapticsEngine.shared.lockOn()
        withAnimation(.easeInOut(duration: 0.25)) { phase = .scanning }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            model.ahaAnalysis = SmartRoutineAnalyzer().analyze(text: DemoRoutines.ahaDemoCaption, platform: .tiktok)
            SoundAndHapticsEngine.shared.notify(.warning)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { phase = .result }
            try? await Task.sleep(for: .milliseconds(450))
            SoundAndHapticsEngine.shared.celebrate()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) { xpPop = true }
        }
    }
}

/// Generic short-video post mock (no third-party logos).
struct SocialPostCard: View {
    let caption: String
    let handle: String
    let platform: SocialPlatform

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(colors: [Color(hex: 0x2B1B3D), Color(hex: 0x6A3F7A), Color(hex: 0xFF8FA8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(height: 170)
                Image(systemName: "play.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                HStack(spacing: 8) {
                    Circle().fill(MirrieTheme.barrier).frame(width: 28, height: 28)
                        .overlay(Text(String(handle.dropFirst().prefix(1)).uppercased()).font(.mirrie(13, weight: .heavy)).foregroundStyle(.white))
                    Text(handle).font(.mirrie(14, weight: .bold)).foregroundStyle(.white)
                    Spacer()
                    Label(platform.displayName, systemImage: platform.symbol)
                        .font(.mirrie(12, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Capsule().fill(.black.opacity(0.35)))
                }
                .padding(12)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            Text(caption)
                .font(.mirrie(15, weight: .medium))
                .foregroundStyle(MirrieTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                Label("248K", systemImage: "heart.fill").foregroundStyle(MirrieTheme.barrier)
                Label("3.1K", systemImage: "bubble.right.fill")
                Label("Share", systemImage: "arrowshape.turn.up.right.fill")
            }
            .font(.mirrie(13, weight: .bold))
            .foregroundStyle(MirrieTheme.inkSecondary)
        }
        .mirrieCard(padding: 14)
    }
}

struct ConflictCard: View {
    let conflict: RoutineConflict

    private var tint: Color {
        switch conflict.severity {
        case .high: return MirrieTheme.danger
        case .caution: return MirrieTheme.flame
        case .info: return MirrieTheme.frost
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: conflict.severity == .high ? "exclamationmark.triangle.fill" : "info.circle.fill")
                Text(conflict.severity.label.uppercased())
                    .font(.mirrie(12, weight: .black))
                Spacer()
                ForEach(conflict.involved, id: \.self) { family in
                    Text(family.displayName)
                        .font(.mirrie(11, weight: .bold))
                        .padding(.horizontal, 7).padding(.vertical, 3)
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
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(MirrieTheme.actives.opacity(0.1)))
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: MirrieTheme.cardCorner, style: .continuous).fill(MirrieTheme.surface))
        .overlay(RoundedRectangle(cornerRadius: MirrieTheme.cardCorner, style: .continuous).strokeBorder(tint.opacity(0.6), lineWidth: MirrieTheme.borderWidth))
    }
}

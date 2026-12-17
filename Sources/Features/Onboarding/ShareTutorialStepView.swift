import SwiftUI

/// Step 6: ReciMe-inspired 1-tap Share Sheet viral loop tutorial — styled in Mirrie's warm editorial palette.
struct ShareTutorialStepView: View {
    let onContinue: () -> Void
    @State private var pulse = false
    @State private var importedVisible = false
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("1-TAP SOCIAL IMPORT")
                        .font(.mirrie(11, weight: .black))
                        .tracking(1.1)
                        .foregroundStyle(MirrieTheme.terracotta)
                        .staggeredEntrance(index: 0, appeared: appeared)

                    Text("Save any routine in 1 tap")
                        .font(.mirrie(29, weight: .heavy))
                        .tracking(-0.4)
                        .foregroundStyle(MirrieTheme.ink)
                        .staggeredEntrance(index: 1, appeared: appeared)

                    Text("Watching a routine on TikTok, Reels, or Shorts? Tap Share → Mirrie. We extract every step, timer, and restock item.")
                        .font(.mirrie(15, weight: .medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .staggeredEntrance(index: 2, appeared: appeared)

                    phoneMock
                        .frame(maxWidth: .infinity)
                        .staggeredEntrance(index: 3, appeared: appeared)

                    VStack(alignment: .leading, spacing: 14) {
                        TutorialRow(number: 1, text: "Tap Share on any beauty video")
                        TutorialRow(number: 2, text: "Choose Mirrie in the iOS Share Sheet")
                        TutorialRow(number: 3, text: "Get a clash-checked routine + restock list")
                    }
                    .mirrieCard()
                    .staggeredEntrance(index: 4, appeared: appeared)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            Button("Got it — keep going") { onContinue() }
                .buttonStyle(.tactile(MirrieTheme.actives, sound: .select))
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
        }
        .onAppear {
            appeared = true
            withAnimation(.easeInOut(duration: 0.85).repeatForever(autoreverses: true)) { pulse = true }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(1100))
                SoundAndHapticsEngine.shared.impact(.light)
                withAnimation(MirrieTheme.Motion.bouncy) { importedVisible = true }
            }
        }
    }

    private var phoneMock: some View {
        VStack(spacing: 0) {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0x26211F), Color(hex: 0x4A342E)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                VStack(spacing: 6) {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white.opacity(0.9))
                    Text("my 5-step glass skin PM routine")
                        .font(.mirrie(13, weight: .bold))
                        .foregroundStyle(.white.opacity(0.92))
                }
                if importedVisible {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(MirrieTheme.actives)
                        Text("Imported · 5 steps · 1 clash fixed")
                            .font(.mirrie(12, weight: .heavy))
                            .foregroundStyle(MirrieTheme.ink)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(MirrieTheme.surface))
                    .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .frame(height: 164)

            VStack(alignment: .leading, spacing: 10) {
                Text("Share to")
                    .font(.mirrie(12, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                HStack(spacing: 14) {
                    ShareTarget(symbol: "message.fill", title: "Messages", tint: MirrieTheme.actives)
                    ShareTarget(symbol: "doc.on.doc.fill", title: "Copy", tint: MirrieTheme.inkSecondary)
                    ShareTarget(symbol: "drop.fill", title: "Mirrie", tint: MirrieTheme.terracotta, highlighted: true, pulse: pulse)
                    ShareTarget(symbol: "note.text", title: "Notes", tint: MirrieTheme.gold)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(MirrieTheme.surface)
        }
        .frame(width: 280)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(MirrieTheme.ink.opacity(0.85), lineWidth: 5))
    }
}

private struct ShareTarget: View {
    let symbol: String
    let title: String
    let tint: Color
    var highlighted = false
    var pulse = false

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(highlighted ? AnyShapeStyle(MirrieTheme.editorialWarmGradient) : AnyShapeStyle(tint))
                    .frame(width: 50, height: 50)
                Image(systemName: symbol).font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
            }
            .overlay {
                if highlighted {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(MirrieTheme.terracotta, lineWidth: 3)
                        .frame(width: 60, height: 60)
                        .scaleEffect(pulse ? 1.12 : 0.96)
                        .opacity(pulse ? 0.35 : 1)
                }
            }
            Text(title)
                .font(.mirrie(11, weight: highlighted ? .heavy : .semibold))
                .foregroundStyle(highlighted ? MirrieTheme.terracotta : MirrieTheme.inkSecondary)
        }
    }
}

struct TutorialRow: View {
    let number: Int
    let text: String
    var body: some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .tabularRounded(14)
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(MirrieTheme.terracotta))
            Text(text)
                .font(.mirrie(15, weight: .bold))
                .foregroundStyle(MirrieTheme.ink)
        }
    }
}

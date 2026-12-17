import SwiftUI

/// Step 6: ReciMe-style "Import from the Share Sheet" tutorial card.
struct ShareTutorialStepView: View {
    let onContinue: () -> Void
    @State private var pulse = false
    @State private var importedVisible = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Import any routine in 1 tap")
                        .font(.mirrie(28, weight: .heavy))
                        .foregroundStyle(MirrieTheme.ink)
                    Text("Watching a routine on TikTok, Reels or Shorts? Hit Share → Mirrie. We turn it into steps, timers and a shopping list.")
                        .font(.mirrie(16, weight: .medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    phoneMock
                        .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 12) {
                        TutorialRow(number: 1, text: "Tap Share on any beauty video")
                        TutorialRow(number: 2, text: "Choose Mirrie in the share sheet")
                        TutorialRow(number: 3, text: "Get a clash-checked routine + restock list")
                    }
                    .mirrieCard()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            Button("Got it!") { onContinue() }
                .buttonStyle(.tactile(MirrieTheme.actives))
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { pulse = true }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1.4))
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { importedVisible = true }
            }
        }
    }

    private var phoneMock: some View {
        VStack(spacing: 0) {
            ZStack {
                LinearGradient(colors: [Color(hex: 0x1D2B4F), Color(hex: 0x7A4FA0)], startPoint: .top, endPoint: .bottom)
                VStack(spacing: 6) {
                    Image(systemName: "play.circle.fill").font(.system(size: 40)).foregroundStyle(.white.opacity(0.85))
                    Text("my 5-step glow routine").font(.mirrie(13, weight: .bold)).foregroundStyle(.white.opacity(0.9))
                }
                if importedVisible {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(MirrieTheme.actives)
                        Text("Routine imported · 5 steps · 1 clash")
                            .font(.mirrie(13, weight: .heavy))
                            .foregroundStyle(MirrieTheme.ink)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Capsule().fill(MirrieTheme.surface))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .frame(height: 170)

            VStack(alignment: .leading, spacing: 10) {
                Text("Share to")
                    .font(.mirrie(12, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                HStack(spacing: 14) {
                    ShareTarget(symbol: "message.fill", title: "Messages", tint: Color(hex: 0x34C759))
                    ShareTarget(symbol: "doc.on.doc.fill", title: "Copy", tint: Color(hex: 0x8E8E93))
                    ShareTarget(symbol: "drop.fill", title: "Mirrie", tint: MirrieTheme.hydration, highlighted: true, pulse: pulse)
                    ShareTarget(symbol: "note.text", title: "Notes", tint: Color(hex: 0xFFC800))
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(MirrieTheme.surface)
        }
        .frame(width: 280)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).strokeBorder(MirrieTheme.ink.opacity(0.85), lineWidth: 6))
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
                    .fill(highlighted ? AnyShapeStyle(MirrieTheme.glowGradient) : AnyShapeStyle(tint))
                    .frame(width: 50, height: 50)
                Image(systemName: symbol).font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
            }
            .overlay {
                if highlighted {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(MirrieTheme.hydration, lineWidth: 3)
                        .frame(width: 60, height: 60)
                        .scaleEffect(pulse ? 1.12 : 0.96)
                        .opacity(pulse ? 0.4 : 1)
                }
            }
            Text(title)
                .font(.mirrie(11, weight: highlighted ? .heavy : .semibold))
                .foregroundStyle(highlighted ? MirrieTheme.hydration : MirrieTheme.inkSecondary)
        }
    }
}

struct TutorialRow: View {
    let number: Int
    let text: String
    var body: some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .tabularRounded(15)
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(MirrieTheme.hydration))
            Text(text)
                .font(.mirrie(16, weight: .bold))
                .foregroundStyle(MirrieTheme.ink)
        }
    }
}

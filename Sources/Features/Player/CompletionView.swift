import StoreKit
import SwiftUI
import UIKit

/// Screen 15 — Dopamine Victory & 9:16 "Shelfie Glow Receipt".
/// Features jumping mascot, golden sparkles, rolling +50 XP, 🔥 15 DAY STREAK flare,
/// 1-Tap Selfie/Hand Background Toggle, ImageRenderer PNG ShareLink + Save to Photos,
/// and contextual @Environment(\.requestReview) trigger.
struct CompletionView: View {
    @Environment(\.requestReview) private var requestReview
    let routine: RoutineRecord
    let streakAfter: Int
    let xpEarned: Int
    let onDone: () -> Void

    @State private var cardStyle: GlowScorecardView.Style = .editorialCream
    @State private var renderedImage: Image?
    @State private var savedToPhotos = false
    @State private var showTimelapseSheet = false
    @State private var showShareQRSheet = false

    private var productNames: [String] {
        let names = routine.orderedSteps.map(\.title)
        return names.isEmpty ? ["Cloud Milk Cleanser", "Encapsulated Retinol 0.5%", "Ceramide Barrier Cream", "Squalane Lock Oil"] : names
    }

    var body: some View {
        ZStack {
            MirrieTheme.velvetObsidian.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Top Celebration Burst
                    VStack(spacing: 8) {
                        MirrieMascotView(mood: .celebrating, size: 74)

                        HStack(spacing: 10) {
                            Text("+\(xpEarned) XP")
                                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                .monospacedDigit()
                                .foregroundStyle(Color(hex: 0x1A1200))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(MirrieTheme.gold, in: Capsule())

                            Text("🔥 \(streakAfter) DAY STREAK")
                                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                .monospacedDigit()
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(MirrieTheme.flame, in: Capsule())
                        }
                    }
                    .padding(.top, 12)

                    // 1-Tap Selfie / Hand Background Toggle
                    HStack(spacing: 8) {
                        ForEach(GlowScorecardView.Style.allCases) { style in
                            let selected = cardStyle == style
                            Button {
                                SoundAndHapticsEngine.shared.tap(.select)
                                withAnimation(MirrieTheme.Motion.snappy) { cardStyle = style }
                                renderReceipt()
                            } label: {
                                Text(style.rawValue)
                                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    .foregroundStyle(selected ? Color(hex: 0x0B0D12) : .white)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 7)
                                    .background(selected ? MirrieTheme.electricMatcha : MirrieTheme.elevatedSlate, in: Capsule())
                                    .overlay(Capsule().strokeBorder(selected ? MirrieTheme.electricMatcha : MirrieTheme.darkBorder, lineWidth: 1.5))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Center Exportable 9:16 Vertical Story Card ("The Glow Receipt")
                    receiptCard
                        .padding(.horizontal, 4)

                    // Save to Photos quick button
                    Button(savedToPhotos ? "✓ Saved 9:16 Receipt to Photos" : "Save 9:16 Receipt to Photos") {
                        saveToPhotos()
                    }
                    .font(.system(.caption, design: .rounded).weight(.heavy))
                    .foregroundStyle(MirrieTheme.hydration)
                    .frame(minHeight: 34)

                    // Bottom Dual 3D Buttons: Sorbet-Rose SHARE TO IG / TIKTOK + Matcha DONE
                    HStack(spacing: 12) {
                        if let renderedImage {
                            ShareLink(item: renderedImage, preview: SharePreview("Mirrie Glow Receipt", image: renderedImage)) {
                                Text("SHARE TO IG / TIKTOK")
                                    .font(.system(.caption, design: .rounded).weight(.heavy))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, minHeight: 56))
                        } else {
                            Button("SHARE TO IG / TIKTOK") {
                                renderReceipt()
                            }
                            .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, minHeight: 56))
                        }

                            Button("DONE", action: onDone)
                            .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 56))
                            .frame(maxWidth: 130)
                            .accessibilityIdentifier("completion.done")
                    }

                    HStack(spacing: 10) {
                        Button {
                            showTimelapseSheet = true
                        } label: {
                            Label("Glow Timelapse", systemImage: "film.stack.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(Tactile3DButtonStyle(variant: .darkSurface, cornerRadius: 16, minHeight: 46))

                        Button {
                            showShareQRSheet = true
                        } label: {
                            Label("Share QR", systemImage: "qrcode")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(Tactile3DButtonStyle(variant: .darkSurface, cornerRadius: 16, minHeight: 46))
                    }
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showTimelapseSheet) {
            GlowCheckInView(
                streakDays: max(1, streakAfter),
                harmonyScore: routine.harmonyScore,
                routineTitle: routine.title
            )
        }
        .sheet(isPresented: $showShareQRSheet) {
            RoutineShareSheet(routine: routine)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.scorecard")
        .onAppear {
            renderReceipt()
            if !LaunchConfiguration.isRunningTests && (streakAfter == 3 || routine.timesCompleted == 2) {
                requestReview()
            }
        }
    }

    private var receiptCard: some View {
        GlowScorecardView(
            routineTitle: routine.title,
            score: max(96, routine.harmonyScore),
            rings: routine.rings,
            streak: streakAfter,
            products: productNames,
            style: cardStyle
        )
    }

    @MainActor
    private func renderReceipt() {
        let renderer = ImageRenderer(content: receiptCard.frame(width: 360).padding(16).background(MirrieTheme.velvetObsidian))
        renderer.scale = 3.0
        if let uiImage = renderer.uiImage {
            renderedImage = Image(uiImage: uiImage)
        }
    }

    @MainActor
    private func saveToPhotos() {
        let renderer = ImageRenderer(content: receiptCard.frame(width: 360).padding(16).background(MirrieTheme.velvetObsidian))
        renderer.scale = 3.0
        if let uiImage = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)
            savedToPhotos = true
            SoundAndHapticsEngine.shared.tap(.complete)
        }
    }
}

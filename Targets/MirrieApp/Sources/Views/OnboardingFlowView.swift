import MirrieCore
import SwiftData
import SwiftUI

struct OnboardingFlowView: View {
    @Bindable var appState: AppState
    @Environment(\.modelContext) private var modelContext

    @State private var demoImported = false
    @State private var demoFixedToCycle = false
    @State private var selectedFocus: Set<String> = ["Skincare Glass-Glow", "Barrier Calm"]
    @State private var selectedSensitivity = "Combination"
    @State private var selectedActives: Set<String> = ["Retinoids", "Exfoliating Acids"]
    @State private var shelfWasteEUR: Double = 185
    @State private var calibrationProgress: Double = 0.88

    private let focusOptions = [
        "Skincare Glass-Glow",
        "Barrier Calm",
        "Hair Wash-Day Cycling",
        "At-Home Gel/Nail Care"
    ]
    private let sensitivityOptions = ["Resilient", "Combination", "Reactive / Easily Stung"]
    private let activeOptions = ["Retinoids", "Exfoliating Acids", "Vitamin C", "Copper Peptides", "Starting Fresh"]

    var body: some View {
        if appState.onboardingStep >= 8 {
            PeachGlazePaywallView(
                animateDrift: !appState.isUIVerifyMode,
                onComplete: finishOnboarding
            )
        } else {
            VelvetStudioScreen(warmth: 0.14, animateDrift: !appState.isUIVerifyMode) {
                VStack(spacing: 18) {
                    progressHeader
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            stepContent
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                    bottomActionBar
                        .padding(.horizontal, 20)
                        .padding(.bottom, 14)
                }
                .padding(.top, 10)
            }
        }
    }

    private var progressHeader: some View {
        HStack(spacing: 12) {
            if appState.onboardingStep > 0 {
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        appState.onboardingStep -= 1
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                        .frame(width: 36, height: 36)
                        .background(PeachGlazePalette.darkAubergine.opacity(0.65), in: Circle())
                        .overlay(Circle().strokeBorder(PeachGlazePalette.softSpecularRose.opacity(0.35), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 6) {
                ForEach(0..<9, id: \.self) { idx in
                    Capsule()
                        .fill(idx <= appState.onboardingStep ? PeachGlazePalette.peachRoseGlaze : PeachGlazePalette.softSpecularRose.opacity(0.18))
                        .frame(height: 5)
                }
            }

            Text("\(appState.onboardingStep + 1)/9")
                .font(PeachGlazeTypography.monoMetric(12))
                .foregroundStyle(PeachGlazePalette.softSpecularRose)
                .monospacedDigit()
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private var stepContent: some View {
        switch appState.onboardingStep {
        case 0:
            heroMonogramScreen
        case 1:
            liveTikTokDemoScreen
        case 2:
            focusSelectionScreen
        case 3:
            sensitivityScreen
        case 4:
            activesSelectionScreen
        case 5:
            shelfWasteSliderScreen
        case 6:
            calibrationOrbScreen
        default:
            blueprintPreviewScreen
        }
    }

    // Screen 1: Sculptural M Monogram Hero
    private var heroMonogramScreen: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 10)
            Sculpted3DIconOrb(glyph: .monogramM, size: 126)
                .padding(.vertical, 8)

            VStack(spacing: 12) {
                SculptedGlazePill(isSelected: false) {
                    Text("PEACH GLAZE STUDIO · iOS 26")
                        .font(PeachGlazeTypography.monoMetric(11))
                        .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        .tracking(1.1)
                }

                Text("Turn saved beauty videos into sculptural routines you actually follow.")
                    .font(PeachGlazeTypography.editorialHeadline(31))
                    .tracking(-0.4)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

                Text("Share any TikTok, Reel, or YouTube Short. Mirrie decodes ingredients, catches active clashes, and builds your AM/PM ritual.")
                    .font(PeachGlazeTypography.bodyCopy(15))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                    .padding(.horizontal, 6)
            }

            FrostedIridescentCard(cornerRadius: 24, padding: 16) {
                HStack(spacing: 14) {
                    Sculpted3DIconOrb(glyph: .droplet, size: 46)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Skincare · Hair Wash · Nail Studio")
                            .font(PeachGlazeTypography.controlLabel(14))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                        Text("60+ deterministic active checks · 1-tap Dynamic Island timers")
                            .font(PeachGlazeTypography.bodyCopy(12))
                            .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                    }
                    Spacer()
                }
            }
        }
    }

    // Screen 2: Interactive 3-Second Live TikTok Breakdown
    private var liveTikTokDemoScreen: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Watch a viral video turn into a safe 4-night cycle.")
                .font(PeachGlazeTypography.editorialHeadline(27))
                .tracking(-0.4)
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

            FrostedIridescentCard(cornerRadius: 24, padding: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("tiktok.com/@glowlab · 6 steps", systemImage: "play.rectangle.fill")
                            .font(PeachGlazeTypography.monoMetric(12))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        Spacer()
                        Text(demoFixedToCycle ? "4-NIGHT SAFE" : (demoImported ? "1 CLASH" : "READY"))
                            .font(PeachGlazeTypography.monoMetric(11))
                            .foregroundStyle(demoFixedToCycle ? PeachGlazePalette.glazeIridescentSafe : PeachGlazePalette.glazeAmberCaution)
                    }

                    if !demoImported {
                        Text("Tap below to simulate sharing a creator's Glass Skin Night Routine directly into Mirrie.")
                            .font(PeachGlazeTypography.bodyCopy(14))
                            .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                        SculptedPeachGlazeButton("Test Live Video Import", systemImage: "sparkles") {
                            withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                                demoImported = true
                            }
                        }
                    } else {
                        demoStepRow(num: "01", title: "Glycolic Acid 7% Toner", badge: "AHA 7%", caution: !demoFixedToCycle)
                        demoStepRow(num: "02", title: "Encapsulated Retinal 0.1%", badge: "RETINOID", caution: !demoFixedToCycle)
                        demoStepRow(num: "03", title: "Triple Ceramide Glaze Cream", badge: "BARRIER", caution: false)

                        if !demoFixedToCycle {
                            HStack(spacing: 10) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(PeachGlazePalette.glazeAmberCaution)
                                Text("Clash caught: Glycolic Acid 7% + Retinal 0.1% in the same night risks barrier sting.")
                                    .font(PeachGlazeTypography.bodyCopy(12))
                                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            }
                            .padding(12)
                            .background(PeachGlazePalette.glazeAmberCaution.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                            SculptedPeachGlazeButton("Auto-Fix into 4-Night Cycle", systemImage: "wand.and.stars") {
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                                    demoFixedToCycle = true
                                }
                            }
                        } else {
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                                Text("Balanced! Night 1 Glycolic 7% · Night 2 Retinal 0.1% · Nights 3–4 Ceramide Recovery.")
                                    .font(PeachGlazeTypography.bodyCopy(12))
                                    .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                            }
                            .padding(12)
                            .background(PeachGlazePalette.glazeIridescentSafe.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                }
            }
        }
    }

    private func demoStepRow(num: String, title: String, badge: String, caution: Bool) -> some View {
        HStack {
            Text(num)
                .font(PeachGlazeTypography.monoMetric(12))
                .foregroundStyle(PeachGlazePalette.softSpecularRose)
            Text(title)
                .font(PeachGlazeTypography.controlLabel(14))
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
            Spacer()
            Text(badge)
                .font(PeachGlazeTypography.monoMetric(10))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background((caution ? PeachGlazePalette.glazeAmberCaution : PeachGlazePalette.glazeIridescentSafe).opacity(0.18), in: Capsule())
                .foregroundStyle(caution ? PeachGlazePalette.glazeAmberCaution : PeachGlazePalette.glazeIridescentSafe)
        }
        .padding(.vertical, 4)
    }

    // Screen 3: Focus Multi-Select
    private var focusSelectionScreen: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Which rituals live on your vanity?")
                .font(PeachGlazeTypography.editorialHeadline(27))
                .tracking(-0.4)
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
            Text("Select every domain you save videos for.")
                .font(PeachGlazeTypography.bodyCopy(14))
                .foregroundStyle(PeachGlazePalette.plumSecondaryInk)

            ForEach(focusOptions, id: \.self) { option in
                let active = selectedFocus.contains(option)
                Button {
                    if active { selectedFocus.remove(option) } else { selectedFocus.insert(option) }
                } label: {
                    FrostedIridescentCard(cornerRadius: 22, padding: 16) {
                        HStack {
                            Text(option)
                                .font(PeachGlazeTypography.controlLabel(15))
                                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            Spacer()
                            Image(systemName: active ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20))
                                .foregroundStyle(active ? PeachGlazePalette.peachRoseGlaze : PeachGlazePalette.plumSecondaryInk)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // Screen 4: Sensitivity
    private var sensitivityScreen: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How reactive is your skin barrier?")
                .font(PeachGlazeTypography.editorialHeadline(27))
                .tracking(-0.4)
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

            ForEach(sensitivityOptions, id: \.self) { option in
                let active = selectedSensitivity == option
                Button {
                    selectedSensitivity = option
                } label: {
                    FrostedIridescentCard(cornerRadius: 22, padding: 16) {
                        HStack {
                            Text(option)
                                .font(PeachGlazeTypography.controlLabel(15))
                                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            Spacer()
                            Image(systemName: active ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(active ? PeachGlazePalette.softSpecularRose : PeachGlazePalette.plumSecondaryInk)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // Screen 5: Current Actives
    private var activesSelectionScreen: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Which actives are already on your shelf?")
                .font(PeachGlazeTypography.editorialHeadline(27))
                .tracking(-0.4)
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

            ForEach(activeOptions, id: \.self) { option in
                let active = selectedActives.contains(option)
                Button {
                    if active { selectedActives.remove(option) } else { selectedActives.insert(option) }
                } label: {
                    FrostedIridescentCard(cornerRadius: 22, padding: 16) {
                        HStack {
                            Text(option)
                                .font(PeachGlazeTypography.controlLabel(15))
                                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            Spacer()
                            Image(systemName: active ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(active ? PeachGlazePalette.peachRoseGlaze : PeachGlazePalette.plumSecondaryInk)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // Screen 6: Interactive Vanity-Shelf Waste Slider
    private var shelfWasteSliderScreen: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("How much sits unused on your vanity?")
                .font(PeachGlazeTypography.editorialHeadline(27))
                .tracking(-0.4)
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

            FrostedIridescentCard(cornerRadius: 26, padding: 20) {
                VStack(spacing: 18) {
                    Text("€\(Int(shelfWasteEUR))")
                        .font(PeachGlazeTypography.monoMetric(44, weight: .bold))
                        .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        .monospacedDigit()

                    Text("Estimated shelf value waiting to be matched into your routine")
                        .font(PeachGlazeTypography.bodyCopy(13))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)

                    Slider(value: $shelfWasteEUR, in: 40...600, step: 5)
                        .tint(PeachGlazePalette.peachRoseGlaze)

                    HStack {
                        Text("€40").font(PeachGlazeTypography.monoMetric(11)).foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                        Spacer()
                        Text("€600+").font(PeachGlazeTypography.monoMetric(11)).foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                    }
                }
            }
        }
    }

    // Screen 7: Subsurface Glaze Calibration Orb
    private var calibrationOrbScreen: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 24)
            Sculpted3DIconOrb(glyph: .shieldOrb, size: 132)
            Text("Calibrating your Peach Glaze ritual...")
                .font(PeachGlazeTypography.editorialHeadline(26))
                .multilineTextAlignment(.center)
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

            FrostedIridescentCard(cornerRadius: 24, padding: 18) {
                VStack(spacing: 10) {
                    HStack {
                        Text("Active Clash Graph")
                            .font(PeachGlazeTypography.controlLabel(14))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                        Spacer()
                        Text("\(Int(calibrationProgress * 100))%")
                            .font(PeachGlazeTypography.monoMetric(13))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                    }
                    ProgressView(value: calibrationProgress)
                        .tint(PeachGlazePalette.peachRoseGlaze)
                    Text("Balancing AM SPF guardrails, 4-night retinoid spacing, and PAO freshness alerts.")
                        .font(PeachGlazeTypography.bodyCopy(12))
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                }
            }
        }
    }

    // Screen 8: Personalized Blueprint Preview
    private var blueprintPreviewScreen: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Your 4-Night Glass-Skin Blueprint is ready.")
                .font(PeachGlazeTypography.editorialHeadline(27))
                .tracking(-0.4)
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

            FrostedIridescentCard(cornerRadius: 26, padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    blueprintRow(night: "N1", title: "Exfoliation Glaze", detail: "Glycolic 7% · 60s dry-down")
                    blueprintRow(night: "N2", title: "Retinoid Renewal", detail: "Retinal 0.1% · Ceramide buffer")
                    blueprintRow(night: "N3", title: "Barrier Recovery", detail: "Hyaluronic + Triple Ceramide")
                    blueprintRow(night: "N4", title: "Deep Calm Seal", detail: "Peptide Plump + Barrier Balm")
                }
            }
        }
    }

    private func blueprintRow(night: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Text(night)
                .font(PeachGlazeTypography.monoMetric(12, weight: .bold))
                .foregroundStyle(PeachGlazePalette.darkAubergine)
                .frame(width: 34, height: 34)
                .background(PeachGlazePalette.peachRoseGlaze, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PeachGlazeTypography.controlLabel(15))
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                Text(detail)
                    .font(PeachGlazeTypography.bodyCopy(12))
                    .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
            }
            Spacer()
        }
    }

    private var bottomActionBar: some View {
        SculptedPeachGlazeButton(appState.onboardingStep == 7 ? "Unlock My Blueprint" : "Continue", systemImage: "arrow.right") {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.80)) {
                if appState.onboardingStep == 7 {
                    MonetizationCoordinator.shared.registerPlacement(BrandConfig.onboardingPaywallPlacement) {
                        appState.onboardingStep = 8
                    }
                } else {
                    appState.onboardingStep += 1
                }
            }
        }
    }

    private func finishOnboarding() {
        let profile = UserBeautyProfile(
            focusAreas: Array(selectedFocus),
            sensitivityLevel: selectedSensitivity,
            currentActives: Array(selectedActives),
            estimatedShelfWasteEUR: Int(shelfWasteEUR),
            hasCompletedOnboarding: true
        )
        modelContext.insert(profile)
        try? modelContext.save()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            appState.showOnboarding = false
        }
    }
}

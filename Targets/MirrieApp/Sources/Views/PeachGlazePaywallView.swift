import MirrieCore
import SwiftUI

struct PeachGlazePaywallView: View {
    let animateDrift: Bool
    let onComplete: () -> Void

    @State private var coordinator = MonetizationCoordinator.shared
    @State private var showWebCodeSheet = false
    @State private var pairingCode = ""
    @State private var pairingFeedback: String? = nil

    var body: some View {
        VelvetStudioScreen(warmth: 0.14, animateDrift: animateDrift) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    HStack {
                        SculptedGlazePill(isSelected: false) {
                            Text("MIRRIE PRO · PEACH GLAZE")
                                .font(PeachGlazeTypography.monoMetric(11))
                                .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        }
                        Spacer()
                        Button("Skip") {
                            onComplete()
                        }
                        .font(PeachGlazeTypography.controlLabel(13))
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                    }

                    VStack(spacing: 10) {
                        Sculpted3DIconOrb(glyph: .monogramM, size: 74)
                        Text("Sculpt your glass-skin ritual with zero active clashes.")
                            .font(PeachGlazeTypography.editorialHeadline(26))
                            .tracking(-0.4)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                    }

                    // 3-Node Transparent Trial Timeline
                    FrostedIridescentCard(cornerRadius: 24, padding: 16) {
                        VStack(alignment: .leading, spacing: 14) {
                            timelineNode(
                                icon: "sparkles",
                                title: "Today · €0 Full Unlock",
                                detail: "Unlimited TikTok/Reels imports, 60+ active checks & Dynamic Island timers."
                            )
                            timelineNode(
                                icon: "bell.badge.fill",
                                title: "Day 2 · Gentle Reminder",
                                detail: "We notify you 24 hours before your trial ends — zero surprises."
                            )
                            timelineNode(
                                icon: "checkmark.shield.fill",
                                title: "Day 3 · Auto-Renews Unless Canceled",
                                detail: "Cancel anytime in iOS Settings with two taps."
                            )
                        }
                    }

                    // Plan Selector (Annual pre-selected + Weekly)
                    VStack(spacing: 12) {
                        planCard(plan: .annual, badge: "BEST VALUE · SAVE 87%")
                        planCard(plan: .weekly, badge: "3-DAY FREE TRIAL")
                    }

                    SculptedPeachGlazeButton(
                        coordinator.isProcessing ? "Activating..." : "Start 3-Day Free Trial",
                        systemImage: "crown.fill"
                    ) {
                        Task {
                            await coordinator.purchase(coordinator.selectedPlan)
                            if coordinator.isProUnlocked {
                                onComplete()
                            }
                        }
                    }

                    if let msg = coordinator.statusMessage {
                        Text(msg)
                            .font(PeachGlazeTypography.bodyCopy(12))
                            .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                    }

                    VStack(spacing: 10) {
                        Button("Already subscribed on the web? Enter 6-digit code") {
                            showWebCodeSheet = true
                        }
                        .font(PeachGlazeTypography.controlLabel(13))
                        .foregroundStyle(PeachGlazePalette.softSpecularRose)

                        HStack(spacing: 18) {
                            Button("Restore Purchases") {
                                Task { await coordinator.restorePurchases() }
                            }
                            Link("Privacy", destination: BrandConfig.privacyURL)
                            Link("Terms", destination: BrandConfig.termsURL)
                        }
                        .font(PeachGlazeTypography.bodyCopy(12))
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .sheet(isPresented: $showWebCodeSheet) {
            webPairingSheet
                .presentationDetents([.medium])
        }
    }

    private func timelineNode(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(PeachGlazePalette.darkAubergine)
                .frame(width: 30, height: 30)
                .background(PeachGlazePalette.peachRoseGlaze, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PeachGlazeTypography.controlLabel(14))
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                Text(detail)
                    .font(PeachGlazeTypography.bodyCopy(12))
                    .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
            }
        }
    }

    private func planCard(plan: SubscriptionPlan, badge: String) -> some View {
        let isSelected = coordinator.selectedPlan == plan
        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                coordinator.selectedPlan = plan
            }
        } label: {
            FrostedIridescentCard(cornerRadius: 22, padding: 15) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(badge)
                            .font(PeachGlazeTypography.monoMetric(10, weight: .bold))
                            .foregroundStyle(isSelected ? PeachGlazePalette.darkAubergine : PeachGlazePalette.softSpecularRose)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                isSelected ? PeachGlazePalette.softSpecularRose : PeachGlazePalette.softSpecularRose.opacity(0.14),
                                in: Capsule()
                            )
                        Text(plan.displayName)
                            .font(PeachGlazeTypography.controlLabel(16))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                        Text(plan.subtitle)
                            .font(PeachGlazeTypography.bodyCopy(12))
                            .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(plan.priceLabel)
                            .font(PeachGlazeTypography.monoMetric(14, weight: .bold))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                            .foregroundStyle(isSelected ? PeachGlazePalette.peachRoseGlaze : PeachGlazePalette.plumSecondaryInk)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var webPairingSheet: some View {
        VelvetStudioScreen(warmth: 0.12, animateDrift: false) {
            VStack(spacing: 18) {
                Text("Link Web Subscription")
                    .font(PeachGlazeTypography.editorialTitle(24))
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                Text("Enter the 6-character pairing code from your Mirrie web receipt (e.g. GLAZE1).")
                    .font(PeachGlazeTypography.bodyCopy(13))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PeachGlazePalette.plumSecondaryInk)

                TextField("GLAZE1", text: $pairingCode)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .font(PeachGlazeTypography.monoMetric(22, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                    .padding(14)
                    .background(PeachGlazePalette.darkAubergine.opacity(0.75), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(PeachGlazePalette.softSpecularRose.opacity(0.45), lineWidth: 1))

                if let pairingFeedback {
                    Text(pairingFeedback)
                        .font(PeachGlazeTypography.bodyCopy(12))
                        .foregroundStyle(PeachGlazePalette.softSpecularRose)
                }

                SculptedPeachGlazeButton("Claim & Sync Pro", systemImage: "link") {
                    Task {
                        let result = await coordinator.claimWebPairingCode(pairingCode)
                        pairingFeedback = result.message
                        if result.valid {
                            showWebCodeSheet = false
                            onComplete()
                        }
                    }
                }
                Spacer()
            }
            .padding(24)
        }
    }
}

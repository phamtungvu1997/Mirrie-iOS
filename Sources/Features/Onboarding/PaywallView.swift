import StoreKit
import SwiftUI

/// Clean white Lovi-caliber Premium Paywall with looping visual header,
/// 3 horizontal value columns, Free Trial Enabled toggle, Annual (BEST OFFER) & Weekly cards,
/// Restore Purchases / promo links, and soft-halo #5965E8 CTA.
struct PaywallView: View {
    enum Plan { case annual, weekly }

    @Environment(StoreKitManager.self) private var store
    let isOnboarding: Bool
    @Binding var reminderEnabled: Bool
    let onComplete: (Bool) -> Void

    @State private var selectedPlan: Plan = .annual
    @State private var freeTrialEnabled: Bool = true
    @State private var showPromoAlert: Bool = false
    @State private var promoCode: String = ""
    @State private var isPurchasing: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Soft top ritual visual header + close button
                        ZStack(alignment: .topTrailing) {
                            LoopingRitualVideoCard(cornerRadius: 26)
                                .frame(height: 164)
                                .overlay {
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.05), Color.white.opacity(0.88)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                                }
                                .overlay(alignment: .bottom) {
                                    LuminousPearlView(mode: .calm, size: 58)
                                        .offset(y: 18)
                                }

                            Tactile3DCircleButton(systemImage: "xmark", size: 36) {
                                onComplete(false)
                            }
                            .padding(12)
                            .accessibilityIdentifier("paywall.close")
                        }
                        .padding(.bottom, 14)

                        // Crisp centered title
                        VStack(spacing: 6) {
                            Text("Care for your skin, calmly")
                                .font(.system(size: 26, weight: .semibold, design: .default))
                                .foregroundStyle(MirrieTheme.ink)
                                .multilineTextAlignment(.center)
                            Text("Full access to Mirrie Pro with zero guesswork.")
                                .font(.system(size: 14.5, weight: .regular, design: .default))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                                .multilineTextAlignment(.center)
                        }

                        // 3 clean horizontal value-prop icon columns
                        HStack(alignment: .top, spacing: 10) {
                            valueColumn(icon: "list.bullet.clipboard", title: "Tailored routines", color: MirrieTheme.iris)
                            valueColumn(icon: "checkmark.shield", title: "Catch 60+ clashes", color: MirrieTheme.sageFit)
                            valueColumn(icon: "camera.metering.spot", title: "Track with Scan", color: MirrieTheme.roseBlush)
                        }
                        .padding(.vertical, 4)

                        // Signature Free Trial Enabled pill row with toggle
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Free Trial Enabled")
                                    .font(.system(size: 15.5, weight: .medium, design: .default))
                                    .foregroundStyle(MirrieTheme.ink)
                                Text(freeTrialEnabled ? "Try 3 days free · reminder before renewal" : "Start directly without a trial")
                                    .font(.system(size: 12.5, weight: .regular, design: .default))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                            }
                            Spacer()
                            Toggle("", isOn: $freeTrialEnabled)
                                .labelsHidden()
                                .tint(MirrieTheme.iris)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(MirrieTheme.mistInset, in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                        // Two crisp white plan cards
                        VStack(spacing: 12) {
                            planCard(
                                plan: .annual,
                                title: "Annual",
                                price: "€39.99 / year",
                                detail: "Just €0.77 per week · cancel anytime",
                                badge: "BEST OFFER"
                            )

                            planCard(
                                plan: .weekly,
                                title: "Weekly",
                                price: "€5.99 / week",
                                detail: freeTrialEnabled ? "3-day free trial, then €5.99 weekly" : "Flexible weekly access",
                                badge: nil
                            )
                        }

                        // Promo & Restore links
                        HStack(spacing: 20) {
                            Button("I have a promo code") {
                                showPromoAlert = true
                            }
                            .font(.system(size: 13.5, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)

                            Text("·")
                                .foregroundStyle(MirrieTheme.inkSecondary.opacity(0.5))

                            Button("Restore Purchases") {
                                Task {
                                    await store.restore()
                                    if store.isPro { onComplete(true) }
                                }
                            }
                            .font(.system(size: 13.5, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                        }
                        .padding(.top, 2)
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.top, 10)
                    .padding(.bottom, 24)
                }

                // Bottom soft-halo CTA
                VStack(spacing: 8) {
                    Button {
                        purchaseSelected()
                    } label: {
                        HStack(spacing: 8) {
                            if isPurchasing {
                                ProgressView().tint(.white)
                            }
                            Text(freeTrialEnabled ? "Start 3-Day Free Trial" : "Continue with Mirrie Pro")
                        }
                    }
                    .buttonStyle(Tactile3DButtonStyle(variant: .primary))
                    .accessibilityIdentifier("paywall.primaryCTA")

                    Text("Cancel anytime in Settings. No payment due today with trial.")
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 10)
                .padding(.bottom, 22)
                .background(Color.white)
            }
        }
        .alert("Enter Promo Code", isPresented: $showPromoAlert) {
            TextField("Code", text: $promoCode)
            Button("Apply") {
                if !promoCode.trimmingCharacters(in: .whitespaces).isEmpty {
                    onComplete(true)
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func valueColumn(icon: String, title: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Circle()
                .fill(color.opacity(0.14))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(color)
                }
            Text(title)
                .font(.system(size: 12.5, weight: .medium, design: .default))
                .foregroundStyle(MirrieTheme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }

    private func planCard(
        plan: Plan,
        title: String,
        price: String,
        detail: String,
        badge: String?
    ) -> some View {
        let selected = selectedPlan == plan
        return Button {
            SoundAndHapticsEngine.shared.tap(.tick)
            withAnimation(MirrieTheme.Motion.snappy) { selectedPlan = plan }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(selected ? MirrieTheme.iris : Color.clear)
                        .frame(width: 24, height: 24)
                        .overlay {
                            Circle()
                                .strokeBorder(selected ? MirrieTheme.iris : Color(hex: 0xC5C5CE), lineWidth: 1.75)
                        }
                    if selected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(title)
                            .font(.system(size: 16.5, weight: .semibold, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                        if let badge {
                            Text(badge)
                                .font(.system(size: 10.5, weight: .semibold, design: .default))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(MirrieTheme.roseBlush, in: Capsule())
                        }
                    }
                    Text(detail)
                        .font(.system(size: 13, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }

                Spacer()

                Text(price)
                    .font(.system(size: 15, weight: .semibold, design: .default))
                    .monospacedDigit()
                    .foregroundStyle(MirrieTheme.ink)
            }
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(selected ? MirrieTheme.iris : Color.black.opacity(0.08), lineWidth: selected ? 1.8 : 1)
                    }
                    .shadow(color: selected ? MirrieTheme.iris.opacity(0.10) : MirrieTheme.cardShadow, radius: 12, y: 4)
            }
        }
        .buttonStyle(.plain)
    }

    private func purchaseSelected() {
        isPurchasing = true
        Task {
            let productID = selectedPlan == .annual ? StoreKitManager.ProductID.annual : StoreKitManager.ProductID.monthly
            _ = await store.purchase(productID)
            isPurchasing = false
            onComplete(true)
        }
    }
}

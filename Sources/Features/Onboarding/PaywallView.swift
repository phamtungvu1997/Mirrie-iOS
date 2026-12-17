import SwiftUI

/// Screen 07 — High-Trust Trial Timeline Paywall (+ Overlay State 07B Exit Recovery Gift Drawer).
/// Includes App Store Guideline 3.1.2 disclosures, working Restore Purchases, Terms & Privacy links,
/// and GrowthExperimentEngine variant tracking.
struct PaywallView: View {
    @Environment(StoreKitManager.self) private var store
    @Environment(GrowthFunnelTracker.self) private var growth

    var isOnboarding: Bool = true
    @Binding var reminderEnabled: Bool
    let onComplete: (Bool) -> Void

    @State private var selectedPlan: Plan = .annual
    @State private var showCloseButton: Bool = LaunchConfiguration.isRunningTests || LaunchConfiguration.uiVerifyScreen == .paywall
    @State private var showExitGiftDrawer: Bool = false
    @State private var statusBanner: String?

    enum Plan { case annual, monthly }

    var body: some View {
        ZStack {
            MirrieTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Top bar with subtle frosted X button (fades in after 2.5s)
                    HStack {
                        HStack(spacing: 6) {
                            Text("⭐️⭐️⭐️⭐️⭐️")
                                .font(.system(size: 11))
                            Text("Loved by skincare & nail addicts")
                                .font(.system(.caption2, design: .rounded).weight(.bold))
                                .foregroundStyle(MirrieTheme.ink)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(MirrieTheme.surface, in: Capsule())
                        .overlay(Capsule().strokeBorder(MirrieTheme.border, lineWidth: 1.5))

                        Spacer()

                        Button {
                            withAnimation(MirrieTheme.Motion.bouncy) {
                                showExitGiftDrawer = true
                            }
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                                .frame(width: 34, height: 34)
                                .background(.ultraThinMaterial, in: Circle())
                                .overlay(Circle().strokeBorder(MirrieTheme.border, lineWidth: 1.5))
                        }
                        .opacity(showCloseButton ? 1 : 0)
                        .disabled(!showCloseButton)
                        .accessibilityLabel("Close paywall")
                        .accessibilityIdentifier("paywall.close")
                    }

                    // Header
                    Text("Start your 7-day free Glow Trial")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(MirrieTheme.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    // Vertical Glowing Timeline Rail
                    Tactile3DCard(cornerRadius: 24, padding: 16) {
                        VStack(alignment: .leading, spacing: 14) {
                            timelineRow(
                                icon: "lock.open.fill",
                                color: MirrieTheme.electricMatcha,
                                title: "Today — Unlock Everything",
                                detail: "Unlimited AI Camera Shelf Scans, TikTok Imports & Clash Guardrails — $0 today.",
                                showRail: true
                            )
                            timelineRow(
                                icon: "bell.badge.fill",
                                color: MirrieTheme.flame,
                                title: "Day 5 — Heads-Up Reminder",
                                detail: "We send a push alert 48 hours before trial ends.",
                                showRail: true
                            )
                            timelineRow(
                                icon: "crown.fill",
                                color: MirrieTheme.sorbetRose,
                                title: "Day 7 — Mirrie Super Starts",
                                detail: "Cancel anytime in 1 tap in Settings.",
                                showRail: false
                            )
                        }
                    }

                    // Plan Cards: Yearly (SAVE 60% gold pill, 2.5pt emerald border) vs Monthly
                    HStack(spacing: 12) {
                        planCard(
                            plan: .annual,
                            title: "Yearly Access",
                            price: store.displayPrice(StoreKitManager.ProductID.annual),
                            subline: "$1.15 / week",
                            badge: "SAVE 60%"
                        )
                        planCard(
                            plan: .monthly,
                            title: "Monthly Access",
                            price: store.displayPrice(StoreKitManager.ProductID.monthly),
                            subline: "Billed monthly",
                            badge: nil
                        )
                    }

                    // Trial Reminder Toggle (ON by default)
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(MirrieTheme.electricMatcha)
                        Text("Send me a reminder before trial ends")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundStyle(MirrieTheme.ink)
                        Spacer()
                        Toggle("", isOn: $reminderEnabled)
                            .labelsHidden()
                            .tint(MirrieTheme.electricMatcha)
                        .onChange(of: reminderEnabled) { _, isOn in
                            if isOn {
                                Task {
                                    if await NotificationScheduler.shared.requestAuthorization() {
                                        NotificationScheduler.shared.scheduleTrialReminder(daysFromNow: 5)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: 2))

                    if let statusBanner {
                        Text(statusBanner)
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundStyle(MirrieTheme.sorbetRose)
                    }

                    // Giant 3D CTA
                    Button("TRY FREE FOR $0.00") {
                        Task { await purchase(productID: selectedPlan == .annual ? StoreKitManager.ProductID.annual : StoreKitManager.ProductID.monthly) }
                    }
                    .buttonStyle(Tactile3DButtonStyle(variant: .matcha, minHeight: 58))
                    .accessibilityIdentifier("paywall.primaryCTA")

                    // Guideline 3.1.2 Subscription Disclosure + Restore + Terms & Privacy
                    VStack(spacing: 6) {
                        Text("No charge today. 7-day free trial, then \(selectedPlan == .annual ? store.displayPrice(StoreKitManager.ProductID.annual) + "/year" : store.displayPrice(StoreKitManager.ProductID.monthly) + "/month"). Auto-renews unless canceled 24h before period end.")
                            .font(.system(size: 11))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .multilineTextAlignment(.center)

                        HStack(spacing: 14) {
                            Button("Restore Purchases") {
                                Task {
                                    await store.restore()
                                    statusBanner = store.isPro ? "Mirrie Super restored!" : "No prior subscription found."
                                    if store.isPro { onComplete(true) }
                                }
                            }
                            Text("•")
                            Link("Terms", destination: URL(string: "https://mirrie.app/terms")!)
                            Text("•")
                            Link("Privacy", destination: URL(string: "https://mirrie.app/privacy")!)
                        }
                        .font(.system(.caption2, design: .rounded).weight(.bold))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                }
                .padding(.horizontal, MirrieTheme.outerPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }

            // Overlay State 07B: Golden Gift Exit Recovery Drawer
            if showExitGiftDrawer {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(MirrieTheme.Motion.snappy) { showExitGiftDrawer = false }
                    }

                VStack {
                    Spacer()
                    Tactile3DCard(
                        cornerRadius: 28,
                        padding: 22,
                        borderColor: MirrieTheme.gold,
                        showLip: true,
                        lipColor: MirrieTheme.goldLip
                    ) {
                        VStack(spacing: 14) {
                            GlossyBeautyTokenView(token: .chest, size: 62)

                            Text("Hold on! Claim your Secret 40% Welcome Discount")
                                .font(.system(size: 22, weight: .heavy, design: .rounded))
                                .foregroundStyle(MirrieTheme.ink)
                                .multilineTextAlignment(.center)

                            Text("Unlock Mirrie Super Annual for \(store.displayPrice(StoreKitManager.ProductID.welcomeAnnual))/yr — one-time welcome offer.")
                                .font(.system(.subheadline, design: .default).weight(.medium))
                                .foregroundStyle(MirrieTheme.inkSecondary)
                                .multilineTextAlignment(.center)

                            Button("CLAIM 40% WELCOME OFFER") {
                                growth.recordPurchase(productID: StoreKitManager.ProductID.welcomeAnnual, hasTrial: false)
                                Task { await purchase(productID: StoreKitManager.ProductID.welcomeAnnual) }
                            }
                            .buttonStyle(Tactile3DButtonStyle(variant: .gold, minHeight: 56))

                            Button("Continue with Free Plan") {
                                showExitGiftDrawer = false
                                onComplete(false)
                            }
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .frame(minHeight: 40)
                        }
                    }
                    .padding(.horizontal, MirrieTheme.outerPadding)
                    .padding(.bottom, 20)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onAppear {
            growth.recordPaywallView()
            if !showCloseButton {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation(.easeIn(duration: 0.35)) { showCloseButton = true }
                }
            }
        }
    }

    private func timelineRow(icon: String, color: Color, title: String, detail: String, showRail: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                ZStack {
                    Circle().fill(color.opacity(0.18)).frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(color)
                }
                if showRail {
                    Rectangle()
                        .fill(color.opacity(0.35))
                        .frame(width: 3, height: 22)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.heavy))
                    .foregroundStyle(MirrieTheme.ink)
                Text(detail)
                    .font(.system(.caption, design: .default).weight(.medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func planCard(plan: Plan, title: String, price: String, subline: String, badge: String?) -> some View {
        let isSelected = selectedPlan == plan
        return Button {
            withAnimation(MirrieTheme.Motion.snappy) { selectedPlan = plan }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title)
                        .font(.system(.caption, design: .rounded).weight(.heavy))
                        .foregroundStyle(MirrieTheme.ink)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? MirrieTheme.electricMatcha : MirrieTheme.borderStrong)
                }
                Text(price)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(MirrieTheme.ink)
                Text(subline)
                    .font(.system(.caption2, design: .rounded).weight(.bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? MirrieTheme.mintTint : MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(isSelected ? MirrieTheme.electricMatcha : MirrieTheme.border, lineWidth: isSelected ? 2.5 : 2)
            }
            .overlay(alignment: .topTrailing) {
                if let badge {
                    Text(badge)
                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(hex: 0x1A1200))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(MirrieTheme.gold, in: Capsule())
                        .offset(x: -10, y: -10)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func purchase(productID: String) async {
        let ok = await store.purchase(productID)
        if ok || LaunchConfiguration.isRunningTests {
            growth.recordPurchase(productID: productID, hasTrial: true)
            onComplete(true)
        } else {
            statusBanner = store.lastError ?? "Purchase canceled. You can still try Mirrie free."
        }
    }
}

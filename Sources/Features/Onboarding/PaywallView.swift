import StoreKit
import SwiftUI

/// Step 8: StoreKit 2 Paywall wired to GrowthFunnelTracker (Jake Castillo @jakecastilloooo playbook).
/// Supports switchable variants (7-day organic timeline default, 3-day paid-traffic trial, annual anchor),
/// App Store Guideline 3.1.2 disclosures, working Restore Purchases + Terms/Privacy links,
/// 2.5s delayed fade-in dismiss button, and one-time 40%-off exit-intent recovery sheet.
struct PaywallView: View {
    let onFinish: (Bool) -> Void

    @Environment(StoreKitManager.self) private var store
    @Environment(GrowthFunnelTracker.self) private var growth
    @State private var plan: Plan = .annual
    @State private var showClose = false
    @State private var showOffer = false
    @State private var offerShown = false
    @State private var working = false
    @State private var restoreStatus: String?
    @State private var appeared = false

    enum Plan { case annual, monthly }

    private var variant: PaywallVariant { growth.activeVariant }

    private var trialEndDate: String {
        let date = Calendar.current.date(byAdding: .day, value: variant.trialDays, to: Date()) ?? Date()
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            ScrollView {
                VStack(spacing: 18) {
                    MirrieMascotView(mood: .celebratingJump, size: 68)
                        .frame(height: 92)
                        .padding(.top, 30)
                        .staggeredEntrance(index: 0, appeared: appeared)

                    VStack(spacing: 6) {
                        Text("MIRRIE PRO")
                            .font(.mirrie(11, weight: .black))
                            .tracking(1.2)
                            .foregroundStyle(MirrieTheme.terracotta)
                        Text(plan == .annual ? variant.headline : "Unlock Mirrie Pro")
                            .font(.mirrie(28, weight: .heavy))
                            .tracking(-0.4)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(MirrieTheme.ink)
                    }
                    .staggeredEntrance(index: 1, appeared: appeared)

                    TrialTimeline(
                        trialDays: variant.trialDays,
                        reminderDay: variant.reminderDay,
                        trialEndDate: trialEndDate,
                        price: store.displayPrice(StoreKitManager.ProductID.annual)
                    )
                    .mirrieCard()
                    .staggeredEntrance(index: 2, appeared: appeared)

                    HStack(spacing: 12) {
                        PlanCard(
                            title: "Mirrie Pro Yearly",
                            price: store.displayPrice(StoreKitManager.ProductID.annual),
                            detail: "\(store.monthlyEquivalent(StoreKitManager.ProductID.annual)) · billed yearly",
                            badge: "SAVE 60%",
                            footnote: variant.trialBadge,
                            selected: plan == .annual
                        ) { select(.annual) }
                        PlanCard(
                            title: "Mirrie Pro Monthly",
                            price: store.displayPrice(StoreKitManager.ProductID.monthly),
                            detail: "billed monthly",
                            badge: nil,
                            footnote: "Flexible",
                            selected: plan == .monthly
                        ) { select(.monthly) }
                    }
                    .staggeredEntrance(index: 3, appeared: appeared)

                    Label("No payment due today · Cancel anytime in Settings", systemImage: "checkmark.seal.fill")
                        .font(.mirrie(14, weight: .bold))
                        .foregroundStyle(MirrieTheme.actives)
                        .opacity(plan == .annual ? 1 : 0)

                    if let restoreStatus {
                        Text(restoreStatus)
                            .font(.mirrie(13, weight: .semibold))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .multilineTextAlignment(.center)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 196)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 10) {
                Spacer()
                Button {
                    Task { await buy(plan == .annual ? StoreKitManager.ProductID.annual : StoreKitManager.ProductID.monthly) }
                } label: {
                    Text(plan == .annual ? variant.ctaTitle : "Subscribe Monthly")
                }
                .buttonStyle(.tactile(MirrieTheme.terracotta, sound: .complete))
                .disabled(working)
                .accessibilityIdentifier("paywall.primaryCTA")

                Text(disclosureCopy)
                    .font(.mirrie(11, weight: .medium))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 16) {
                    Button("Restore Purchases") {
                        Task {
                            working = true
                            await store.restore()
                            working = false
                            if store.isPro {
                                SoundAndHapticsEngine.shared.celebrate()
                                onFinish(true)
                            } else {
                                withAnimation { restoreStatus = "No active Mirrie Pro subscription found for this Apple ID." }
                            }
                        }
                    }
                    .frame(minHeight: 36)
                    Text("·")
                    Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Text("·")
                    Link("Privacy Policy", destination: URL(string: "https://www.apple.com/legal/privacy/")!)
                }
                .font(.mirrie(12, weight: .bold))
                .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
            .background(alignment: .bottom) {
                LinearGradient(
                    colors: [MirrieTheme.background.opacity(0), MirrieTheme.background, MirrieTheme.background],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 235)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }

            Button {
                closeTapped()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(MirrieTheme.surfaceRaised))
            }
            .padding(.leading, 14)
            .padding(.top, 4)
            .opacity(showClose ? 1 : 0)
            .allowsHitTesting(showClose)
            .accessibilityLabel("Close paywall")
            .accessibilityIdentifier("paywall.closeButton")
        }
        .background(MirrieTheme.background.ignoresSafeArea())
        .accessibilityIdentifier("screen.paywall")
        .onAppear {
            appeared = true
            growth.recordPaywallView()
        }
        .task {
            try? await Task.sleep(for: .seconds(2.5))
            withAnimation(.easeIn(duration: 0.5)) { showClose = true }
        }
        .sheet(isPresented: $showOffer) {
            WelcomeOfferSheet(
                price: store.displayPrice(StoreKitManager.ProductID.welcomeAnnual),
                originalPrice: store.displayPrice(StoreKitManager.ProductID.annual),
                onClaim: {
                    showOffer = false
                    Task { await buy(StoreKitManager.ProductID.welcomeAnnual) }
                },
                onDecline: {
                    showOffer = false
                    onFinish(false)
                }
            )
            .presentationDetents([.fraction(0.68), .large])
            .presentationCornerRadius(28)
            .interactiveDismissDisabled()
        }
    }

    private var disclosureCopy: String {
        if plan == .annual {
            return "\(variant.trialDays)-day free trial, then \(store.displayPrice(StoreKitManager.ProductID.annual))/year auto-renewing subscription. Cancel anytime at least 24 hours before renewal."
        }
        return "\(store.displayPrice(StoreKitManager.ProductID.monthly))/month auto-renewing subscription. Cancel anytime in Apple ID Subscriptions."
    }

    private func select(_ newPlan: Plan) {
        SoundAndHapticsEngine.shared.tap(.select)
        withAnimation(MirrieTheme.Motion.snappy) { plan = newPlan }
    }

    private func closeTapped() {
        SoundAndHapticsEngine.shared.impact(.light)
        if offerShown {
            onFinish(false)
        } else {
            offerShown = true
            SoundAndHapticsEngine.shared.chestFanfare()
            showOffer = true
        }
    }

    private func buy(_ id: String) async {
        working = true
        defer { working = false }
        let purchased = await store.purchase(id)
        if purchased {
            growth.recordPurchase(productID: id, hasTrial: store.hasFreeTrial(id))
            SoundAndHapticsEngine.shared.celebrate()
            onFinish(true)
        } else if let err = store.lastError {
            withAnimation { restoreStatus = err }
        }
    }
}

struct TrialTimeline: View {
    let trialDays: Int
    let reminderDay: Int
    let trialEndDate: String
    let price: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TimelineRow(
                symbol: "lock.open.fill",
                tint: MirrieTheme.terracotta,
                title: "Today",
                detail: "Unlock unlimited shelf scans, 22-rule clash protection, guided player & Glow Streaks.",
                isLast: false
            )
            TimelineRow(
                symbol: "bell.fill",
                tint: MirrieTheme.flame,
                title: "Day \(reminderDay)",
                detail: "We'll send a friendly reminder before your trial wraps up.",
                isLast: false
            )
            TimelineRow(
                symbol: "crown.fill",
                tint: MirrieTheme.ink,
                title: "Day \(trialDays)",
                detail: "Renews at \(price)/year on \(trialEndDate) unless canceled before.",
                isLast: true
            )
        }
    }
}

private struct TimelineRow: View {
    let symbol: String
    let tint: Color
    let title: String
    let detail: String
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(tint))
                if !isLast {
                    Rectangle()
                        .fill(LinearGradient(colors: [tint.opacity(0.55), tint.opacity(0.15)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 6)
                        .frame(minHeight: 28)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.mirrie(16, weight: .heavy)).foregroundStyle(MirrieTheme.ink)
                Text(detail)
                    .font(.mirrie(13, weight: .medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, isLast ? 0 : 12)
            }
        }
    }
}

struct PlanCard: View {
    let title: String
    let price: String
    let detail: String
    let badge: String?
    let footnote: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(title)
                        .font(.mirrie(14, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(selected ? MirrieTheme.terracotta : MirrieTheme.borderStrong)
                }
                Text(price).tabularRounded(22, weight: .black)
                Text(detail)
                    .font(.mirrie(12, weight: .semibold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(footnote)
                    .font(.mirrie(12, weight: .bold))
                    .foregroundStyle(selected ? MirrieTheme.terracotta : MirrieTheme.inkSecondary)
            }
            .foregroundStyle(MirrieTheme.ink)
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(selected ? MirrieTheme.terracotta.opacity(0.08) : MirrieTheme.surface))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(selected ? MirrieTheme.terracotta : MirrieTheme.border, lineWidth: selected ? 3 : MirrieTheme.borderWidth))
            .overlay(alignment: .top) {
                if let badge {
                    Text(badge)
                        .font(.mirrie(10, weight: .black))
                        .tracking(0.6)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(MirrieTheme.terracotta))
                        .offset(y: -11)
                }
            }
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selected)
    }
}

struct WelcomeOfferSheet: View {
    let price: String
    let originalPrice: String
    let onClaim: () -> Void
    let onDecline: () -> Void
    @State private var wiggle = false

    var body: some View {
        VStack(spacing: 16) {
            Capsule().fill(MirrieTheme.borderStrong).frame(width: 44, height: 5).padding(.top, 10)
            Text("ONE-TIME WELCOME OFFER")
                .font(.mirrie(12, weight: .black))
                .tracking(1.0)
                .foregroundStyle(MirrieTheme.terracotta)
            Text("Claim 40% Off Your First Year")
                .font(.mirrie(27, weight: .heavy))
                .multilineTextAlignment(.center)
                .foregroundStyle(MirrieTheme.ink)
            Image(systemName: "gift.fill")
                .font(.system(size: 60, weight: .bold))
                .foregroundStyle(MirrieTheme.editorialWarmGradient)
                .rotationEffect(.degrees(wiggle ? 6 : -6))
                .animation(.easeInOut(duration: 0.18).repeatCount(7, autoreverses: true), value: wiggle)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(originalPrice)
                    .font(.mirrie(20, weight: .bold))
                    .strikethrough()
                    .foregroundStyle(MirrieTheme.inkSecondary)
                Text(price)
                    .tabularRounded(34, weight: .black)
                    .foregroundStyle(MirrieTheme.ink)
                Text("/ first year")
                    .font(.mirrie(14, weight: .semibold))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            Text("Auto-renews at standard annual rate after year 1. Cancel anytime in Settings.")
                .font(.mirrie(13, weight: .medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(MirrieTheme.inkSecondary)
            Button("Claim 40% Off Now") { onClaim() }
                .buttonStyle(.tactile(MirrieTheme.terracotta, sound: .fanfare))
            Button("No thanks, continue free") { onDecline() }
                .font(.mirrie(14, weight: .bold))
                .foregroundStyle(MirrieTheme.inkSecondary)
                .frame(minHeight: 44)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .background(MirrieTheme.background.ignoresSafeArea())
        .onAppear { wiggle = true }
    }
}

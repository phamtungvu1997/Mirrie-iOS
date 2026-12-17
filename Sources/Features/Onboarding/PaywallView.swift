import StoreKit
import SwiftUI

/// Step 8: StoreKit 2 "How your 7-day free trial works" timeline paywall with Annual/Monthly toggle,
/// SAVE 60% badge, Restore Purchases, a 2.5s delayed fade-in close button and a one-time
/// "Wait — Claim 40% Off Your First Year" recovery sheet.
struct PaywallView: View {
    let onFinish: (Bool) -> Void

    @Environment(StoreKitManager.self) private var store
    @State private var plan: Plan = .annual
    @State private var showClose = false
    @State private var showOffer = false
    @State private var offerShown = false
    @State private var working = false

    enum Plan { case annual, monthly }

    private var trialEndDate: String {
        let date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            ScrollView {
                VStack(spacing: 20) {
                    MirrieMascotView(mood: .celebratingJump, size: 70)
                        .frame(height: 96)
                        .padding(.top, 34)

                    Text(plan == .annual ? "How your 7-day free trial works" : "Unlock Mirrie Pro")
                        .font(.mirrie(28, weight: .heavy))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(MirrieTheme.ink)

                    TrialTimeline(trialEndDate: trialEndDate, price: store.displayPrice(StoreKitManager.ProductID.annual))
                        .mirrieCard()

                    HStack(spacing: 12) {
                        PlanCard(
                            title: "Yearly",
                            price: store.displayPrice(StoreKitManager.ProductID.annual),
                            detail: store.monthlyEquivalent(StoreKitManager.ProductID.annual),
                            badge: "SAVE 60%",
                            footnote: "7 days free",
                            selected: plan == .annual
                        ) { select(.annual) }
                        PlanCard(
                            title: "Monthly",
                            price: store.displayPrice(StoreKitManager.ProductID.monthly),
                            detail: "per month",
                            badge: nil,
                            footnote: "No trial",
                            selected: plan == .monthly
                        ) { select(.monthly) }
                    }

                    Label("No payment due now", systemImage: "checkmark.circle.fill")
                        .font(.mirrie(15, weight: .bold))
                        .foregroundStyle(MirrieTheme.actives)
                        .opacity(plan == .annual ? 1 : 0)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 180)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 10) {
                Spacer()
                Button {
                    Task { await buy(plan == .annual ? StoreKitManager.ProductID.annual : StoreKitManager.ProductID.monthly) }
                } label: {
                    Text(plan == .annual ? "Start My 7-Day Free Trial" : "Continue")
                }
                .buttonStyle(.tactile(MirrieTheme.hydration, sound: .complete))
                .disabled(working)

                Text(plan == .annual ? "7 days free, then \(store.displayPrice(StoreKitManager.ProductID.annual))/year. Cancel anytime." : "\(store.displayPrice(StoreKitManager.ProductID.monthly))/month. Cancel anytime.")
                    .font(.mirrie(12, weight: .medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)

                HStack(spacing: 18) {
                    Button("Restore Purchases") {
                        Task {
                            await store.restore()
                            if store.isPro { onFinish(true) }
                        }
                    }
                    Text("·")
                    Link("Terms", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Text("·")
                    Link("Privacy", destination: URL(string: "https://www.apple.com/legal/privacy/")!)
                }
                .font(.mirrie(12, weight: .bold))
                .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
            .background(alignment: .bottom) {
                LinearGradient(colors: [MirrieTheme.background.opacity(0), MirrieTheme.background], startPoint: .top, endPoint: .center)
                    .frame(height: 220)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            Button {
                closeTapped()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(MirrieTheme.inkSecondary.opacity(0.7))
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(MirrieTheme.surfaceRaised))
            }
            .padding(.leading, 16)
            .padding(.top, 6)
            .opacity(showClose ? 1 : 0)
            .allowsHitTesting(showClose)
            .accessibilityLabel("Close")
        }
        .background(MirrieTheme.background.ignoresSafeArea())
        .task {
            try? await Task.sleep(for: .seconds(2.5))
            withAnimation(.easeIn(duration: 0.6)) { showClose = true }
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
            .presentationDetents([.fraction(0.66), .large])
            .presentationCornerRadius(28)
            .interactiveDismissDisabled()
        }
    }

    private func select(_ newPlan: Plan) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { plan = newPlan }
    }

    private func closeTapped() {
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
        if await store.purchase(id) {
            SoundAndHapticsEngine.shared.celebrate()
            onFinish(true)
        }
    }
}

struct TrialTimeline: View {
    let trialEndDate: String
    let price: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TimelineRow(symbol: "lock.open.fill", tint: MirrieTheme.flame, title: "Today", detail: "Unlock unlimited scans, clash checks, the routine player and Glow Streaks.", isLast: false)
            TimelineRow(symbol: "bell.fill", tint: MirrieTheme.flame, title: "Day 5", detail: "We'll send a reminder that your trial is ending soon.", isLast: false)
            TimelineRow(symbol: "crown.fill", tint: MirrieTheme.ink, title: "Day 7", detail: "You'll be charged \(price) on \(trialEndDate) unless you cancel before.", isLast: true)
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
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(tint))
                if !isLast {
                    Rectangle()
                        .fill(LinearGradient(colors: [tint.opacity(0.6), tint.opacity(0.15)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 8)
                        .frame(minHeight: 30)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.mirrie(17, weight: .heavy)).foregroundStyle(MirrieTheme.ink)
                Text(detail)
                    .font(.mirrie(14, weight: .medium))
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
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title).font(.mirrie(16, weight: .heavy))
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(selected ? MirrieTheme.hydration : MirrieTheme.border)
                }
                Text(price).tabularRounded(22, weight: .black)
                Text(detail).font(.mirrie(13, weight: .semibold)).foregroundStyle(MirrieTheme.inkSecondary)
                Text(footnote).font(.mirrie(12, weight: .bold)).foregroundStyle(selected ? MirrieTheme.hydration : MirrieTheme.inkSecondary)
            }
            .foregroundStyle(MirrieTheme.ink)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(selected ? MirrieTheme.hydration.opacity(0.08) : MirrieTheme.surface))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(selected ? MirrieTheme.hydration : MirrieTheme.border, lineWidth: selected ? 3 : MirrieTheme.borderWidth))
            .overlay(alignment: .top) {
                if let badge {
                    Text(badge)
                        .font(.mirrie(11, weight: .black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(Capsule().fill(MirrieTheme.flame))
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
            Capsule().fill(MirrieTheme.border).frame(width: 44, height: 5).padding(.top, 10)
            Text("WAIT!")
                .font(.mirrie(15, weight: .black))
                .foregroundStyle(MirrieTheme.flame)
            Text("Claim 40% Off Your First Year")
                .font(.mirrie(28, weight: .heavy))
                .multilineTextAlignment(.center)
                .foregroundStyle(MirrieTheme.ink)
            Image(systemName: "gift.fill")
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(MirrieTheme.glowGradient)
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
            Text("One-time welcome offer — it disappears when you leave this screen.")
                .font(.mirrie(14, weight: .medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(MirrieTheme.inkSecondary)
            Button("Claim My 40% Off") { onClaim() }
                .buttonStyle(.tactile(MirrieTheme.flame, sound: .fanfare))
            Button("No thanks, continue free") { onDecline() }
                .font(.mirrie(14, weight: .bold))
                .foregroundStyle(MirrieTheme.inkSecondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .background(MirrieTheme.background.ignoresSafeArea())
        .onAppear { wiggle = true }
    }
}

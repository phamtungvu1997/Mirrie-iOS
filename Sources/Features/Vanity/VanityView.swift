import SwiftData
import SwiftUI

/// Screen 16 — 3D Glass Vanity Shelf & Restock Switcher.
/// Top 3D Segmented Pill: My Shelf (N) | Shopping / Restock (M).
/// My Shelf: frosted glass bathroom ledges (Cleansers, Actives, Moisturizers & SPF, Nail & Hair Studio).
/// Shopping / Restock: ReciMe-style physical 3D checkboxes grouped by routine + 1-tap Share/Export.
struct VanityView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \VanityProductRecord.name) private var products: [VanityProductRecord]
    @Query(sort: \ShoppingItemRecord.name) private var shoppingItems: [ShoppingItemRecord]

    @State private var selectedTab: Int = 0 // 0: My Shelf, 1: Shopping / Restock
    @State private var selectedProduct: VanityProductRecord?

    private var shelfGroups: [(String, [VanityProductRecord])] {
        let cleansers = products.filter { matches($0.name, ["cleans", "wash", "foam", "shampoo"]) }
        let actives = products.filter { matches($0.name, ["retinol", "acid", "aha", "bha", "vitamin c", "serum", "toner", "niacinamide"]) && !cleansers.contains($0) }
        let nailHair = products.filter { matches($0.name, ["nail", "cuticle", "gel", "hair", "scalp", "mask", "heat", "dehydrator", "polish", "buff"]) && !cleansers.contains($0) && !actives.contains($0) }
        let moisturizers = products.filter { !cleansers.contains($0) && !actives.contains($0) && !nailHair.contains($0) }

        return [
            ("Cleansers", cleansers),
            ("Actives & Treatments", actives),
            ("Moisturizers & SPF", moisturizers),
            ("Nail & Hair Studio", nailHair)
        ].filter { !$0.1.isEmpty }
    }

    private var groupedShopping: [(String, [ShoppingItemRecord])] {
        let dict = Dictionary(grouping: shoppingItems) { $0.routineTitle.isEmpty ? "General Restock" : $0.routineTitle }
        return dict.keys.sorted().map { ($0, dict[$0] ?? []) }
    }

    private var shareListText: String {
        let lines = shoppingItems.filter { !$0.isChecked }.map { "• \($0.name) (\($0.routineTitle))" }
        return "Mirrie Restock List ✨\n" + (lines.isEmpty ? "All stocked up!" : lines.joined(separator: "\n"))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: MirrieTheme.verticalRhythm) {
                // Header
                HStack {
                    Text("Vanity Studio")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(MirrieTheme.ink)
                    Spacer()
                    if selectedTab == 1 {
                        ShareLink(item: shareListText) {
                            Label("Export", systemImage: "square.and.arrow.up")
                                .font(.system(.caption, design: .rounded).weight(.heavy))
                                .foregroundStyle(MirrieTheme.ink)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(MirrieTheme.surface, in: Capsule())
                                .overlay(Capsule().strokeBorder(MirrieTheme.border, lineWidth: 2))
                        }
                    }
                }

                // Top 3D Segmented Pill: My Shelf (N) | Shopping / Restock (M)
                HStack(spacing: 10) {
                    Button("My Shelf (\(max(12, products.count)))") {
                        withAnimation(MirrieTheme.Motion.snappy) { selectedTab = 0 }
                    }
                    .buttonStyle(
                        Tactile3DButtonStyle(
                            variant: selectedTab == 0 ? .matcha : .secondary,
                            cornerRadius: 18,
                            minHeight: 46,
                            lipDepth: 3
                        )
                    )
                    .accessibilityIdentifier("vanity.tab.shelf")

                    Button("Shopping / Restock (\(shoppingItems.filter { !$0.isChecked }.count))") {
                        withAnimation(MirrieTheme.Motion.snappy) { selectedTab = 1 }
                    }
                    .buttonStyle(
                        Tactile3DButtonStyle(
                            variant: selectedTab == 1 ? .sorbetRose : .secondary,
                            cornerRadius: 18,
                            minHeight: 46,
                            lipDepth: 3
                        )
                    )
                    .accessibilityIdentifier("vanity.tab.restock")
                }

                if selectedTab == 0 {
                    // Frosted Glass Bathroom Ledges
                    ForEach(shelfGroups, id: \.0) { title, items in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(title)
                                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                .foregroundStyle(MirrieTheme.ink)

                            Tactile3DCard(cornerRadius: 24, padding: 14) {
                                VStack(spacing: 10) {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(items) { item in
                                                Button {
                                                    SoundAndHapticsEngine.shared.tap(.select)
                                                    selectedProduct = item
                                                } label: {
                                                    VStack(spacing: 6) {
                                                        GlossyBeautyTokenView(
                                                            token: GlossyBeautyToken.forStep(title: item.name),
                                                            size: 48
                                                        )
                                                        Text(item.name)
                                                            .font(.system(size: 11, weight: .bold, design: .rounded))
                                                            .foregroundStyle(MirrieTheme.ink)
                                                            .lineLimit(2)
                                                            .multilineTextAlignment(.center)
                                                            .frame(width: 82)
                                                    }
                                                    .padding(.vertical, 8)
                                                    .padding(.horizontal, 6)
                                                    .background(MirrieTheme.surfaceRaised, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }

                                    // Frosted glass ledge rail
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [MirrieTheme.hydration.opacity(0.35), MirrieTheme.coolPearl, MirrieTheme.hydration.opacity(0.25)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(height: 6)
                                }
                            }
                        }
                    }
                } else {
                    // Shopping / Restock: ReciMe-style physical 3D checkboxes grouped by routine
                    ForEach(groupedShopping, id: \.0) { routineName, items in
                        Tactile3DCard(cornerRadius: 24, padding: 16) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Needed for \(routineName)")
                                    .font(.system(.subheadline, design: .rounded).weight(.heavy))
                                    .foregroundStyle(MirrieTheme.sorbetRose)

                                ForEach(items) { item in
                                    Button {
                                        SoundAndHapticsEngine.shared.tap(.pop)
                                        withAnimation(MirrieTheme.Motion.snappy) {
                                            item.isChecked.toggle()
                                            try? context.save()
                                        }
                                    } label: {
                                        HStack(spacing: 12) {
                                            // Physical 3D checkbox keycap
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                    .fill(item.isChecked ? MirrieTheme.electricMatchaLip : MirrieTheme.borderStrong)
                                                    .frame(width: 28, height: 28)
                                                    .offset(y: 2)
                                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                    .fill(item.isChecked ? MirrieTheme.electricMatcha : MirrieTheme.surface)
                                                    .frame(width: 28, height: 28)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                            .strokeBorder(item.isChecked ? MirrieTheme.electricMatcha : MirrieTheme.border, lineWidth: 2)
                                                    )
                                                if item.isChecked {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 13, weight: .heavy))
                                                        .foregroundStyle(.white)
                                                }
                                            }

                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(item.name)
                                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                                    .foregroundStyle(item.isChecked ? MirrieTheme.inkSecondary : MirrieTheme.ink)
                                                    .strikethrough(item.isChecked)
                                                if !item.note.isEmpty {
                                                    Text(item.note)
                                                        .font(.system(.caption2, design: .default).weight(.medium))
                                                        .foregroundStyle(MirrieTheme.inkSecondary)
                                                }
                                            }
                                            Spacer()
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 10)
            .padding(.bottom, 112)
        }
        .background(MirrieTheme.background.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.vanity")
        .sheet(item: $selectedProduct) { product in
            ProductDetailSheet(product: product) {
                context.insert(ShoppingItemRecord(name: product.name, routineTitle: "Vanity Restock", note: "Running low 🛒", isRestock: true))
                try? context.save()
                selectedProduct = nil
                selectedTab = 1
            }
            .presentationDetents([.medium])
        }
    }

    private func matches(_ name: String, _ keywords: [String]) -> Bool {
        let low = name.lowercased()
        return keywords.contains { low.contains($0) }
    }
}

private struct ProductDetailSheet: View {
    let product: VanityProductRecord
    let onMarkRunningLow: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            GlossyBeautyTokenView(token: GlossyBeautyToken.forStep(title: product.name), size: 76)
            Text(product.name)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(MirrieTheme.ink)
                .multilineTextAlignment(.center)

            HStack(spacing: 8) {
                Text("Used in Active Cycle")
                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                    .foregroundStyle(MirrieTheme.electricMatchaLip)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(MirrieTheme.mintTint, in: Capsule())

                Text(product.name.lowercased().contains("retinol") ? "Avoid AHA same night" : "Barrier-Friendly ✓")
                    .font(.system(.caption2, design: .rounded).weight(.heavy))
                    .foregroundStyle(MirrieTheme.sorbetRoseLip)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(MirrieTheme.blush, in: Capsule())
            }

            Spacer()

            Button("Running Low 🛒 — Add to Restock", action: onMarkRunningLow)
                .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, minHeight: 56))
        }
        .padding(24)
        .background(MirrieTheme.background.ignoresSafeArea())
    }
}

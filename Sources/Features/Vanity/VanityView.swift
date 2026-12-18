import SwiftData
import SwiftUI

/// Vanity Shelf & Restock List in serene cloud-white Lovi styling.
struct VanityView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \VanityProductRecord.name) private var products: [VanityProductRecord]
    @Query(sort: \ShoppingItemRecord.name) private var shoppingItems: [ShoppingItemRecord]

    @Namespace private var tabNamespace
    @State private var selectedTab: Int = 0 // 0: My Shelf, 1: Restock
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
        return "Mirrie Restock List\n" + (lines.isEmpty ? "All stocked up." : lines.joined(separator: "\n"))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                // Header
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Vanity")
                            .font(.system(size: 28, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                        Text("\(products.count) products tracked · PAO & clash safe")
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                    }
                    Spacer()
                    if selectedTab == 1 {
                        ShareLink(item: shareListText) {
                            Label("Export", systemImage: "square.and.arrow.up")
                                .font(.system(size: 13.5, weight: .medium, design: .default))
                                .foregroundStyle(MirrieTheme.ink)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.white, in: Capsule())
                                .overlay(Capsule().strokeBorder(Color.black.opacity(0.06), lineWidth: 0.75))
                        }
                    }
                }

                // Smooth segmented pill switcher (My Shelf | Restock)
                HStack(spacing: 4) {
                    segmentButton(title: "My Shelf (\(products.count))", index: 0, id: "vanity.tab.shelf")
                    segmentButton(title: "Restock (\(shoppingItems.filter { !$0.isChecked }.count))", index: 1, id: "vanity.tab.restock")
                }
                .padding(4)
                .background(MirrieTheme.mistInset, in: Capsule())

                if selectedTab == 0 {
                    shelfContent
                } else {
                    restockContent
                }
            }
            .padding(.horizontal, MirrieTheme.outerPadding)
            .padding(.top, 14)
            .padding(.bottom, 118)
        }
        .background(MirrieTheme.cloudCanvas.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("screen.vanity")
        .sheet(item: $selectedProduct) { item in
            productDetailSheet(item)
        }
    }

    private func segmentButton(title: String, index: Int, id: String) -> some View {
        let isSelected = selectedTab == index
        return Button {
            SoundAndHapticsEngine.shared.tap(.tick)
            withAnimation(MirrieTheme.Motion.snappy) { selectedTab = index }
        } label: {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .medium, design: .default))
                .monospacedDigit()
                .foregroundStyle(isSelected ? MirrieTheme.ink : MirrieTheme.inkSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background {
                    if isSelected {
                        Capsule(style: .continuous)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
                            .matchedGeometryEffect(id: "vanityTab", in: tabNamespace)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    private var shelfContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            if shelfGroups.isEmpty {
                Tactile3DCard(cornerRadius: 22, padding: 20) {
                    VStack(spacing: 10) {
                        LuminousPearlView(mode: .calm, size: 54)
                        Text("Your vanity shelf is clear")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .foregroundStyle(MirrieTheme.ink)
                        Text("Scan a bottle or import a saved video to track PAO freshness and active pairings.")
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }
            } else {
                ForEach(shelfGroups, id: \.0) { groupTitle, items in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(groupTitle)
                            .font(.system(size: 14, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .padding(.leading, 4)

                        VStack(spacing: 10) {
                            ForEach(items) { product in
                                Button {
                                    selectedProduct = product
                                } label: {
                                    productRow(product)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
    }

    private func productRow(_ product: VanityProductRecord) -> some View {
        let hasWarning = !product.conflictTags.isEmpty
        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(MirrieTheme.mistInset)
                    .frame(width: 52, height: 52)
                GlossyBeautyTokenView(
                    token: GlossyBeautyToken.forStep(title: product.name, family: nil),
                    size: 34
                )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.system(size: 15.5, weight: .medium, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    Text(product.routineTitle.isEmpty ? product.category.title : product.routineTitle)
                        .font(.system(size: 13, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("·")
                        .foregroundStyle(MirrieTheme.inkSecondary.opacity(0.5))

                    Text("6M PAO")
                        .font(.system(size: 12, weight: .medium, design: .default))
                        .monospacedDigit()
                        .foregroundStyle(MirrieTheme.sageFit)
                }
            }

            Spacer(minLength: 6)

            Text(hasWarning ? "Watch" : "Safe")
                .font(.system(size: 12, weight: .medium, design: .default))
                .foregroundStyle(hasWarning ? MirrieTheme.coralCaution : MirrieTheme.sageFit)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(hasWarning ? MirrieTheme.coralTint : MirrieTheme.sageTint, in: Capsule())
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.04), lineWidth: 0.75)
                }
                .shadow(color: MirrieTheme.cardShadow, radius: 12, y: 4)
        }
    }

    private var restockContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            if groupedShopping.isEmpty {
                Tactile3DCard(cornerRadius: 22, padding: 20) {
                    Text("Everything on your shelf is stocked.")
                        .font(.system(size: 15, weight: .medium, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            } else {
                ForEach(groupedShopping, id: \.0) { groupTitle, items in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(groupTitle)
                            .font(.system(size: 14, weight: .medium, design: .default))
                            .foregroundStyle(MirrieTheme.inkSecondary)
                            .padding(.leading, 4)

                        VStack(spacing: 8) {
                            ForEach(items) { item in
                                Button {
                                    SoundAndHapticsEngine.shared.tap(.pop)
                                    withAnimation(MirrieTheme.Motion.snappy) {
                                        item.isChecked.toggle()
                                        try? context.save()
                                    }
                                } label: {
                                    HStack(spacing: 14) {
                                        ZStack {
                                            Circle()
                                                .fill(item.isChecked ? MirrieTheme.iris : Color.clear)
                                                .frame(width: 24, height: 24)
                                                .overlay {
                                                    Circle()
                                                        .strokeBorder(item.isChecked ? MirrieTheme.iris : Color(hex: 0xC5C5CE), lineWidth: 1.75)
                                                }
                                            if item.isChecked {
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 11, weight: .bold))
                                                    .foregroundStyle(.white)
                                            }
                                        }
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.name)
                                                .font(.system(size: 15.5, weight: .medium, design: .default))
                                                .foregroundStyle(item.isChecked ? MirrieTheme.inkSecondary : MirrieTheme.ink)
                                                .strikethrough(item.isChecked)
                                            if !item.note.isEmpty {
                                                Text(item.note)
                                                    .font(.system(size: 13, weight: .regular, design: .default))
                                                    .foregroundStyle(MirrieTheme.inkSecondary)
                                            }
                                        }
                                        Spacer()
                                    }
                                    .padding(14)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .strokeBorder(Color.black.opacity(0.04), lineWidth: 0.75)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
    }

    private func productDetailSheet(_ product: VanityProductRecord) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                GlossyBeautyTokenView(token: GlossyBeautyToken.forStep(title: product.name, family: nil), size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.name)
                        .font(.system(size: 19, weight: .semibold, design: .default))
                        .foregroundStyle(MirrieTheme.ink)
                    Text(product.category.title)
                        .font(.system(size: 14, weight: .regular, design: .default))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                }
                Spacer()
                Tactile3DCircleButton(systemImage: "xmark", size: 36) {
                    selectedProduct = nil
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Pairing Status")
                    .font(.system(size: 13, weight: .semibold, design: .default))
                    .foregroundStyle(MirrieTheme.ink)
                Text(product.conflictTags.isEmpty
                     ? "Pairs safely with your current routine steps."
                     : "Space away from: \(product.conflictTags.joined(separator: ", ")).")
                    .font(.system(size: 14.5, weight: .regular, design: .default))
                    .foregroundStyle(MirrieTheme.inkSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(MirrieTheme.mistInset, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            Button("Add to Restock List") {
                let item = ShoppingItemRecord(name: product.name, routineTitle: product.routineTitle, note: "Refill from Vanity", isRestock: true)
                context.insert(item)
                try? context.save()
                selectedProduct = nil
                selectedTab = 1
            }
            .buttonStyle(Tactile3DButtonStyle(variant: .primary))

            Spacer()
        }
        .padding(22)
        .background(Color.white.ignoresSafeArea())
        .presentationDetents([.medium])
    }

    private func matches(_ text: String, _ terms: [String]) -> Bool {
        let low = text.lowercased()
        return terms.contains(where: { low.contains($0) })
    }
}

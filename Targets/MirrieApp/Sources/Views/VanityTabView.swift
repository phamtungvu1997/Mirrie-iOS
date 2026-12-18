import MirrieCore
import SwiftData
import SwiftUI

struct VanityTabView: View {
    @Bindable var appState: AppState
    @Query(sort: \VanityProduct.name) private var products: [VanityProduct]

    @State private var firstMixID: UUID? = nil
    @State private var secondMixID: UUID? = nil

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("3D FROSTED CABINET")
                            .font(PeachGlazeTypography.monoMetric(11, weight: .bold))
                            .tracking(1.4)
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        Text("Your Vanity Shelf")
                            .font(PeachGlazeTypography.editorialHeadline(27))
                            .tracking(-0.4)
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                    }
                    Spacer()
                    Sculpted3DIconOrb(glyph: .bottle, size: 48)
                }

                // Layer 2 Products Tonight Mixer
                mixerCard

                // Frosted Bottle Grid with PAO Rings
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(products) { product in
                        productCard(product)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 108)
        }
        .onAppear {
            if firstMixID == nil, products.count >= 2 {
                firstMixID = products[0].id
                secondMixID = products[1].id
            }
        }
    }

    private var mixerCard: some View {
        let pA = products.first(where: { $0.id == firstMixID }) ?? products.first
        let pB = products.first(where: { $0.id == secondMixID }) ?? products.dropFirst().first
        let results: [IngredientInteraction] = {
            guard let pA, let pB else { return [] }
            return appState.engine.checkTwoProducts(
                productA: "\(pA.name) \(pA.keyActive ?? "")",
                productB: "\(pB.name) \(pB.keyActive ?? "")"
            )
        }()

        return FrostedIridescentCard(cornerRadius: 26, padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                Text("LAYER 2 PRODUCTS TONIGHT")
                    .font(PeachGlazeTypography.monoMetric(10, weight: .bold))
                    .foregroundStyle(PeachGlazePalette.softSpecularRose)

                if let pA, let pB {
                    HStack(spacing: 8) {
                        Text(pA.name)
                            .font(PeachGlazeTypography.controlLabel(12))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            .lineLimit(1)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(PeachGlazePalette.darkAubergine.opacity(0.75), in: Capsule())
                        Text("+")
                            .font(PeachGlazeTypography.monoMetric(13, weight: .bold))
                            .foregroundStyle(PeachGlazePalette.peachRoseGlaze)
                        Text(pB.name)
                            .font(PeachGlazeTypography.controlLabel(12))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            .lineLimit(1)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(PeachGlazePalette.darkAubergine.opacity(0.75), in: Capsule())
                    }

                    if let top = results.first {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: top.severity == .synergy ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                                .foregroundStyle(top.severity == .synergy ? PeachGlazePalette.glazeIridescentSafe : PeachGlazePalette.glazeAmberCaution)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(top.summary)
                                    .font(PeachGlazeTypography.bodyCopy(12))
                                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                                Text(top.recommendation)
                                    .font(PeachGlazeTypography.bodyCopy(11))
                                    .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                            }
                        }
                    } else {
                        Label("Safe to layer together tonight.", systemImage: "checkmark.seal.fill")
                            .font(PeachGlazeTypography.controlLabel(13))
                            .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                    }
                }
            }
        }
    }

    private func productCard(_ product: VanityProduct) -> some View {
        let isPicked = product.id == firstMixID || product.id == secondMixID
        return Button {
            if firstMixID == product.id {
                firstMixID = secondMixID
                secondMixID = nil
            } else if secondMixID == product.id {
                secondMixID = nil
            } else if firstMixID == nil {
                firstMixID = product.id
            } else {
                secondMixID = product.id
            }
        } label: {
            FrostedIridescentCard(cornerRadius: 24, padding: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Sculpted3DIconOrb(
                            glyph: product.domain == .nails ? .nailDome : .bottle,
                            size: 40,
                            accent: isPicked ? PeachGlazePalette.softSpecularRose : PeachGlazePalette.peachRoseGlaze
                        )
                        Spacer()
                        // PAO Freshness Ring
                        ZStack {
                            Circle()
                                .stroke(PeachGlazePalette.softSpecularRose.opacity(0.18), lineWidth: 3)
                            Circle()
                                .trim(from: 0, to: product.paoRemainingFraction)
                                .stroke(PeachGlazePalette.peachRoseGlaze, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text("\(product.paoMonths)M")
                                .font(PeachGlazeTypography.monoMetric(9, weight: .bold))
                                .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        }
                        .frame(width: 34, height: 34)
                    }

                    Text(product.name)
                        .font(PeachGlazeTypography.controlLabel(14))
                        .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack {
                        Text(product.brand)
                            .font(PeachGlazeTypography.bodyCopy(11))
                            .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                        Spacer()
                        if let conc = product.concentration {
                            Text(conc)
                                .font(PeachGlazeTypography.monoMetric(10))
                                .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

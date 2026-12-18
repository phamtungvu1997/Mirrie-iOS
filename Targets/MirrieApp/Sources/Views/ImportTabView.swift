import MirrieCore
import SwiftData
import SwiftUI

struct ImportTabView: View {
    @Bindable var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query private var vanityProducts: [VanityProduct]

    @State private var urlInput: String = "https://www.tiktok.com/@glowlab/video/741234567890"
    @State private var captionOrINCI: String = "1. Amino Cleanser\n2. Glycolic Acid 7% Toner\n3. Retinal 0.1% Night Serum\n4. Triple Ceramide Cream"
    @State private var parsedPreview: ParsedVideoRoutine? = nil
    @State private var savedBanner: String? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                Text("Social Import & INCI Lab")
                    .font(PeachGlazeTypography.editorialHeadline(27))
                    .tracking(-0.4)
                    .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)

                // 2-step Share Sheet Guide
                FrostedIridescentCard(cornerRadius: 24, padding: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("1-TAP TIKTOK & REELS SHARE SHEET")
                            .font(PeachGlazeTypography.monoMetric(10, weight: .bold))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        HStack(spacing: 12) {
                            guidePill("1", "Tap Share on any video")
                            guidePill("2", "Choose Mirrie Glaze")
                        }
                    }
                }

                // Paste URL / INCI Card
                FrostedIridescentCard(cornerRadius: 26, padding: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Video URL")
                            .font(PeachGlazeTypography.monoMetric(11))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        TextField("Paste TikTok, Reel, or Short URL", text: $urlInput)
                            .font(PeachGlazeTypography.bodyCopy(14))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            .padding(12)
                            .background(PeachGlazePalette.darkAubergine.opacity(0.65), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                        Text("Caption or Raw INCI List")
                            .font(PeachGlazeTypography.monoMetric(11))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                        TextEditor(text: $captionOrINCI)
                            .scrollContentBackground(.hidden)
                            .font(PeachGlazeTypography.bodyCopy(13))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            .frame(height: 92)
                            .padding(10)
                            .background(PeachGlazePalette.darkAubergine.opacity(0.65), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                        SculptedPeachGlazeButton("Decode & Check Clashes", systemImage: "wand.and.stars") {
                            Task {
                                let result = await appState.extractionClient.extractRoutine(
                                    urlString: urlInput,
                                    caption: captionOrINCI
                                )
                                withAnimation(.spring(response: 0.36, dampingFraction: 0.8)) {
                                    parsedPreview = result
                                    savedBanner = nil
                                }
                            }
                        }
                    }
                }

                if let preview = parsedPreview {
                    previewCard(preview)
                }

                if let savedBanner {
                    Text(savedBanner)
                        .font(PeachGlazeTypography.controlLabel(13))
                        .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 108)
        }
    }

    private func guidePill(_ num: String, _ text: String) -> some View {
        HStack(spacing: 8) {
            Text(num)
                .font(PeachGlazeTypography.monoMetric(11, weight: .bold))
                .foregroundStyle(PeachGlazePalette.darkAubergine)
                .frame(width: 22, height: 22)
                .background(PeachGlazePalette.peachRoseGlaze, in: Circle())
            Text(text)
                .font(PeachGlazeTypography.bodyCopy(12))
                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func previewCard(_ preview: ParsedVideoRoutine) -> some View {
        let matchedCount = preview.steps.filter { step in
            guard let active = step.activeIngredient?.lowercased() else { return false }
            return vanityProducts.contains { ($0.keyActive ?? "").lowercased() == active }
        }.count

        return FrostedIridescentCard(cornerRadius: 26, padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(preview.title)
                        .font(PeachGlazeTypography.editorialTitle(20))
                        .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                    Spacer()
                    Text(preview.platform)
                        .font(PeachGlazeTypography.monoMetric(11))
                        .foregroundStyle(PeachGlazePalette.softSpecularRose)
                }

                // Shelf Match Banner
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                    Text("Shelf Match: You already own \(matchedCount) of \(preview.steps.count) key actives on your vanity.")
                        .font(PeachGlazeTypography.bodyCopy(12))
                        .foregroundStyle(PeachGlazePalette.glazeIridescentSafe)
                }
                .padding(10)
                .background(PeachGlazePalette.glazeIridescentSafe.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                ForEach(preview.report.interactions) { interaction in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: interaction.severity == .synergy ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(interaction.severity == .synergy ? PeachGlazePalette.glazeIridescentSafe : PeachGlazePalette.glazeAmberCaution)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(interaction.ingredientA) + \(interaction.ingredientB)")
                                .font(PeachGlazeTypography.controlLabel(13))
                                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            Text(interaction.recommendation)
                                .font(PeachGlazeTypography.bodyCopy(12))
                                .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                        }
                    }
                }

                SculptedPeachGlazeButton("Save to Routine Deck", systemImage: "plus.circle.fill") {
                    let routine = Routine(
                        title: preview.title,
                        domain: preview.domain,
                        timeSlot: preview.timeSlot,
                        sourcePlatform: preview.platform,
                        sourceURLString: urlInput,
                        creatorHandle: preview.creatorHandle
                    )
                    routine.steps = preview.steps.map { d in
                        RoutineStep(
                            orderIndex: d.order,
                            title: d.title,
                            productName: d.productName,
                            dosage: d.dosage,
                            activeIngredient: d.activeIngredient,
                            concentration: d.concentration,
                            waitSeconds: d.waitSeconds,
                            notes: d.notes,
                            routine: routine
                        )
                    }
                    modelContext.insert(routine)
                    modelContext.insert(VideoImportRecord(sourceURLString: urlInput, platform: preview.platform, rawCaption: captionOrINCI, resolvedRoutineID: routine.id))
                    try? modelContext.save()
                    savedBanner = "Saved \(preview.steps.count) steps to your Routine deck."
                }
            }
        }
    }
}

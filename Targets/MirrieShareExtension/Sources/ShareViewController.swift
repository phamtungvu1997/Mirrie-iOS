import MirrieCore
import SwiftData
import SwiftUI
import UIKit
import UniformTypeIdentifiers

@objc(ShareViewController)
public final class ShareViewController: UIViewController {
    private var hostingController: UIHostingController<ShareExtensionView>?

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0x1C / 255.0, green: 0x06 / 255.0, blue: 0x26 / 255.0, alpha: 1.0)

        let rootView = ShareExtensionView(
            onLoadSharedContent: { [weak self] in
                await self?.extractSharedPayload() ?? ("https://www.tiktok.com/@glowlab/video/demo", "1. Glycolic Acid 7% Toner\n2. Retinal 0.1% Serum\n3. Ceramide Cream")
            },
            onDismiss: { [weak self] in
                self?.extensionContext?.completeRequest(returningItems: nil)
            }
        )

        let host = UIHostingController(rootView: rootView)
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        host.didMove(toParent: self)
        self.hostingController = host
    }

    private func extractSharedPayload() async -> (url: String?, text: String) {
        guard let items = extensionContext?.inputItems as? [NSExtensionItem] else {
            return (nil, "")
        }
        var foundURL: String? = nil
        var foundText: String = ""

        for item in items {
            if let attr = item.attributedContentText?.string, !attr.isEmpty {
                foundText += attr + "\n"
            }
            for provider in item.attachments ?? [] {
                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                    if let url = try? await provider.loadItem(forTypeIdentifier: UTType.url.identifier) as? URL {
                        foundURL = url.absoluteString
                    }
                } else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                    if let text = try? await provider.loadItem(forTypeIdentifier: UTType.plainText.identifier) as? String {
                        foundText += text + "\n"
                    }
                }
            }
        }
        return (foundURL, foundText.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}

private struct ShareExtensionView: View {
    let onLoadSharedContent: () async -> (url: String?, text: String)
    let onDismiss: () -> Void

    @State private var parsed: ParsedVideoRoutine? = nil
    @State private var saved = false

    private let engine = IngredientAndRoutineEngine()

    var body: some View {
        VelvetStudioScreen(warmth: 0.13, animateDrift: false) {
            VStack(spacing: 16) {
                HStack {
                    Sculpted3DIconOrb(glyph: .monogramM, size: 42)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(BrandConfig.appName) Share Glaze")
                            .font(PeachGlazeTypography.editorialTitle(20))
                            .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                        Text("1-Tap Video Routine Decoder")
                            .font(PeachGlazeTypography.monoMetric(11))
                            .foregroundStyle(PeachGlazePalette.softSpecularRose)
                    }
                    Spacer()
                    Button("Close", action: onDismiss)
                        .font(PeachGlazeTypography.controlLabel(13))
                        .foregroundStyle(PeachGlazePalette.plumSecondaryInk)
                }

                if let parsed {
                    FrostedIridescentCard(cornerRadius: 24, padding: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(parsed.title)
                                .font(PeachGlazeTypography.controlLabel(16))
                                .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                            Text("\(parsed.steps.count) steps · \(parsed.report.hasClashes ? "Active clash caught" : "Barrier safe")")
                                .font(PeachGlazeTypography.monoMetric(12))
                                .foregroundStyle(parsed.report.hasClashes ? PeachGlazePalette.glazeAmberCaution : PeachGlazePalette.glazeIridescentSafe)
                            ForEach(parsed.steps.prefix(4)) { step in
                                HStack {
                                    Text("0\(step.order)")
                                        .font(PeachGlazeTypography.monoMetric(11))
                                        .foregroundStyle(PeachGlazePalette.softSpecularRose)
                                    Text(step.productName)
                                        .font(PeachGlazeTypography.bodyCopy(13))
                                        .foregroundStyle(PeachGlazePalette.pearlPrimaryInk)
                                        .lineLimit(1)
                                    Spacer()
                                }
                            }
                        }
                    }

                    SculptedPeachGlazeButton(saved ? "Saved to Mirrie!" : "Save Routine to App Group", systemImage: "checkmark.circle.fill") {
                        saveToSharedContainer(parsed)
                        saved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            onDismiss()
                        }
                    }
                } else {
                    ProgressView()
                        .tint(PeachGlazePalette.peachRoseGlaze)
                }
                Spacer()
            }
            .padding(20)
        }
        .environment(\.peachGlazeMetalEnabled, false)
        .task {
            let payload = await onLoadSharedContent()
            parsed = engine.parseSocialCaption(urlString: payload.url, caption: payload.text)
        }
    }

    private func saveToSharedContainer(_ parsed: ParsedVideoRoutine) {
        guard let container = try? MirrieModelContainer.makeShared() else { return }
        let context = ModelContext(container)
        let routine = Routine(
            title: parsed.title,
            domain: parsed.domain,
            timeSlot: parsed.timeSlot,
            sourcePlatform: parsed.platform,
            creatorHandle: parsed.creatorHandle
        )
        routine.steps = parsed.steps.map { d in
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
        context.insert(routine)
        try? context.save()
    }
}

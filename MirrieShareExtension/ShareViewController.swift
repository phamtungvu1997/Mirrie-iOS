import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Screen 18 (Real Extension) — TikTok / IG Native iOS Share Sheet Drawer.
/// Uses crash-proof SharedContainer + APPLICATION_EXTENSION_API_ONLY=YES safe openURL handoff.
final class ShareViewController: UIViewController {
    private let model = ShareImportModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        let root = ShareImportView(
            model: model,
            onOpen: { [weak self] in self?.saveAndOpen() },
            onSave: { [weak self] in self?.saveOnly() },
            onCancel: { [weak self] in self?.cancel() }
        )
        let host = UIHostingController(rootView: root)
        host.view.backgroundColor = .clear
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        host.didMove(toParent: self)
        loadSharedItems()
    }

    private func loadSharedItems() {
        let items = (extensionContext?.inputItems as? [NSExtensionItem]) ?? []
        for item in items {
            for provider in item.attachments ?? [] {
                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                    provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { [weak self] value, _ in
                        if let url = value as? URL {
                            DispatchQueue.main.async {
                                self?.model.urlString = url.absoluteString
                            }
                        }
                    }
                } else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                    provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { [weak self] value, _ in
                        if let text = value as? String {
                            DispatchQueue.main.async {
                                self?.model.caption = text
                            }
                        }
                    }
                }
            }
        }
    }

    private func saveAndOpen() {
        let pending = PendingImport(urlString: model.urlString, text: model.caption, source: "share-extension")
        SharedAppGroupStore.enqueue(pending)
        if let deepLink = SharedAppGroupStore.importDeepLink(for: pending) {
            extensionContext?.open(deepLink) { [weak self] _ in
                self?.extensionContext?.completeRequest(returningItems: nil)
            }
        } else {
            extensionContext?.completeRequest(returningItems: nil)
        }
    }

    private func saveOnly() {
        let pending = PendingImport(urlString: model.urlString, text: model.caption, source: "share-extension")
        SharedAppGroupStore.enqueue(pending)
        extensionContext?.completeRequest(returningItems: nil)
    }

    private func cancel() {
        extensionContext?.cancelRequest(withError: NSError(domain: "com.mirrie.share", code: 0))
    }
}

@Observable
final class ShareImportModel {
    var urlString: String? = "https://www.tiktok.com/@silk.press.sam/video/741908"
    var caption: String = "4-Step Hair Gloss Routine"
}

private struct ShareImportView: View {
    @Bindable var model: ShareImportModel
    let onOpen: () -> Void
    let onSave: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack {
            Spacer()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("✨ 4-Step Hair Gloss Routine Ready!")
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(Color(red: 0.07, green: 0.08, blue: 0.13))
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 30, height: 30)
                            .background(Color.black.opacity(0.06), in: Circle())
                    }
                }

                Text(model.urlString ?? model.caption)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Button(action: onOpen) {
                    Text("SAVE TO MIRRIE")
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(red: 0.133, green: 0.604, blue: 0.208))
                                    .offset(y: 4)
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(red: 0.196, green: 0.843, blue: 0.294))
                            }
                        )
                        .padding(.bottom, 4)
                }
                .buttonStyle(.plain)

                Button("Save for Later", action: onSave)
                    .font(.system(.caption, design: .rounded).weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.65), lineWidth: 1.5)
            )
            .padding(16)
        }
    }
}

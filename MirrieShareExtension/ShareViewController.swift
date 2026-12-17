import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// com.apple.share-services extension: receives a TikTok / Instagram / YouTube / Safari URL or
/// caption, saves it to the shared App Group store and offers a 1-tap mirrie://import deep link.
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
        let caption = items.compactMap { $0.attributedContentText?.string }.joined(separator: "\n")
        if !caption.isEmpty { model.receive(caption) }
        let providers = items.flatMap { $0.attachments ?? [] }
        if providers.isEmpty {
            model.finishLoading()
            return
        }
        model.expect(providers.count)
        for provider in providers {
            ShareItemLoader.load(from: provider) { [weak self] value in
                Task { @MainActor in
                    self?.model.receive(value)
                    self?.model.providerFinished()
                }
            }
        }
    }

    private func makePending() -> PendingImport? {
        guard model.hasContent else { return nil }
        return PendingImport(urlString: model.url, text: model.text, source: "share-extension")
    }

    private func saveOnly() {
        if let item = makePending() { SharedAppGroupStore.enqueue(item) }
        extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }

    private func saveAndOpen() {
        guard let item = makePending() else { cancel(); return }
        SharedAppGroupStore.enqueue(item)
        if let url = SharedAppGroupStore.importDeepLink(for: item) {
            openHostApp(url)
        }
        extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }

    private func cancel() {
        extensionContext?.cancelRequest(withError: NSError(domain: "com.mirrie.share", code: NSUserCancelledError))
    }

    /// Walks the responder chain to the host UIApplication to open mirrie://import.
    private func openHostApp(_ url: URL) {
        var responder: UIResponder? = self
        while let current = responder {
            if let application = current as? UIApplication {
                application.open(url, options: [:], completionHandler: nil)
                return
            }
            responder = current.next
        }
    }
}

/// Loads strings from NSItemProviders off the main actor and hands back Sendable values.
enum ShareItemLoader {
    static func load(from provider: NSItemProvider, completion: @escaping @Sendable (String?) -> Void) {
        let candidates = [UTType.url.identifier, UTType.plainText.identifier, UTType.text.identifier]
        guard let type = candidates.first(where: { provider.hasItemConformingToTypeIdentifier($0) }) else {
            completion(nil)
            return
        }
        provider.loadItem(forTypeIdentifier: type, options: nil) { item, _ in
            completion(ShareItemLoader.string(from: item))
        }
    }

    static func string(from item: (any NSSecureCoding)?) -> String? {
        if let url = item as? URL { return url.absoluteString }
        if let text = item as? String { return text }
        if let data = item as? Data { return String(data: data, encoding: .utf8) }
        if let attributed = item as? NSAttributedString { return attributed.string }
        return nil
    }
}

@MainActor
@Observable
final class ShareImportModel {
    var url: String?
    var text = ""
    var isLoading = true
    private var pending = 0

    var hasContent: Bool { url != nil || !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var platformName: String {
        guard let url, let parsed = URL(string: url) else { return "Caption" }
        switch SharePlatform.detect(parsed) {
        case .tiktok: return "TikTok"
        case .instagram: return "Instagram Reel"
        case .youtube: return "YouTube Short"
        case .web: return "Web link"
        }
    }

    func expect(_ count: Int) { pending = count }

    func providerFinished() {
        pending -= 1
        if pending <= 0 { isLoading = false }
    }

    func finishLoading() { isLoading = false }

    func receive(_ value: String?) {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return }
        if url == nil, let detected = Self.firstURL(in: value) {
            url = detected
            let remainder = value.replacingOccurrences(of: detected, with: "").trimmingCharacters(in: .whitespacesAndNewlines)
            if !remainder.isEmpty && !text.contains(remainder) { text += (text.isEmpty ? "" : "\n") + remainder }
        } else if !text.contains(value) && value != url {
            text += (text.isEmpty ? "" : "\n") + value
        }
    }

    static func firstURL(in text: String) -> String? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return detector.firstMatch(in: text, options: [], range: range)?.url?.absoluteString
    }
}

enum SharePlatform {
    case tiktok, instagram, youtube, web

    static func detect(_ url: URL) -> SharePlatform {
        let host = (url.host ?? "").lowercased()
        if host.contains("tiktok") { return .tiktok }
        if host.contains("instagram") { return .instagram }
        if host.contains("youtube") || host.contains("youtu.be") { return .youtube }
        return .web
    }
}

struct ShareImportView: View {
    let model: ShareImportModel
    let onOpen: () -> Void
    let onSave: () -> Void
    let onCancel: () -> Void

    private let accent = Color(red: 0.11, green: 0.69, blue: 0.965)

    var body: some View {
        VStack {
            Spacer()
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("mirrie")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [accent, Color(red: 1, green: 0.42, blue: 0.545)], startPoint: .leading, endPoint: .trailing))
                    Spacer()
                    Button("Cancel", action: onCancel)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                if model.isLoading {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Reading what you shared…")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                } else if model.hasContent {
                    Label(model.platformName, systemImage: "sparkles")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(accent)
                    Text(model.url ?? "")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    if !model.text.isEmpty {
                        Text(model.text)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .lineLimit(5)
                    }
                    Text("Mirrie will turn this into ordered steps, timers, a clash check and a restock list.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                    Button(action: onOpen) {
                        Text("Import & Open Mirrie")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(accent))
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(accent.opacity(0.6)).offset(y: 4))
                    }
                    Button(action: onSave) {
                        Text("Save for later")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                    }
                } else {
                    Text("Nothing to import here — try sharing a TikTok, Reel or Short link.")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
            }
            .padding(22)
            .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(Color(uiColor: .systemBackground)))
            .padding(12)
        }
    }
}

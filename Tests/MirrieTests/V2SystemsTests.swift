import Foundation
import Testing
@testable import Mirrie

@Suite("V2 Systems — Clipboard, SharedContainer & Share Handoff")
struct V2SystemsTests {
    @Test("Detects TikTok, Instagram Reel, and YouTube Shorts clipboard URLs")
    func detectsSocialClipboardLinks() {
        let tt = ClipboardLinkDetector.parse(string: "https://www.tiktok.com/@dermdoctor/video/741908")
        #expect(tt?.platform == .tiktok)
        #expect(tt?.creatorHandle == "@dermdoctor")
        #expect(tt?.isLiveClipboard == true)

        let ig = ClipboardLinkDetector.parse(string: "https://www.instagram.com/reel/C8x1234/")
        #expect(ig?.platform == .instagram)

        let yt = ClipboardLinkDetector.parse(string: "https://youtube.com/shorts/abc123")
        #expect(yt?.platform == .youtubeShorts)

        let nonSocial = ClipboardLinkDetector.parse(string: "https://apple.com")
        #expect(nonSocial == nil)
    }

    @Test("SharedContainer safely persists and loads JSON without App Group provisioning")
    func sharedContainerRoundTrip() {
        struct Payload: Codable, Equatable { let streak: Int; let note: String }
        let sample = Payload(streak: 15, note: "V2 Liquid Glass")
        SharedContainer.save(sample, to: "v2-test-payload.json")
        let loaded = SharedContainer.load(Payload.self, from: "v2-test-payload.json")
        #expect(loaded == sample)
    }

    @Test("Share Extension pending import deep link round-trips cleanly")
    func shareExtensionDeepLinkRoundTrip() {
        let pending = PendingImport(urlString: "https://www.tiktok.com/@silk.press.sam/video/123", text: "4-Step Hair Gloss Routine")
        let url = SharedAppGroupStore.importDeepLink(for: pending)
        #expect(url != nil)
        let parsed = url.flatMap { SharedAppGroupStore.parseImportDeepLink($0) }
        #expect(parsed?.urlString == pending.urlString)
        #expect(parsed?.text == pending.text)
    }
}

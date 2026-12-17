import Foundation
import UIKit

/// Detects copied TikTok, Instagram Reels, or YouTube Shorts links from UIPasteboard for the
/// Screen 09 Magic Launcher smart pill, with a clean fallback preview when clipboard is empty.
struct ClipboardLinkSuggestion: Equatable, Sendable {
    let displayTitle: String
    let urlString: String
    let creatorHandle: String
    let platform: SocialPlatform
    let isLiveClipboard: Bool

    static let demoFallback = ClipboardLinkSuggestion(
        displayTitle: "Paste copied TikTok link from @dermdoctor",
        urlString: "https://www.tiktok.com/@dermdoctor/video/7419082311",
        creatorHandle: "@dermdoctor",
        platform: .tiktok,
        isLiveClipboard: false
    )
}

enum ClipboardLinkDetector {
    /// Pure parser (unit-testable without UIPasteboard).
    static func parse(string: String?) -> ClipboardLinkSuggestion? {
        guard let raw = string?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return nil
        }
        let lower = raw.lowercased()
        let platform: SocialPlatform
        let platformLabel: String
        if lower.contains("tiktok.com") || lower.contains("vm.tiktok") {
            platform = .tiktok
            platformLabel = "TikTok"
        } else if lower.contains("instagram.com") || lower.contains("instagr.am") {
            platform = .instagram
            platformLabel = "IG Reel"
        } else if lower.contains("youtube.com/shorts") || lower.contains("youtu.be") {
            platform = .youtubeShorts
            platformLabel = "YouTube Short"
        } else {
            return nil
        }

        let handle = extractHandle(from: raw) ?? "@creator"
        return ClipboardLinkSuggestion(
            displayTitle: "Paste copied \(platformLabel) link from \(handle)",
            urlString: raw,
            creatorHandle: handle,
            platform: platform,
            isLiveClipboard: true
        )
    }

    @MainActor
    static func currentSuggestion() -> ClipboardLinkSuggestion {
        if UIPasteboard.general.hasURLs || UIPasteboard.general.hasStrings,
           let parsed = parse(string: UIPasteboard.general.string) {
            return parsed
        }
        return .demoFallback
    }

    private static func extractHandle(from text: String) -> String? {
        guard let atIdx = text.firstIndex(of: "@") else { return nil }
        let rest = text[atIdx...]
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "@._"))
        var handle = ""
        for ch in rest {
            if ch.unicodeScalars.allSatisfy({ allowed.contains($0) }) {
                handle.append(ch)
            } else {
                break
            }
        }
        return handle.count > 1 ? handle : nil
    }
}

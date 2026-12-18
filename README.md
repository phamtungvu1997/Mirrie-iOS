# Mirrie — Peach Glaze 3D (Flagship iOS 18+ & Extraction Microservice)

Native iOS 18+ Swift 6 application (`SwiftUI`, `SwiftData`, `Metal ShaderLibrary`, `SuperwallKit`, `RevenueCat`, `WidgetKit`, `ActivityKit`) and TypeScript extraction microservice (`server/`) built in the locked **Peach Glaze 3D** optical system.

## Locked Palette
- **Peach Rose Glaze (Primary):** `#E89382`
- **Soft Specular Rose (Accent):** `#FAD4C8`
- **Deep Plum Violet (Backdrop):** `#3A1045`
- **Dark Aubergine (Secondary):** `#1C0626`

## Targets
- `MirrieApp`: 9-screen sculptural onboarding + luxury paywall + 4-tab floating frosted-iridescent capsule app (`Routine`, `Import`, `Vanity`, `Rhythm`) + Metal shaders (`PeachGlazeShaders.metal`)
- `MirrieShareExtension`: 1-tap TikTok, Instagram Reels, YouTube Shorts & Safari Share Sheet
- `MirrieWidgets`: Interactive Home Screen checklist (`AppIntent`) + Dynamic Island / Lock Screen Live Activity timers
- `MirrieCore` (`Packages/MirrieCore`): Shared Swift 6 package with 60+ skincare active conflict graph, 4-night skin-cycling auto-fixer, hair/nail parsers, SwiftData App Group persistence, and `MonetizationCoordinator`
- `MirrieCoreTests`: 6 automated unit test suites
- `server/`: Hono + Zod TypeScript microservice (`POST /api/v1/extract-routine`, `POST /api/v1/entitlements/claim`)

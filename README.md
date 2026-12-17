# Mirrie — Beauty routines that check themselves ✨

**Mirrie** turns messy TikTok / Instagram / YouTube beauty tutorials and bathroom product shelves into structured, conflict-checked daily **Skincare, Hair and Nail** routines.

* 📸 **Scan & Score (Cal AI-style):** snap your shelf or a label inside an animated corner-lock viewfinder → instant **0–100 Routine Harmony Score** + 3 Beauty Rings (**Hydration, Actives Balance, Barrier Safety**) with 22 dermatology / hair / nail clash rules (Retinol + AHA/BHA, Vitamin C + BPO, missing AM SPF, over-buffing, acetone dehydration, heat without protectant…).
* 🔗 **1-tap Social Import (ReciMe-style):** native Share Extension + clipboard link detection turns any TikTok, Reel, Short or caption into ordered AM / PM / Wash-Day / Nail-Prep steps with timers and a checkable **Vanity & Restock list**.
* 🔥 **Retention engine (Duolingo-style):** tactile 3D lip buttons with rigid haptics + procedural marimba audio, guided player with absorption / cure countdowns, **Glow Streaks**, **Freeze Shields**, shaking **Daily Chests** and a shareable 9:16 **Glow Scorecard**.

## Open & run (Mac)
1. Clone the repo (or download the ZIP).
2. Double-click **`Mirrie.xcodeproj`** (generated and committed by CI on `macos-26` / Xcode 26).
3. Pick any iPhone simulator and press **⌘R**. StoreKit products load from `Mirrie.storekit`, already wired into the shared `Mirrie` scheme.

No terminal, no XcodeGen, no CocoaPods/SPM dependencies.

> **Running on a physical iPhone:** select your team under *Signing & Capabilities* for the `Mirrie`, `MirrieShareExtension` and `MirrieWidgets` targets. To share imports/widget data through the App Group, add the **App Groups** capability with `group.com.mirrie.shared` to all three targets — without it Mirrie automatically falls back to local storage and the Share Extension hands its payload over via the `mirrie://import` deep link.

## Targets
| Target | What it is |
|---|---|
| `Mirrie` | SwiftUI + SwiftData app (iOS 18+, Swift 6 strict concurrency) |
| `MirrieShareExtension` | `com.apple.share-services` extension accepting URLs & text from TikTok / Instagram / Safari |
| `MirrieWidgets` | Home Screen small/medium (3 rings + streak) and Lock Screen circular streak widget → `mirrie://play-next` |
| `MirrieTests` | Swift Testing suites: analyzer (22 rules, caption parsing, timers, auto-fix), StreakEngine (day boundaries, DST, Freeze Shields), ring math, SwiftData persistence, deep links, sound synthesis |

## Project layout
```
Sources/
  App/              MirrieApp (SwiftData container, deep links, --ui-verify-dashboard), RootView
  DesignSystem/     MirrieTheme, Tactile3DButtonStyle, SoundAndHapticsEngine, MirrieMascotView, BeautyRingsView
  Core/             SwiftData models, SmartRoutineAnalyzer, StreakEngine, SharedAppGroupStore, DemoRoutines, StoreKitManager, RoutineRepository
  Features/         Onboarding (8-step funnel + paywall), Home, ScannerAndImport, Player, Vanity
MirrieShareExtension/   MirrieWidgets/   Tests/MirrieTests/
project.yml (XcodeGen source of truth) · Mirrie.storekit · DESIGN_SYSTEM.md
```

## Deep links
* `mirrie://import?url=…&text=…` — open the importer pre-filled (used by the Share Extension)
* `mirrie://play-next` — start the next unfinished routine (used by widgets)
* `mirrie://scan` — open the scanner

## CI
`.github/workflows/ios-verify.yml` runs on **`macos-26`** (Xcode 26): `xcodegen generate` → commits `Mirrie.xcodeproj` back to `main` (`[skip ci]`) → boots a dynamically selected iPhone simulator → `xcodebuild test` → installs & launches the app and captures `01-onboarding.png` and `02-dashboard-rings.png` (launch argument `--ui-verify-dashboard`, Debug only) → uploads screenshots and a zipped Simulator `Mirrie.app` as artifacts.

See **[DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)** for the full UX spec, conversion psychology and the canonical Mobbin references.

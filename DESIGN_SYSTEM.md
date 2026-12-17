# Mirrie V2 Design System — "Apple Design Award: Liquid Glass & Tactile Precision"

## Visual Language
- **Viewport & Grid:** iPhone 16 Pro (393 × 852 pt), iOS 26 safe areas, 20pt outer margins, 16pt inter-card spacing, 20pt internal card padding, continuous squircles (28pt hero containers, 20pt standard cards, 14pt nested controls).
- **Daytime Light Appearance:** Pure Warm Porcelain #F5F5F7, Pure White #FFFFFF surfaces, 0.5pt hairline specular border, whisper-soft ambient shadow (radius: 16, y: 6).
- **Night / PM Routine Auto-Dark Appearance:** Deep OLED Obsidian #000000 / #0C0D10, Charcoal Glass #1C1C1E / #2C2C2E, 0.5pt top-lit specular glass rim.
- **iOS 26 Liquid Glass Chrome:** Floating 3-item Spatial Dock (Today | Center '+' Magic Lens | Vanity), sticky top HUD pills, and Share Extension drawer use .ultraThinMaterial with specular rim.
- **Tactile Precision Micro-Interactions (AppleTactileButtonStyle):** Weighted press (scaleEffect 0.965, brightness -0.03, spring response 0.28 / damping 0.72), ambient-safe procedural AVAudioEngine chimes + CoreHaptics, and numericText() transitions.
- **Apple Fitness Luminous Accent Palette:**
  - Rose Quartz (Primary Brand & Barrier Ring): #FF375F -> #FF6482
  - Aqua Dew (Hydration Ring): #0A84FF -> #5AC8FA
  - Botanical Mint (Actives Balance Ring & Primary CTA): #30D158 -> #63E6BE
  - Warm Amber (Glow Streak): #FF9F0A
  - Cryo Ice Cyan (Freeze Shield): #64D2FF
- **Sculptural Companion (Sources/Shared/LuminousPearlView.swift):** Pure-SwiftUI Canvas + TimelineView iridescent liquid-glass pearl reacting to onboarding, scanning, breathing timers, celebration, and evening urgency.

## 18-Screen Architecture Map
1. Screens 01–07 (+ 07B): Split-Morph Splash -> 2×2 Goal Tiles -> Barrier & Schedule Diagnostic -> Interactive "Tap to Catch the Clash" Sandbox -> 4-Night Glow Cycle & Streak Pledge -> Share-Sheet Pin + SwiftCharts Projection -> High-Trust Trial Timeline Paywall (+ Day-5 Notification Priming + Golden Welcome Exit Drawer).
2. Screens 08–11: Today Dashboard (Sticky Glass HUD, 7-Day Cycle Strip, Harmony Score & 3 Rings, AM/PM Ritual Stack, Bonus Chest) -> Center '+' Magic Launcher (Zero-banner Clipboard Pill + Camera + Social Import + 6 Viral Templates) -> Cal AI Live Viewfinder Shelf Scanner -> Social Video Morph & 1-Tap Clash Resolver (+ Guideline 1.4.1 Cosmetic Layering References).
3. Screens 12–15 (OLED Auto-Dark for PM): Visual Bottle Lineup Overview -> Tactile Card-Stack Focus Player (wet-hands isIdleTimerDisabled) -> Breathing Absorption / Nail Cure Timer (ActivityKit Live Activity synced) -> Dopamine Victory & 9:16 Exportable "Glow Receipt" (ImageRenderer + ShareLink + Save to Photos).
4. Screens 16–18: 3D Glass Vanity Shelf & ReciMe-Style Restock Switcher -> Streak Flame Vault & Ice-Shield Calendar Heatmap -> Viral System Touchpoints (Share Extension Drawer, Dynamic Island / Lock Screen Live Activity, Daytime & 10:45 PM Guilt Widgets, Profile Settings, Creator TikTok Filming Mode).

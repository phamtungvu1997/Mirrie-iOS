# Mirrie Design System & Conversion Playbook

Mirrie = **Cal AI** (scan → instant score reveal) × **ReciMe** (1-tap social import → structured steps + shopping list) × **Duolingo** (tactile 3D controls, streaks, celebrations) for skincare, hair and nail routines.

All patterns below were studied from real top-grossing iOS flows via the **Mobbin MCP** (`search_flows` + `search_screens`). Mirrie re-implements the *interaction patterns* only — no trademarked logos, brand marks, mascots or copyrighted illustrations are used. The Mirrie mascot, icon, shelf illustration and every sound are original and generated in code.

---

## 1. Foundations

| Token | Light | Dark | Use |
|---|---|---|---|
| Background | Warm Ivory `#FAF7F2` | Velvet Obsidian `#111010` | App canvas |
| Surface | `#FFFFFF` | `#17181D` | Cards |
| Border | `#E5E5EA` | `#2C2D35` | 1.5–2pt crisp outlines + 3pt card lip |
| Ink | `#14151A` | `#F5F5F7` | Primary text |
| Hydration ring | `#2D8CFF` | | Ring 1, primary CTA |
| Actives Balance ring | `#2FA36B` | | Ring 2, success/continue |
| Barrier Safety ring | `#E85D75` | | Ring 3 |
| Solar Terracotta | `#D96B43` / `#E87424` | | Glow Streak, badges |
| Frost Shield | `#32ADE6` | | Freeze Shields |

* **Type:** SF Pro Rounded, heavy/black weights for headlines; all numbers use `monospacedDigit()` (tabular) so scores and timers never jitter while animating (`contentTransition(.numericText)`).
* **Shape:** 16pt controls, 22pt cards, continuous corners, 2pt borders, solid 3–4pt bottom "lip".
* **Motion:** springs everywhere (`response 0.25–0.5`, `damping 0.6–0.85`). Rings fill with spring physics and staggered delays.
* **Sound & haptics:** 100% procedural (`SoundAndHapticsEngine`): marimba partials, bubble pitch-glide pops, lock-on chirps, ascending completion chord, chest fanfare + CoreHaptics transient patterns. Zero audio files; fails soft on Simulator/CI.

## 2. Signature components

| Component | File | Pattern source |
|---|---|---|
| `Tactile3DButtonStyle` – rounded-16 face on a darker 4pt lip; face drops 4pt on touch-down (lip → 0), rigid impact + pop, rebounds with `.spring(response: 0.25, dampingFraction: 0.64)` | `Sources/DesignSystem/Tactile3DButtonStyle.swift` | Duolingo lesson buttons |
| `HarmonyScoreRing` + `MacroRingTile` ×3 (Hydration / Actives / Barrier) | `BeautyRingsView.swift` | Cal AI calorie + macro rings dashboard |
| `WeekStrip` horizontal 7-day header with flame/frost day states | `HomeComponents.swift` | Cal AI week strip + Duolingo streak calendar |
| `ViewfinderBrackets` animated corner-lock + laser sweep | `ScannerView.swift` | Cal AI food scanner viewfinder |
| `MirrieMascotView` (Canvas + KeyframeAnimator: idle, scanningLaser, timerZen, celebratingJump, streakDanger) | `MirrieMascotView.swift` | Duolingo character-led feedback (original character) |
| `ChunkyProgressBar` / `SegmentedShimmerProgress` | Onboarding / Player | Duolingo lesson progress bar |
| `TrialTimeline` + `PlanCard` + `WelcomeOfferSheet` | `PaywallView.swift` | "How your free trial works" paywalls + discount recovery |
| Checkable Vanity & Restock list with text export | `VanityView.swift` | ReciMe grocery list |

## 3. Funnel & conversion psychology

### Onboarding (8 steps) — Cal AI × Duolingo
1–4. **Zero-typing diagnostic quiz** (skin type, goal, routine size, inspiration source). Big tactile option cards, haptic + auto-advance after 380ms. *Psychology:* commitment & consistency — every tap is a micro-yes; personalization raises perceived value of the plan.
5. **"Aha!" demo scan.** A viral PM routine card → 2s laser/sparkle scan → 4 steps, **1 Retinol + AHA clash caught**, Harmony ring reveal, **+25 Glow XP**. *Psychology:* deliver the core value *before* asking for money (Cal AI shows a real scan result pre-paywall).
6. **Share-Sheet tutorial** (ReciMe "Import a recipe tutorial"): animated share sheet with Mirrie highlighted + "Routine imported" toast. *Psychology:* teaches the viral growth loop while intent is highest.
7. **"Building your custom plan…" loader**: animated checklist, counting %, then a Swift Charts **30-day projection** (With Mirrie vs Guessing). *Psychology:* labor illusion + future-self visualization (Cal AI/Headspace/Imprint loaders).
8. **Paywall**: "How your 7-day free trial works" timeline (Today → Day 5 reminder → Day 7 charge), Yearly (SAVE 60%, 7 days free, `$4.99/mo` equivalent) vs Monthly toggle, "No payment due now", Restore Purchases, **close X fades in after 2.5s**, first dismiss opens a **one-time "Wait — Claim 40% Off Your First Year"** sheet. *Psychology:* transparency reduces trial anxiety (Blinkist-style timeline), anchoring (monthly vs yearly), loss aversion on the one-time offer.

### Home — Cal AI dashboard × Duolingo HUD
Sticky header (wordmark + 🔥 Glow Streak pill + ❄️ Freeze Shield pill → heatmap & shield modal), 7-day week strip, hero Harmony Score + 3 macro rings, pending Share-Extension / clipboard toast, Today's routines with tactile Start, shaking Daily Bonus Chest, floating "+" FAB (Scan / Import link / Viral demo).

### Import — ReciMe
Paste or share a TikTok / Reel / Short → staged parsing states ("Opening link → Reading caption → Extracting steps & timers → Checking 22 clash rules") → structured step cards with timers + checkable restock list → **Auto-Fix & Save** (skin-cycling or AM/PM split).

### Player & retention — Duolingo
Shimmer segmented progress, one step per card, circular absorption/cure countdown with haptic ticks for the last 5s, completion with mascot jump, confetti, rolling +50 XP, streak ignition, milestone chest / shield earned, and a 1-tap **9:16 Glow Scorecard** (`ImageRenderer` + `ShareLink`) for TikTok/IG Stories — closing the viral loop.

## 4. Intelligence spec (summary)
* `SmartRoutineAnalyzer`: Vision OCR (`VNRecognizeTextRequest`) for shelf photos + deterministic caption NLP (numbered/emoji/bullet markers, hashtag & mention stripping, negations like "sulfate-free"), step-kind & ingredient-family detection, timer extraction ("cure 60 sec", "2–3 min", "90s").
* **22 rules** across skin, hair and nails (Retinoid + AHA/BHA, Vitamin C + BPO, Missing AM SPF, Retinoid + BPO, Copper Peptides + strong acids, Niacinamide + high-acid flush, double exfoliation, Retinoid + Vitamin C, Retinoid + scrub, actives overload, actives without moisturizer, fragrance/alcohol + actives, SPF not last, over-buffing a damaged plate, acetone dehydration, gel without base, uncured gel, hardener on damaged nails, heat without protectant, bleach without bond builder, sulfates on color-treated hair, protein overload).
* `RingScoreCalculator`: Hydration, Actives Balance, Barrier Safety (0–1) → Harmony = 30% / 30% / 40%.
* `StreakEngine`: calendar-day math (DST-safe), Freeze Shields (auto-consumed for missed days, +1 every 7 days, max 3, buyable for 200 XP), milestones 3/7/14/30/50/100/180/365.

## 5. Canonical Mobbin references

### Flows (search_flows)

| Query | App | Flow | Screens | Canonical Mobbin URL |
|---|---|---|---|---|
| Cal AI onboarding | Cal AI | Onboarding | 17 | https://mobbin.com/flows/05ca2ff4-106a-4fda-a0dd-3cc9b73a83c1 |
| Cal AI onboarding | Cal AI | Onboarding | 34 | https://mobbin.com/flows/579da5dd-453a-4e7c-9c11-d20708a4db82 |
| Cal AI onboarding | Cal AI | Setting up a profile | 10 | https://mobbin.com/flows/c35ddf72-63b5-4e53-84d3-ada7584724c9 |
| Cal AI food scan | Cal AI | Scanning a food | 9 | https://mobbin.com/flows/6b462ef7-927a-45b8-87a3-ee3c3f2dd814 |
| Cal AI food scan | Cal AI | Scanning a food | 8 | https://mobbin.com/flows/787289b6-39d6-4066-a8f9-d1f5e463bebe |
| Cal AI food scan | Cal AI | Food database | 4 | https://mobbin.com/flows/cf6710b8-8118-4638-8cbe-e58d798dd981 |
| ReciMe import recipe from social media | Recime | Import a recipe tutorial | 3 | https://mobbin.com/flows/aee91ad6-9c7c-4a99-be0b-be2dcccc7da4 |
| ReciMe import recipe from social media | Recime | Import a recipe (paste text) | 3 | https://mobbin.com/flows/66b4096a-07b0-448d-aa7c-d870b982b23e |
| ReciMe import recipe from social media | Recime | Import a guide | 6 | https://mobbin.com/flows/aee9818c-e142-4225-a12e-7ead3fe18d5a |
| Duolingo lesson completion | Duolingo | Completing a story lesson | 11 | https://mobbin.com/flows/1ff832eb-e370-438f-960e-b19609d66685 |
| Duolingo lesson completion | Duolingo | Completing a lesson | 23 | https://mobbin.com/flows/706ba483-579e-4628-9903-ba0809870d18 |
| Duolingo lesson completion | Duolingo | Completing a lesson | 13 | https://mobbin.com/flows/c199f9a9-7a91-4795-8ba5-5a3c24847009 |
| Duolingo streak | Duolingo | Streak | 5 | https://mobbin.com/flows/381d56b5-b9a6-426e-8d13-2f5b06d9d420 |
| Duolingo streak | Duolingo | Streak | 7 | https://mobbin.com/flows/e7d141df-f1bd-4092-b218-59df9b26a657 |
| Duolingo streak | Duolingo | Personal streak | 7 | https://mobbin.com/flows/971a833b-d067-4302-86b1-34df80ae62ac |
| free trial paywall onboarding | Alma | Subscribing to premium membership | 6 | https://mobbin.com/flows/afe2cc2a-7672-43f7-b75c-15c1ff369a52 |
| free trial paywall onboarding | bless. | Onboarding | 8 | https://mobbin.com/flows/e13dcdd7-ceb8-4577-8ed4-f89251fd47c3 |
| free trial paywall onboarding | Apple Music | Onboarding | 9 | https://mobbin.com/flows/3afd5e80-566c-4c10-b466-ad3a24c4076f |

### Screens (search_screens)

| Query | App | Canonical Mobbin URL |
|---|---|---|
| Cal AI home dashboard with macro rings | Cal AI | https://mobbin.com/screens/f146e518-912b-4ab3-b12f-98de01ce1d7b |
| Cal AI home dashboard with macro rings | Cal AI | https://mobbin.com/screens/f082a02c-7c69-48e6-8eda-46a84f59bc21 |
| Cal AI home dashboard with macro rings | Cal AI | https://mobbin.com/screens/f0507a66-6524-46d6-a6a8-8b8f16057705 |
| Cal AI home dashboard with macro rings | Cal AI | https://mobbin.com/screens/ed32b620-bc5e-439a-972a-e8aefd4e5552 |
| camera scanner viewfinder with corner brackets | Rainbow | https://mobbin.com/screens/7afa7207-6142-402d-adfe-134be6bae992 |
| camera scanner viewfinder with corner brackets | Dott | https://mobbin.com/screens/d326e982-1476-43a8-a10a-c7886835f3c9 |
| camera scanner viewfinder with corner brackets | DoorDash | https://mobbin.com/screens/cad3b7fb-de6a-42f9-ac08-c6a348efca46 |
| camera scanner viewfinder with corner brackets | Headway | https://mobbin.com/screens/cf040dbd-49bf-433a-9b35-81f581638f22 |
| ReciMe grocery shopping list | Recime | https://mobbin.com/screens/fed50738-683f-4bed-b3a8-fc1309fe0db5 |
| ReciMe grocery shopping list | Recime | https://mobbin.com/screens/fd79e412-8bbe-4cdf-b352-e5c4364ffb79 |
| ReciMe grocery shopping list | Recime | https://mobbin.com/screens/fd3d6cc0-8814-406b-83aa-dade34689283 |
| ReciMe grocery shopping list | Recime | https://mobbin.com/screens/fc27411b-7a46-4f1d-9f77-5adb74034c85 |
| ReciMe recipe steps | Recime | https://mobbin.com/screens/fd3d6cc0-8814-406b-83aa-dade34689283 |
| ReciMe recipe steps | Recime | https://mobbin.com/screens/fc27411b-7a46-4f1d-9f77-5adb74034c85 |
| ReciMe recipe steps | Recime | https://mobbin.com/screens/f9bcb9f1-a397-442f-8d80-50343c9292bc |
| ReciMe recipe steps | Recime | https://mobbin.com/screens/f38ca61c-0172-4de4-8437-f1de97b9a2cf |
| Duolingo streak calendar | Duolingo | https://mobbin.com/screens/f35dbc35-4569-483e-9d66-cc3a7832b8f2 |
| Duolingo streak calendar | Duolingo | https://mobbin.com/screens/e5c1fac7-5244-474c-90a5-2f54234da188 |
| Duolingo streak calendar | Duolingo | https://mobbin.com/screens/d530dada-6595-4901-8541-1895451c7863 |
| Duolingo streak calendar | Duolingo | https://mobbin.com/screens/fbef2d10-7767-41e4-8a9f-825e022ead13 |
| free trial timeline paywall | N26 | https://mobbin.com/screens/3e6ec663-e2de-430c-8934-4a53158d29dc |
| free trial timeline paywall | Headspace | https://mobbin.com/screens/4a6dfdc3-367e-4d16-a296-489f576e9e79 |
| free trial timeline paywall | AllTrails | https://mobbin.com/screens/5f8b9165-d52e-4a14-a712-2b48130d3417 |
| free trial timeline paywall | stoic. | https://mobbin.com/screens/430db23d-f7d8-4819-b673-5b4a861d4fce |
| special discount offer paywall after dismiss | stoic. | https://mobbin.com/screens/66c4d2c4-d12b-44b6-abd5-f9fe72270c9d |
| special discount offer paywall after dismiss | WhatsApp | https://mobbin.com/screens/7bf2df95-ed58-49cb-a081-9bd232b6a2f1 |
| special discount offer paywall after dismiss | Open | https://mobbin.com/screens/eb0be474-f5d1-42e4-b896-3da2aa8b7ddc |
| special discount offer paywall after dismiss | ClassPass | https://mobbin.com/screens/885da847-a904-4843-9e3c-889db78dcce0 |
| custom plan loading screen with progress | N26 | https://mobbin.com/screens/002c2c14-67d5-401f-80cd-a1ed30d2c43a |
| custom plan loading screen with progress | Headspace | https://mobbin.com/screens/d58082b4-fb78-4e8e-8229-91ee6815512d |
| custom plan loading screen with progress | Imprint | https://mobbin.com/screens/818f580d-b531-41aa-a937-ed5c479f7ba1 |
| custom plan loading screen with progress | Ladder | https://mobbin.com/screens/1391e7eb-4df4-42b2-9355-ce070f7fd45d |

### What each reference contributed
* **Cal AI – Onboarding (17 & 34 screens), Setting up a profile:** single-question quiz pages, big option cards, progress bar, "building your plan" loader, projection chart, paywall placement after value demo.
* **Cal AI – Scanning a food / home dashboard screens:** dark full-bleed viewfinder with corner brackets, shutter + gallery buttons, instant result with score + macro rings; dashboard with week strip and three macro cards.
* **Rainbow / Dott / DoorDash / Headway scanner screens:** bracket framing variants and lock-on feedback.
* **Recime – Import a recipe tutorial / paste text / import a guide:** share-sheet education card, paste-link field, parsing progress states, structured step cards; **Recime grocery list screens:** grouped, checkable list with export.
* **Duolingo – Completing a lesson / story lesson:** chunky progress bar, tactile lip buttons, celebration screen with XP & streak stats; **Duolingo – Streak / Personal streak / streak calendar screens:** flame HUD, calendar heatmap, streak freeze.
* **Alma, bless., Apple Music, N26, Headspace, AllTrails, stoic. trial paywalls:** transparent trial timeline, reminder promise, plan toggle with savings badge; **stoic., WhatsApp, Open, ClassPass discount screens:** post-dismiss special-offer recovery sheet.
* **N26, Headspace, Imprint, Ladder loaders:** animated checklist + percentage "custom plan" loaders.

---

## 6. Jake Castillo (`@jakecastilloooo`) Consumer-App Patterns Applied

Studied from [Jake Castillo on X](https://x.com/jakecastilloooo) (Co-founder & COO of Cal AI, acquired by MyFitnessPal) and integrated across Mirrie's core funnel, monetization engine, and editorial UI:

| Pattern | Principle | Implementation in Mirrie |
|---|---|---|
| **Built-In Paywall Experimentation (~4 tests/week)** | Never ship a static paywall; make variants switchable from Day 1. | `Sources/Core/GrowthExperimentEngine.swift` (`PaywallVariant`: `.trialTimeline7Day` organic default, `.hardPaywall3DayTrial` paid-traffic, `.annualAnchor` value-first) wired into `Sources/Features/Onboarding/PaywallView.swift`. |
| **North-Star Funnel KPIs (75%+ View, 10%+ Conv, Annual Proceeds/User)** | Never optimize conversion rate in isolation—optimize net **Annual Proceeds per User** after Apple's cut and retention. | `GrowthFunnelMetrics` tracks installs, onboarding steps, Aha! scans, paywall views, trials, annual/monthly/welcome conversions, `paywallViewRate` (target ≥ 75%), `paywallConversionRate` (target ≥ 10%), and `estimatedAnnualProceedsPerUser()`. Verified in `Tests/MirrieTests/GrowthExperimentEngineTests.swift`. |
| **Disciplined Hard-Paywall Gating** | Don't give away unlimited scans for free when the scan is what brought users in. Deliver 1 unforgettable Aha! scan, then gate unlimited scans cleanly. | `GrowthExperimentEngine.canPerformScan(isPro:)` + `AppRouter.requestScanner(isPro:growth:)` in `MirrieApp.swift` and `HomeView.swift`. |
| **3-Day Paid vs. 7-Day Organic Trials** | Match trial length to acquisition payback: 7-day organic default, 3-day paid-traffic variant. | `PaywallVariant.trialDays` & `reminderDay` dynamically update `TrialTimeline`, CTA copy, and renewal disclosure in `PaywallView.swift`. |
| **Filmable 2-Second Magic Moment** | The scan-to-reveal must look unmistakable and effortless in a 2-second TikTok/IG UGC clip. | `AhaDemoStepView.swift` & `ScannerView.swift`: corner-lock viewfinder, terracotta/coral sweeping laser, instant 0–100 Harmony Score, crimson **"CONFLICT CAUGHT"** banner, and 3 Beauty Rings spring-fill. |
| **Original Editorial Beauty Craft (Zero AI Slop)** | Hold every screen to Apple Design Award & Duolingo-caliber polish without copying Duolingo 1-to-1; eliminate generic purple-on-white AI gradients. | `MirrieTheme.swift` (Warm Ivory `#FAF7F2` / Velvet Obsidian `#111010` / Terracotta `#D96B43` / Coral `#E85D75` / Botanical Sage `#2FA36B`), `MirrieMascotView.swift` reactive moods (`.happyBounce`, `.encouragingNod`), staggered spring entrances, and editorial 9:16 `GlowScorecardView.swift`. |
| **App Store Review Guideline 3.1.2 & Apple HIG** | Zero dead buttons, clear subscription title/duration/price/auto-renewal disclosure, working Restore Purchases + Terms/Privacy links, 44pt+ hit targets, and crystal-clear `Info.plist` privacy copy. | `PaywallView.swift`, `SupportingFiles/Mirrie/Info.plist`, and 7-flow automated verification in `Tests/MirrieUITests/MirrieFlowUITests.swift`. |

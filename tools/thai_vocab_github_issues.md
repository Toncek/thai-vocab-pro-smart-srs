# GitHub Issues — Thai Vocab Pro (Freemium Monetization)

---

## ISSUE #1 — Access Tier Model (BLOCKER)

**Title:** `[Monetization] Add AccessTier model and ChapterAccessService`

**Labels:** `monetization`, `blocker`, `phase-1`

---

### Goal
Create a central access control layer that determines which chapters a user can access based on their entitlement tier. This is the foundation for all monetization features — nothing else should be merged before this.

### Context
- Repository: `thai-vocab-pro-smart-srs`
- App is offline Flutter app loading chapters from `assets/chapters/*.json`
- Chapters are structured with `id`, `name`, `orderIndex`, `words[]`
- No billing logic in this issue — pure model only

### Access Tier Mapping
- `free`: chapters 1–8
- `core`: chapters 9–30
- `premium`: chapters 31–80

### Tasks
- [ ] Create `lib/models/access_tier.dart` with enum `AccessTier { free, core, premium }`
- [ ] Create `lib/services/chapter_access_service.dart` with:
  - `AccessTier getTierForChapter(int chapterId)`
  - `bool canAccess(int chapterId, AccessTier userTier)`
  - `AccessTier get currentUserTier` (returns `free` for now — billing not yet integrated)
- [ ] Add `accessTier` field to chapter model/metadata (derive from `orderIndex` or `id`, do not hardcode in every JSON)
- [ ] Add unit tests for `canAccess()` covering edge cases: chapter 1, chapter 8, chapter 9, chapter 30, chapter 31, chapter 80
- [ ] Make `ChapterAccessService` a singleton or injectable service (use existing DI pattern in the project)

### Definition of Done
- [ ] `canAccess(8, AccessTier.free)` returns `true`
- [ ] `canAccess(9, AccessTier.free)` returns `false`
- [ ] `canAccess(9, AccessTier.core)` returns `true`
- [ ] `canAccess(31, AccessTier.core)` returns `false`
- [ ] `canAccess(31, AccessTier.premium)` returns `true`
- [ ] All unit tests pass
- [ ] No UI changes, no billing code — model only

---

## ISSUE #2A — Lock UI in Chapter List

**Title:** `[Monetization] Show lock state for chapters in chapter list screen`

**Labels:** `monetization`, `ui`, `phase-2`

**Depends on:** Issue #1 must be merged first

---

### Goal
Update the chapter list screen so users clearly see which chapters are free, which require Core, and which require Premium. Tapping a locked chapter opens a placeholder PaywallScreen.

### Context
- Repository: `thai-vocab-pro-smart-srs`
- Use `ChapterAccessService` from Issue #1
- `PaywallScreen` will be a placeholder widget for now (created in Issue #2B)
- Run in parallel with Issue #2B — these issues touch different files

### Tasks
- [ ] Import and use `ChapterAccessService` in the chapter list screen/widget
- [ ] For each chapter item in the list, determine its `AccessTier` using `getTierForChapter()`
- [ ] Add visual lock state to chapter list items:
  - Free chapters: no change, fully interactive
  - Core-locked chapters: show lock icon + small label `"Core"`
  - Premium-locked chapters: show lock icon + small label `"Premium"`
- [ ] Locked chapter items should appear visually dimmed (reduced opacity: ~0.5) but still tappable
- [ ] Tapping a locked chapter: navigate to `PaywallScreen` (import placeholder from Issue #2B branch, or create a minimal one-liner placeholder `PaywallScreen` locally)
- [ ] Do NOT block the user from seeing chapter names — just lock access
- [ ] Sentence chapters (every 5th chapter) follow the same lock logic

### Definition of Done
- [ ] Free user sees chapters 1–8 fully accessible, 9+ locked
- [ ] Lock icon and tier label visible on locked chapters
- [ ] Tap on locked chapter opens PaywallScreen (or placeholder)
- [ ] No billing code, no purchase logic in this issue
- [ ] UI matches existing app design language (colors, fonts, spacing)

---

## ISSUE #2B — Paywall Screen UI

**Title:** `[Monetization] Create PaywallScreen with pricing cards`

**Labels:** `monetization`, `ui`, `phase-2`

**Depends on:** Issue #1 must be merged first

---

### Goal
Create a `PaywallScreen` widget with two pricing options (Core and Full/Premium), clear benefit bullets, and CTA buttons. Buttons are placeholders — no billing logic yet.

### Context
- Repository: `thai-vocab-pro-smart-srs`
- Run in parallel with Issue #2A — these issues touch different files
- Billing integration comes in Issue #3
- Screen must be navigable from chapter list (Issue #2A)

### Screen Structure
```
PaywallScreen
├── Header: "Pokračuj dál v thajštině"
├── Subheader: "8 kapitol máš zdarma. Odemkni další obsah podle toho, jak hluboko chceš jít."
├── Pricing cards (side by side or stacked):
│   ├── Card: Core
│   │   ├── Title: "Core"
│   │   ├── Chapters: "Kapitoly 9–30"
│   │   ├── Bullets: "Pevný základ", "22 kapitol navíc", "Smart SRS bez limitu"
│   │   └── CTA: "Koupit Core" (placeholder, no action)
│   └── Card: Premium ← badge "Doporučeno"
│       ├── Title: "Full Premium"
│       ├── Chapters: "Kapitoly 9–80"
│       ├── Bullets: "Celý kurz", "72 kapitol", "Veškerý budoucí obsah", "Nejlepší hodnota"
│       └── CTA: "Koupit Full Premium" (placeholder, no action)
├── Restore link: "Už jsi koupil? Obnovit nákup" (placeholder)
├── Footer: "Jednorázová platba · Bez předplatného · Bez skrytých poplatků"
└── Close/Back button
```

### Tasks
- [ ] Create `lib/screens/paywall_screen.dart`
- [ ] Implement layout as described above
- [ ] Accept optional `AccessTier requiredTier` parameter to highlight the relevant card on open
  - If opened from Core-locked chapter → highlight Core card
  - If opened from Premium-locked chapter → highlight Premium card
- [ ] "Doporučeno" badge on Premium card (use accent color)
- [ ] CTA buttons call placeholder callbacks (e.g. `onCoreTap: () {}`, `onPremiumTap: () {}`) — wired up in Issue #3
- [ ] Restore link calls placeholder callback
- [ ] Screen works as both full-screen and bottom sheet (decide based on existing navigation patterns)
- [ ] Add localization strings to `l10n` / string constants file (no hardcoded Czech strings in widget)

### Definition of Done
- [ ] PaywallScreen renders without errors
- [ ] Both pricing cards visible with correct content
- [ ] Premium card has "Doporučeno" badge
- [ ] Correct card is highlighted based on `requiredTier` parameter
- [ ] All strings in localization/constants file
- [ ] No billing code in this file

---

## ISSUE #3 — Google Play Billing Integration

**Title:** `[Monetization] Integrate Google Play Billing for one-time product purchases`

**Labels:** `monetization`, `billing`, `phase-3`

**Depends on:** Issue #2A AND Issue #2B must both be merged first

---

### Goal
Integrate `in_app_purchase` Flutter plugin to handle purchasing `core_unlock` and `premium_unlock` as non-consumable one-time products. Persist entitlement locally and restore on app start.

### Context
- Repository: `thai-vocab-pro-smart-srs`
- Flutter plugin: `in_app_purchase` (pub.dev official plugin)
- Product IDs:
  - `core_unlock` → unlocks chapters 9–30
  - `premium_unlock` → unlocks chapters 9–80 (superset of core)
- Entitlement must work offline after first purchase
- This is a single cohesive issue — do not split billing across multiple PRs

### Tasks

**Setup**
- [ ] Add `in_app_purchase: ^3.x.x` to `pubspec.yaml`
- [ ] Add required `AndroidManifest.xml` billing permission: `com.android.vending.BILLING`
- [ ] Add ProGuard/R8 rules for billing if not included by plugin

**BillingService**
- [ ] Create `lib/services/billing_service.dart`
- [ ] Initialize `InAppPurchase` instance
- [ ] Load products on init: query `{core_unlock, premium_unlock}`
- [ ] Listen to `purchaseStream` and handle:
  - `PurchaseStatus.purchased` → verify + persist + update entitlement
  - `PurchaseStatus.restored` → same as purchased
  - `PurchaseStatus.error` → show error message
  - `PurchaseStatus.pending` → show loading state
- [ ] Call `completePurchase()` after successful handling
- [ ] Expose `Future<void> buyCore()` and `Future<void> buyPremium()`
- [ ] Expose `Future<void> restorePurchases()`

**Entitlement Persistence**
- [ ] Save purchased product IDs to `SharedPreferences` (or existing local storage solution in the project)
- [ ] On app startup: load persisted entitlement AND call `restorePurchases()` to sync with Google Play
- [ ] Update `ChapterAccessService.currentUserTier` based on persisted + restored state
- [ ] Logic: if `premium_unlock` owned → tier = `premium`; if `core_unlock` owned → tier = `core`; else → tier = `free`

**Wire up PaywallScreen**
- [ ] Connect `onCoreTap` callback in `PaywallScreen` to `BillingService.buyCore()`
- [ ] Connect `onPremiumTap` callback to `BillingService.buyPremium()`
- [ ] Connect restore link to `BillingService.restorePurchases()`
- [ ] Show loading indicator during purchase flow
- [ ] Close PaywallScreen automatically on successful purchase

### Definition of Done
- [ ] App builds and runs without billing crashes
- [ ] Purchasing `core_unlock` unlocks chapters 9–30 and persists after restart
- [ ] Purchasing `premium_unlock` unlocks chapters 9–80 and persists after restart
- [ ] Core owner upgrading to Premium works correctly
- [ ] Restore purchases works after reinstall
- [ ] Error states are handled (no silent failures)
- [ ] Tested with Google Play test purchases (not real money)

---

## ISSUE #4A — Restore Purchases + Upgrade Flow

**Title:** `[Monetization] Implement restore purchases and Core→Premium upgrade flow`

**Labels:** `monetization`, `billing`, `ux`, `phase-4`

**Depends on:** Issue #3 must be merged first

---

### Goal
Polish the purchase flow: ensure restore works reliably, and Core users see a dedicated upgrade offer instead of a generic full-lock paywall when they try to access Premium chapters.

### Context
- Repository: `thai-vocab-pro-smart-srs`
- `BillingService` and `ChapterAccessService` exist from Issues #1 and #3
- Run in parallel with Issue #4B — these issues touch different files

### Tasks

**Restore Purchases**
- [ ] Add a dedicated "Obnovit nákupy" button to app settings screen (or wherever settings exist)
- [ ] On restore: show loading indicator, call `BillingService.restorePurchases()`, show success/error snackbar
- [ ] Handle edge case: restore called when already at correct tier (show "Vše je v pořádku, máš [tier]")
- [ ] Handle no internet: show message "Zkontroluj připojení a zkus znovu"

**Upgrade Flow**
- [ ] Detect when a Core user taps a Premium-locked chapter (chapter 31+)
- [ ] In this case, open `PaywallScreen` in upgrade mode:
  - Hide Core card (or show as "already owned")
  - Highlight Premium card
  - Change header to: "Odemkni zbytek thajštiny"
  - Change subheader to: "Máš Core. Dokup Full Premium a získej všechny kapitoly."
  - CTA: "Upgradovat na Full Premium"
- [ ] Add `PaywallMode` enum to `PaywallScreen`: `full`, `upgradeFromCore`
- [ ] Pass correct mode when navigating from locked chapter based on user's current tier

**Edge cases**
- [ ] Premium user tapping any chapter → no paywall, direct access
- [ ] Free user tapping Core chapter → full paywall (both cards)
- [ ] Free user tapping Premium chapter → full paywall (both cards, Premium highlighted)
- [ ] Core user tapping Core chapter → should never happen (already unlocked), but handle gracefully

### Definition of Done
- [ ] Restore button accessible from settings
- [ ] Core user sees upgrade paywall (not full paywall) for Premium chapters
- [ ] All 4 access scenarios work correctly
- [ ] No billing calls made when user already owns the tier

---

## ISSUE #4B — Analytics Events

**Title:** `[Monetization] Add analytics events for paywall and purchase funnel`

**Labels:** `monetization`, `analytics`, `phase-4`

**Depends on:** Issue #3 must be merged first

---

### Goal
Add analytics tracking for the full purchase funnel so you can measure conversion rates and identify where users drop off.

### Context
- Repository: `thai-vocab-pro-smart-srs`
- Run in parallel with Issue #4A — touches different files
- Use Firebase Analytics if already set up, otherwise add `firebase_analytics` plugin; if no Firebase in the project, use a simple `AnalyticsService` abstraction with a stub implementation that can be swapped later
- No business logic changes — only event tracking

### Events to Track

| Event name | When | Parameters |
|---|---|---|
| `paywall_open` | PaywallScreen shown | `source`: `chapter_list`, `chapter_tap`, `settings`; `required_tier`: `core`/`premium`; `user_tier`: `free`/`core` |
| `paywall_close` | PaywallScreen dismissed without purchase | `user_tier` |
| `tap_core_buy` | Core CTA tapped | — |
| `tap_premium_buy` | Premium CTA tapped | — |
| `tap_upgrade_buy` | Upgrade CTA tapped (Core→Premium) | — |
| `purchase_success` | Purchase completed | `product_id`: `core_unlock`/`premium_unlock` |
| `purchase_error` | Purchase failed | `error_code` |
| `restore_tapped` | Restore link tapped | — |
| `restore_success` | Restore completed with result | `restored_tier`: `core`/`premium`/`none` |
| `chapter_locked_tap` | User tapped locked chapter | `chapter_id`, `required_tier` |

### Tasks
- [ ] Create `lib/services/analytics_service.dart` as an abstraction layer
- [ ] Implement all events from the table above as named methods
- [ ] Inject `AnalyticsService` into `PaywallScreen`, `BillingService`, and chapter list screen
- [ ] Add `chapter_locked_tap` event in chapter list screen (Issue #2A code)
- [ ] If Firebase Analytics is available: implement `FirebaseAnalyticsService`; otherwise implement `StubAnalyticsService` that just `debugPrint`s events
- [ ] Do NOT add analytics to every widget — only to the funnel screens listed above

### Definition of Done
- [ ] All 10 events fire at the correct moment
- [ ] Events include correct parameters
- [ ] Analytics abstraction in place (easy to swap provider later)
- [ ] No business logic in analytics service — it only logs

---

## ISSUE #5 — Release Hardening

**Title:** `[Monetization] Release hardening before Google Play submission`

**Labels:** `monetization`, `release`, `phase-5`

**Depends on:** Issues #4A and #4B must both be merged first

---

### Goal
Prepare the app for production release on Google Play: enable obfuscation, remove debug artifacts, verify billing works in release mode, and test all user scenarios.

### Context
- Repository: `thai-vocab-pro-smart-srs`
- This is the final phase — do not merge anything else in parallel
- Test with Google Play test account before final release

### Tasks

**Build Configuration**
- [ ] Enable R8 minification and obfuscation in `android/app/build.gradle`:
  ```gradle
  buildTypes {
    release {
      minifyEnabled true
      shrinkResources true
      proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
    }
  }
  ```
- [ ] Verify `proguard-rules.pro` contains correct keep rules for:
  - `in_app_purchase` / billing classes
  - `firebase_analytics` if used
  - Any JSON serialization models
- [ ] Set `debuggable false` in release build type

**Debug Artifact Removal**
- [ ] Remove or gate all `debugPrint` / `print` statements behind `kDebugMode`
- [ ] Remove any test purchase bypass code (e.g. `if (testMode) grantPremium()`)
- [ ] Remove any debug menu or hidden developer screen
- [ ] Verify no API keys, secrets, or test credentials are hardcoded in source

**Billing Verification**
- [ ] Test full purchase flow in release APK (not debug) using Google Play test purchases
- [ ] Verify app does not crash when billing is unavailable (e.g. no Play Store)
- [ ] Verify entitlement persists correctly after:
  - App restart
  - App update
  - Device reinstall + restore

**Scenario Testing Checklist**
- [ ] Fresh install, free user: sees chapters 1–8, locked 9+
- [ ] Purchase Core: chapters 9–30 unlock immediately
- [ ] Purchase Premium: chapters 9–80 unlock immediately
- [ ] Core user, Premium chapter: sees upgrade paywall
- [ ] Reinstall + restore: correct tier restored
- [ ] No internet on startup: uses cached entitlement, no crash
- [ ] Payment cancelled mid-flow: no tier change, no crash

**Store Metadata (not code — checklist only)**
- [ ] App icon, feature graphic, screenshots prepared
- [ ] Privacy policy URL ready (required for any app with purchases)
- [ ] Support email address set in Play Console
- [ ] Store description mentions "jednorázová platba, bez předplatného"
- [ ] Product IDs `core_unlock` and `premium_unlock` created and activated in Play Console

### Definition of Done
- [ ] Release APK builds without warnings
- [ ] All scenario tests pass on physical device
- [ ] No debug artifacts in release build
- [ ] Billing tested with test purchases in release mode
- [ ] App ready for internal test track submission


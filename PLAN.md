# GKeys — Architecture & Engineering Plan

## Current Status
- **Active Phase:** Phase 0 — Pipeline Bootstrap (Repo, XcodeGen, CI, Trivial 1-Key Keyboard, Unsigned IPA)
- **Target Device:** iPhone 17 (iOS 27.2.1), sideloaded via Sideloadly with a free Apple ID
- **Compiler:** GitHub Actions macOS runner (no local Mac available)

## Core Architecture
1. **KeyboardCore** (`KeyboardCore/`): Pure Swift 5 package (`Foundation`-only, zero `UIKit` dependency) unit-tested with `swift test` on CI. Will house keyboard layouts, theme models, text/autocorrect engine, n-gram prediction, personalization store, clipboard store, and emoji index.
2. **GKeys** (`GKeys/`): SwiftUI host app providing onboarding, live typing test pad, theme gallery, typing/clipboard/emoji settings, dictionary manager, privacy statement, and Sideloadly 7-day re-sign reminder.
3. **GKeysKeyboard** (`GKeysKeyboard/`): UIKit `UIInputViewController` keyboard extension (`com.apple.keyboard-service`). Keeps resident memory under ~30 MB and avoids SwiftUI inside the extension.

## Key Decisions & Assumptions
- **Swift Language Mode:** `SWIFT_VERSION = 5`, `SWIFT_STRICT_CONCURRENCY = minimal` across Xcode targets and `KeyboardCore` (`swiftLanguageVersions: [.v5]`) for conservative, deterministic builds even under Swift 6.x toolchains.
- **Deployment Target:** iOS 17.0 (compatible with iOS 27.2.1).
- **Bundle IDs:** Defined in one place in `project.yml` (`GKEYS_HOST_BUNDLE_ID = dev.personal.gkeys`; extension uses `$(GKEYS_HOST_BUNDLE_ID).keyboard`). Runtime code derives identifiers dynamically from `Bundle.main` and never hardcodes bundle IDs because Sideloadly may rewrite them for free Apple IDs.
- **Capabilities & Storage:** No App Groups, iCloud, or Push capabilities are required (to stay compatible with free Apple ID provisioning). Storage will probe for a shared container if present and silently fall back to the extension sandbox.
- **Primary Language:** `PrimaryLanguage = mul` and `IsASCIICapable = true`, `RequestsOpenAccess = true` in `GKeysKeyboard/Info.plist`.
- **Privacy:** Zero networking code, zero analytics, zero external logging of typed text.
- **CI Runner Pinning:** Verified on CI run `#1` (`46420876271`): runner image `macos-26-arm64` (`macOS 26.7.2`, build `25G332`), `Xcode 26.6` (`Build version 17F113`, `/Applications/Xcode_26.6.app`), `Apple Swift version 6.3.3`, `iPhoneOS SDK 26.5`, and `xcodegen 2.48.0`. Workflow `.github/workflows/build.yml` is pinned to `runs-on: macos-26` and `Xcode_26.6.app` (using `macos-26-arm64` as the YAML label stalled in queue for 57m).
- **Reference Visuals:** 3 dark-mode English Gboard screenshots added to `reference/` (`160544`, `160549`, `160554`) covering rounded, capsule (with number row + clipboard chip + accent circle return), and borderless key styles. Persian, light theme, symbols, active 3-slot suggestion strip, emoji panel, and clipboard panel screenshots are still needed for Phase 1–3 visual verification; defaults matching Gboard proportions are used until added.

## Phases
- [x] Phase 0 complete: repo created, XcodeGen + KeyboardCore tests + unsigned IPA CI verified (`GKeys-unsigned-ipa` artifact built)
- [ ] Phase 1: Layouts (fa/en), number row, shift/symbols, globe switching, popups, haptics/sound, strip UI, theme engine + 3 themes
- [ ] Phase 2: Dictionaries, autocorrect engine, undo, personalization, Persian layer, unit tests & accuracy harness
- [ ] Phase 3: Emoji panel, clipboard history, next-word prediction
- [ ] Phase 4: All 14+ themes, full SwiftUI host app, quick settings, dictionary manager, performance/memory pass
- [ ] Phase 5 (optional): Emoji search & strip suggestions, one-handed mode, glide typing

## Risks & Mitigations
| Risk | Impact | Mitigation |
| --- | --- | --- |
| Free Apple ID 7-day expiry & 2 App IDs consumed (host + extension) | Keyboard stops opening after 7 days; hits 3-app limit | Document exact Sideloadly workflow & add re-sign reminder in host app |
| Extension memory ceiling (~50 MB kill threshold) | Keyboard crashes on large dictionaries/emoji views | Use `mmap` binary dictionaries, `UICollectionView` reuse, <30 MB budget |
| Missing App Group on free Apple ID | Host app & extension might not share UserDefaults | Make all settings accessible inside the keyboard quick-settings panel; graceful storage fallback |
| Unknown Xcode / iOS SDK version on GitHub runner until first run | Unpinned CI could drift or fail | Print installed Xcodes on run #1, auto-select newest, then pin exact version |
| Clipboard access prompt on iOS | OS prompts "Allow Paste" repeatedly | Instruct user to set `Paste from Other Apps = Allow`; only read when `changeCount` changes |

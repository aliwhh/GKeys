# GKeys

Personal-use, 100% offline iOS custom keyboard (Persian + English) built with UIKit (`GKeysKeyboard`), SwiftUI (`GKeys`), and a pure-Swift core package (`KeyboardCore`).

> **Privacy Notice:** GKeys contains **zero networking code**, zero analytics, and zero telemetry. All typing data, clipboard history, and learned words stay strictly on your device.

## Project Structure

- `KeyboardCore/` — Pure Swift 5 library (no UIKit) + `XCTest` suite (`swift test`).
- `GKeys/` — SwiftUI host application (onboarding, test pad, settings, themes, dictionary manager).
- `GKeysKeyboard/` — UIKit `UIInputViewController` keyboard extension.
- `scripts/` — CI packaging and offline data-generation scripts (executed on macOS/Linux CI).
- `reference/` — Place Gboard reference screenshots here (see `reference/README.md`).
- `project.yml` — XcodeGen specification (single source of truth for targets and bundle IDs).

## Building via GitHub Actions (No Mac Required)

Every push to `main` (and manual `workflow_dispatch`) triggers `.github/workflows/build.yml`:

1. Discovers and selects the newest Xcode installed on the macOS runner.
2. Installs `xcodegen` if needed and generates `GKeys.xcodeproj`.
3. Runs `swift test --package-path KeyboardCore`.
4. Archives an unsigned iOS device build (`CODE_SIGNING_ALLOWED=NO CODE_SIGN_IDENTITY=""`).
5. Validates plists, bundle IDs, and versions, then packages `Payload/GKeys.app` into `GKeys.ipa`.
6. Uploads `GKeys-unsigned-ipa` as a workflow artifact.

### Downloading the IPA on Windows

After a workflow run completes, run in PowerShell from the repository root:

```powershell
gh run list --limit 5
gh run download --name GKeys-unsigned-ipa --dir .\dist
```

Your unsigned IPA will be saved at `.\dist\GKeys.ipa`.

## Sideloading on iPhone with Sideloadly (Free Apple ID)

1. Install **Sideloadly** and **iTunes** (non-Microsoft Store version if required by Sideloadly) on Windows, and connect your iPhone via USB (trust the computer on iPhone).
2. Open Sideloadly, drag `dist\GKeys.ipa` into the IPA box, enter your Apple ID, and click **Start**.
3. If prompted for bundle ID / signing options, keep automatic/free-account signing enabled (Sideloadly signs both `GKeys.app` and `GKeysKeyboard.appex`, using 2 of your free Apple ID App IDs).
4. On iPhone: go to **Settings > General > VPN & Device Management**, tap your Apple ID under Developer App, and tap **Trust**.
5. Enable the keyboard:
   - **Settings > General > Keyboard > Keyboards > Add New Keyboard... > GKeys**
   - Tap **GKeys** in the keyboards list and enable **Allow Full Access** (required for haptics and clipboard history).
6. For clipboard history without repeated prompts (Phase 3+):
   - **Settings > Apps > GKeys > Paste from Other Apps > Allow** (or **Settings > GKeys > Paste from Other Apps > Allow**).

### 7-Day Free Apple ID Re-signing

Free Apple ID signatures expire after **7 days** (maximum 3 active sideloaded apps total, and extensions count toward App IDs):
- Re-sideload the IPA with Sideloadly using the **exact same Apple ID** without deleting the app first to preserve local data.

## Troubleshooting

- **"No available App IDs" or 3-app limit:** A free Apple ID allows at most 3 sideloaded apps active on the device and 10 App IDs per 7 days (GKeys uses 2 App IDs: host + keyboard extension).
- **Keyboard does not appear in apps:** Confirm GKeys is added under **Settings > General > Keyboard > Keyboards** and restart the target app. Note that iOS forces the system keyboard in password and phone/number fields.
- **Line ending issues on Windows:** `.gitattributes` enforces `LF` for scripts, configs, and Swift sources.

## License & Data Notes

- Source code in this repository is for personal use.
- No proprietary assets, names, or data from Google/Gboard are included.
- Dictionary and Unicode/CLDR data licenses will be documented here as they are added in Phases 2–3.

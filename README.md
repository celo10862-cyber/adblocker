# VOLT AdBlocker (iOS)

Native SwiftUI app + Safari Content Blocker extension + Apple's DNS Settings API.

## What is implemented
- iOS DNS Settings configuration using DNS-over-HTTPS to AdGuard public DNS.
- Safari Content Blocker extension with a small bundled starter ruleset.
- Local domain rule list and local allowlist storage for app-side management/diagnostics.
- Dashboard, DNS configuration status, Safari extension status, and privacy/limitations screens.
- XcodeGen project and GitHub Actions build workflow.

## Important platform limitations
- This is **not** a packet-inspection VPN. It does not decrypt HTTPS, inspect app payloads, or intercept every request.
- System-wide filtering is performed by the selected external DNS resolver. The app does not host a resolver and does not receive per-query DNS logs.
- The DNS Settings API requires the Network Extension `dns-settings` entitlement and a provisioning profile that contains it. A build may compile without the entitlement but installation/configuration can fail. Apple approval/profile availability is not guaranteed for every developer account.
- DNS Settings must be explicitly enabled by the user in iOS Settings.
- Safari content blocking is separate and must be enabled in Settings > Apps > Safari > Extensions (menu wording can vary).
- The app's locally added rules are not automatically pushed into the external resolver. The bundled Safari rules are static in this starter implementation; dynamic shared rule syncing is not included.
- First-party ads and ads served from the same domains as desired content may evade DNS filtering.
- A third-party VPN, another DNS profile, device management, or carrier policy may conflict.

## Build requirements
- macOS with Xcode 16 or later
- XcodeGen
- iOS 16.0 deployment target

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project VOLTAdBlocker.xcodeproj -scheme VOLTAdBlocker -destination 'generic/platform=iOS' -configuration Release build
```

## Device installation
For a physical iPhone, use a valid Apple signing identity and provisioning profiles for both the app and extension. The app's provisioning profile must include `com.apple.developer.networking.networkextension` with `dns-settings`. The extension has its own bundle identifier and profile. Sideloading does not grant missing Apple entitlements.

## GitHub Actions
The workflow builds an unsigned archive and packages the `.app` as an IPA-shaped artifact for inspection/sideloading experiments. Unsigned packaging is not a substitute for a validly signed installable IPA. Set `IOS_TEAM_ID` and configure signing/profiles if you want a signed device build.

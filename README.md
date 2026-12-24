# Swift Arch (`swift_clean_architecture`)

A modern iOS Clean Architecture boilerplate built with **Swift 6.2**, **SwiftUI**, and a local multi-module **Swift Package (`SwiftArchKit`)**, achieving 1:1 feature, design, and behavioral parity with the sibling Android, Flutter, and React Native Clean Architecture repositories.

---

## Tech Stack (2026 Apple / Swift)

- **Language & Concurrency:** Swift 6.2 (`SWIFT_STRICT_CONCURRENCY = complete`, typed throws, actors, `AsyncStream`, `Sendable`)
- **UI & Design System:** SwiftUI (iOS 18.0+ deployment target) with progressive **iOS 26 Liquid Glass** enhancements, Shadcn-inspired Zinc design tokens, 6 selectable accents, 3 theme modes, and 4 font designs
- **State Management:** `@Observable` (`Observation` framework) + `@MainActor` ViewModels
- **Networking:** Zero-dependency `URLSession` (`HTTPClient`, `GithubRequestBuilder`, `DefaultGithubRemoteDataSource`) with 10s timeouts and clean error mapping
- **Persistence:** `SwiftData` (`@ModelActor` reactive favorites store with graceful in-memory fallback) & `UserDefaults` (app preferences)
- **Security:** Keychain (`Security` framework via `KeychainTokenStore`) + `CompositeTokenProvider` (Environment -> `Info.plist` -> Keychain; never logs credentials)
- **Architecture:** Protocol-based Composition Root (`AppContainer`) over a local Swift Package with strictly separated `Domain`, `Data`, `DesignSystem`, and `Presentation` targets
- **Testing:** `Swift Testing` (`@Test`, `#expect`) across all 4 package test targets (`DomainTests`, `DataTests`, `DesignSystemTests`, `PresentationTests`)

---

## Features & Cross-Platform Parity

Maintains 1:1 parity with `android_clean_architecture`, `flutter_clean_architecture`, and `react_native_clean_architecture`:

- **Home:** Clean Zinc entry screen with navigation to GitHub Search and Settings.
- **GitHub User Search:** Debounced live search, paginated infinite scroll, pull-to-refresh, skeleton loading, empty & retryable error states, and quick access to Favorites.
- **GitHub User Detail:** Profile header, bio, follower/following/repository metrics, location/company/blog metadata, and live favorite toggle synchronized via reactive `AsyncStream`.
- **Favorite Users:** Persistent `SwiftData` favorites list with swipe-to-delete, undo toast (`restoreFavorite`), and instant detail navigation.
- **Appearance & Settings:** Persisted Theme Mode (`System`, `Light`, `Dark`), Accent Color (`Zinc`, `Blue`, `Green`, `Purple`, `Amber`, `Red`), and Font Design (`Default`, `Rounded`, `Serif`, `Monospace`).
- **Launch Screen & App Icon:** Monochrome flame branding with Light (`#FFFFFF`) and Dark (`#09090B`) splash screen (`SplashBackground` / `SplashLogo`).
- **Deep Linking:** Custom `swiftarch://` URL scheme routing directly into the SwiftUI `NavigationStack`.

---

## Architecture & Folder Structure

```text
swift_clean_architecture/
├── App/
│   ├── SwiftArchApp.swift               # @main SwiftUI App entrypoint
│   ├── AppContainer.swift               # Protocol-based Composition Root (DI)
│   ├── Info.plist                       # Display name, URL scheme, Launch Screen, xcconfig keys
│   └── Assets.xcassets/                 # AppIcon, SplashBackground, SplashLogo
├── Config/
│   ├── Base.xcconfig                    # Shared build settings + optional #include? "Secrets.xcconfig"
│   └── Secrets.xcconfig.example         # Template for gitignored local overrides
├── SwiftArch.xcodeproj/                 # Single iOS app target linking local SwiftArchKit
└── Packages/SwiftArchKit/
    ├── Package.swift                    # Local SPM package (iOS 18+ / macOS 15+, Swift 6.2)
    ├── Sources/
    │   ├── Domain/                      # Pure entities, errors, repository protocols, use cases
    │   ├── Data/                        # URLSession, DTOs/Mappers, SwiftData, UserDefaults, Keychain
    │   ├── DesignSystem/                # ZincPalette, AppTheme, reusable cards, skeletons, toasts
    │   └── Presentation/                # SwiftArchRootView, Navigation/DeepLinkParser, ViewModels, Screens
    └── Tests/
        ├── DomainTests/
        ├── DataTests/
        ├── DesignSystemTests/
        └── PresentationTests/
```

### Module Dependency Flow

```text
App (Composition Root)
 ├── Presentation ──▶ Domain, DesignSystem
 ├── Data         ──▶ Domain
 ├── DesignSystem ──▶ Domain
 └── Domain       ──▶ (Foundation only)
```

---

## Optional `GITHUB_TOKEN` Setup

The app works out of the box against the public GitHub REST API (`https://api.github.com`). To raise GitHub API rate limits during development, configure an optional Personal Access Token using either method:

### Option 1: Local `Config/Secrets.xcconfig` (Recommended)

```bash
cp Config/Secrets.xcconfig.example Config/Secrets.xcconfig
```

Edit `Config/Secrets.xcconfig` (already listed in `.gitignore`):

```xcconfig
GITHUB_TOKEN = ghp_your_personal_access_token
// Optional custom API endpoint ($() escapes // in xcconfig files):
// GITHUB_API_BASE_URL = https:/$()/api.github.com
```

`Config/Base.xcconfig` includes `Secrets.xcconfig` optionally (`#include? "Secrets.xcconfig"`), so clean checkouts without `Secrets.xcconfig` build with zero warnings.

### Option 2: Environment Variable

Set `GITHUB_TOKEN` (and optionally `GITHUB_API_BASE_URL`) in the Xcode Scheme's **Run -> Arguments -> Environment Variables**, or pass them when launching from the terminal. Resolution order is:

1. Process Environment (`GITHUB_TOKEN`)
2. Bundle `Info.plist` (`Config/Secrets.xcconfig`)
3. Keychain (`KeychainTokenStore`)

---

## Build, Test, Lint & Deep Links

### Run Package Unit Tests (`Swift Testing`)

```bash
swift test --package-path Packages/SwiftArchKit
```

### Build iOS App (`xcodebuild`)

> Requires the iOS Simulator platform component in Xcode (`xcodebuild -downloadPlatform iOS` if not already installed).

```bash
xcodebuild build \
  -project SwiftArch.xcodeproj \
  -scheme SwiftArch \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO
```

### Lint with `swift-format`

```bash
xcrun swift-format lint --strict --configuration .swift-format --recursive App Packages/SwiftArchKit/Sources Packages/SwiftArchKit/Tests
```

### Test Deep Links on iOS Simulator

Supported routes under the `swiftarch://` scheme:

- `swiftarch://github-list`
- `swiftarch://github-detail/<username>`
- `swiftarch://github-favorites`
- `swiftarch://settings`

Example with a booted iOS Simulator:

```bash
xcrun simctl openurl booted "swiftarch://github-detail/octocat"
```

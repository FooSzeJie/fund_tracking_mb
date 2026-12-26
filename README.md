# Personal Finance Tracking — Mobile (`personal_finance_tracking_mobile`)

Flutter mobile client for **Personal Finance Tracking** — everyday spending recording, monthly revenue & savings review, strictly separated Travel & Event Groups with multi-currency conversion, Light & Dark modes, English / Simplified Chinese (`en`/`zh`) support, and in-app GitHub Releases updates.

## Quick Start

```powershell
flutter pub get
flutter gen-l10n
flutter run
```

## Verification Commands

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

## Releasing Updates via GitHub Releases

1. Bump `version:` in `pubspec.yaml` (always increment the build number after `+`, e.g. `1.0.0+1` → `1.0.1+2`).
2. Build the release APK with your consistent signing key:
   ```powershell
   flutter build apk --release
   ```
3. Create a GitHub Release on `FooSzeJie/fund_tracking_mb` with tag `v<version>` (e.g. `v1.0.1`), add release notes, and attach `build/app/outputs/flutter-apk/app-release.apk`.
4. Users tap **Profile → Check for Updates → Download & Install** to download the `.apk` in-app and launch Android's native installer.

## Backend API Versioning Rule

- All **`1.y.x`** mobile releases target **`/api/v1/...`** (keep API changes additive/backward-compatible).
- **`/api/v2/...`** is reserved for major breaking **`2.0.0`** redesigns on the same Spring Boot server.

For full architecture and product specs, see `../docs/architecture/flutter-structure.md`, `../docs/specs/api-contract.md`, and `../docs/product/scope.md`.

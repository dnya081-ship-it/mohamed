# Codex — release & store readiness

## Environments

| `APP_ENV` | Demo login / seeded mock data | Typical use |
|-----------|-------------------------------|-------------|
| `development` (default) | Yes | Local + Preview |
| `staging` / `testing` | Yes | QA builds |
| `production` | **No** (unless `ENABLE_DEMO_LOGIN=true`) | App Store / Play |

```bash
# Preview (demo emails + in-memory workspace)
flutter build web --release --dart-define=ENABLE_DEMO_LOGIN=true

# Backend integration (API_BASE_URL). Demo accounts still use in-memory data;
# any real /api/login user uses Api* repositories automatically.
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000

# Store / production binary
flutter build appbundle --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://YOUR_API
flutter build ipa --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://YOUR_API
```

API contract for Backend: [`BACKEND_API_CONTRACT.md`](./BACKEND_API_CONTRACT.md).

Demo emails (non-production only): `demo.emp@codex.local` / `demo.dm@codex.local` / `demo.gm@codex.local` — password `12345678`.

## Identifiers

- Android `applicationId` / iOS bundle id: `com.codex.app`
- Display name: **Codex**

Confirm you own `com.codex.app` in Google Play Console and Apple Developer before shipping.

## Still required outside this repo

1. Release keystore + Play App Signing / Apple certificates & provisioning
2. Real Codex launcher icons (replace default Flutter mipmaps / AppIcon)
3. Backend API implementing [`BACKEND_API_CONTRACT.md`](./BACKEND_API_CONTRACT.md) (Flutter `Api*` repositories are ready)
4. Privacy policy URL, account-deletion flow if required by store policy
5. App Store Connect / Play Console listings, screenshots, age rating

## Architecture notes

- Composition root: `lib/bootstrap/app_bootstrap.dart` (always wires Api* + Demo*)
- Session switch: `WorkspaceProvider.loadFor(..., demoSession:)` — demo accounts only
- MVI base: `lib/core/mvi/mvi_controller.dart`
- Login pilot: `lib/features/login/login_mvi.dart` + `LoginScreen` View
- Do not wire Dio inside widgets — only through `ApiService` + repositories

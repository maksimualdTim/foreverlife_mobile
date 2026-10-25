# Forever Life mobile

Flutter personal cabinet for iOS and Android. The website remains Laravel + Inertia + React. The mobile app consumes the same Laravel application through its versioned JSON API.

Production screens use authenticated API data. Mock repositories live only in tests. Laravel owns wallet values, pricing, bonuses, PV, ranks, eligibility, cart quotes and checkout.

## Run

The platform runners and assets already exist. Use the installed Flutter SDK:

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=https://your-laravel-origin --dart-define=WEB_ORIGIN=https://foreverlife.pro
```

Use the Laravel origin without `/api/v1`; the client appends that prefix. `WEB_ORIGIN` is the website origin that MITI videos and images are loaded from (the default is `https://foreverlife.pro`). For local development, the default is `http://127.0.0.1:8000`. Android emulators use the host address `10.0.2.2` instead of loopback. Use an HTTPS origin for release builds.

## Check

```sh
flutter analyze
flutter test
flutter build apk --debug
flutter build ios --simulator --debug --no-codesign
```

The separate live acceptance test requires the guarded `ClientPreviewSeeder` in the Laravel project and an isolated `foreverlife_mobile_test` database. It creates a purchase using disposable test balances:

```sh
flutter test test/live_api_acceptance_test.dart \
  --dart-define=RUN_LIVE_API=true \
  --dart-define=API_BASE_URL=http://127.0.0.1:8011
```

The default test suite skips live and native acceptance tests. Unit and widget tests inject test repositories and do not use real funds or external payment providers.

## Source layout

- `lib/data`: API transport, secure token storage, typed domain models and repositories.
- `lib/core`: existing visual theme, application state and Russian/Uzbek/Kazakh dictionaries.
- `lib/screens`: cabinet, catalog, commerce and authentication screens.
- `lib/widgets`: reusable components and personal-cabinet navigation.
- `test`: transport, models, navigation, forms, periods and acceptance tests.

Source files are formatted and readable. The existing logo, colors, typography and navigation assets are retained. Remote product images come from Laravel.

See [the API contract and screen comparison](docs/API_CONTRACT.md) for endpoint schemas, architecture, verification results and remaining limits.

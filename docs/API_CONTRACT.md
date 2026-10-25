# Mobile integration and verification

Laravel, Inertia and React remain the website. Flutter is a JSON client of the same Laravel application and database. The only third-party runtime packages are `webview_flutter` and `webview_flutter_wkwebview`, which play MITI videos (see below).

## Shared backend operations

- `DashboardService` supplies both Inertia and the mobile dashboard. Expected or settled bonuses, exact total, local currency equivalent, matched PV and remaining activity PV come from Laravel.
- `ShopCatalog::productListing` shares catalog filtering and pagination. Catalog presentation, `CartService`, `OrderService`, wallet posting, settlement, rank and placement services are reused.
- Registration, Telegram verification, recovery and branch selection use the existing controllers, services and Form Requests. Mobile responses contain domain data without Inertia component names or a props envelope.
- Account, dashboard, order and ledger resources select response fields. Orders, cart mutations, notifications and network reads retain their ownership restrictions.

## Authentication and locale

Access tokens expire after 15 minutes. Refresh token families expire after 30 days. Only token hashes are stored. Rotation detects refresh reuse; identical in-flight refresh requests can retry for ten seconds. Password changes, blocked accounts and logout invalidate access. An encrypted `X-Flow-Token` carries anonymous verification and branch state; it does not authenticate an account. Mobile never authenticates from the browser session cookie.

Use `Authorization: Bearer <access_token>`, `Accept: application/json`, and `X-Locale: ru|uz|kk`. Forward `X-Flow-Token` from responses. Refresh with `POST /api/v1/auth/refresh`, a `refresh_token` string, and `X-Refresh-Request` UUID. Logout uses `POST /api/v1/auth/logout` with the refresh token.

Russian is the application and translation fallback. Existing explicit session/cookie/account preferences remain valid. `POST /api/v1/locale` persists the selected language on the account. Flutter securely saves a manual language choice, including through logout and offline language switching. User locale is nullable for existing rows; absent preference means Russian. Registration saves its selected locale.

## Implemented endpoints

All paths below are relative to `/api/v1`. Protected endpoints require a bearer token and obey office maintenance restrictions. Webhook endpoints keep their existing independent authentication and are outside this table.

| Method | Path | Access |
| --- | --- | --- |
| POST | `/auth/logout` | Public / optional bearer |
| GET | `/auth/me` | Bearer |
| POST | `/auth/refresh` | Public / optional bearer |
| GET | `/balance` | Bearer |
| GET | `/balance/recipients` | Bearer |
| POST | `/balance/top-ups` | Bearer |
| GET | `/balance/top-ups/quote` | Bearer |
| POST | `/balance/transfers` | Bearer |
| GET | `/catalog` | Public / optional bearer |
| GET | `/catalog/products` | Public / optional bearer |
| GET | `/catalog/products/{slug}` | Public / optional bearer |
| GET | `/catalog/programs/{program}` | Public / optional bearer |
| GET | `/catalog/programs/{program}/variants/{variant}` | Public / optional bearer |
| GET | `/dashboard` | Bearer |
| GET | `/forgot-password` | Guest flow |
| POST | `/forgot-password` | Guest flow |
| DELETE | `/forgot-password` | Guest flow |
| POST | `/forgot-password/branch` | Guest flow |
| POST | `/forgot-password/resend` | Guest flow |
| POST | `/forgot-password/verify` | Guest flow |
| POST | `/locale` | Public / optional bearer |
| GET | `/login` | Guest flow |
| POST | `/login` | Guest flow |
| GET | `/login/branch` | Guest flow |
| POST | `/login/branch` | Guest flow |
| GET | `/notifications` | Bearer |
| POST | `/notifications/read-all` | Bearer |
| GET | `/notifications/unread-count` | Bearer |
| PATCH | `/notifications/{notification}/read` | Bearer |
| GET | `/orders` | Bearer |
| GET | `/orders/{order}` | Bearer |
| GET | `/partners` | Bearer |
| GET | `/profile` | Bearer |
| PATCH | `/profile/password` | Bearer |
| GET | `/register` | Guest flow |
| POST | `/register` | Guest flow |
| POST | `/register/edit` | Guest flow |
| POST | `/register/resend` | Guest flow |
| GET | `/register/sponsors` | Guest flow |
| POST | `/register/verify` | Guest flow |
| POST | `/reset-password` | Guest flow |
| GET | `/status` | Bearer |
| GET | `/transactions` | Bearer |
| GET | `/tree` | Bearer |
| GET | `/tree/available` | Bearer |
| POST | `/tree/placements` | Bearer |
| GET | `/tree/search` | Bearer |
| GET | `/tree/subtree` | Bearer |
| GET | `/{locale}/cart` | Bearer |
| POST | `/{locale}/cart` | Bearer |
| PATCH | `/{locale}/cart/{item}` | Bearer |
| GET | `/{locale}/checkout` | Bearer |
| POST | `/{locale}/checkout` | Bearer |
| GET | `/{locale}/checkout/regions/{region}/districts` | Bearer |
| GET | `/{locale}/favorites` | Bearer |
| POST | `/{locale}/favorites` | Bearer |
| GET | `/{locale}/packages/{package:slug}/upgrade` | Bearer |

The pre-existing `/api/v1/ledger/transactions` remains a browser-session compatibility endpoint. Flutter uses the new bearer-protected `/api/v1/transactions`.

## Response schemas

All money and PV decimals are strings. Counts and IDs are integers except public IDs, notification IDs and cursor strings. Datetimes use ISO 8601; cabinet display uses Tashkent time. Financial values are never recomputed from catalog prices in the native purchase flow.

| Resource | Contract |
| --- | --- |
| `GET /dashboard?period=<id>` | `{payouts: {period, periods, isCurrent, bonuses: {cashback, invite, binary, source}, total, localTotal, remainingPv, matchedPv, wallets, rank, rankCode, activity, rankVolumes}, user, region}` |
| Period | `{id, starts_at, ends_at, status, year, month}`; future or invalid period falls back to current |
| Activity | `null` or `{is_active, program, personal_pv, personal_pv_without_upgrade, left_pv, right_pv, left_pv_without_upgrade, right_pv_without_upgrade, expires_at, recalculated_at}` |
| `GET /balance` | `{wallet: {balance, gift_balance, asset}, summary: {income, expense, from, to}}` |
| `GET /transactions?limit=&cursor=` | `{data: [{id, type, subtype, direction, amount, asset, wallet, balance_before, balance_after, counterparty, description, occurred_at}], meta: {next_cursor, has_more}}` |
| `GET /orders` | Laravel API resource pagination: `{data: [...], links, meta}`; `per_page` 1–100 |
| `GET /orders/{public_id}` | `{data: {public_id, type, wallet, status, total, original_total, exchange_rate, currency, pv, product_count, created_at, converted_at, delivered_at, delivery_method, delivery_snapshot, items}}` |
| Order item | `{id, type, name, sku, image, quantity, original_price, converted_price, line_total, pv, contents, program, activity_periods, activation}`; activation allows program, granted PV, eligibility, expiry, source and original start |
| `GET /catalog` | `{programs, categories, region}` |
| `GET /catalog/products?category=&q=&cursor=` | `{category, query, products: {data, next_cursor, ...}, region}`; 12 products per cursor page |
| `GET /catalog/products/{slug}` | `{product, related, region}`; translated description, sections, image gallery, stock, price and PV |
| `GET /{locale}/cart` | `{quote: {lines, total, localTotal, points, quantity, currency, rate, available, hasUpgrade}, region}` |
| `GET /{locale}/checkout` | `{quote, regions, wallets, idempotencyKey, region}` |
| `POST /{locale}/checkout` | Validated delivery, wallet and idempotency fields; HTTP 201 `{order}` using the same order resource fields |
| Top-up | Quote returns the existing payment amount, fee and rate. Creation returns `{checkout_url}` |
| Auth flow | Login returns the token pair and public `user`, or `{next: "/login/branch"}`. Register/recovery GET returns verification state and the existing offer/branch fields. Validation is HTTP 422 `{message, errors}` |
| Errors | JSON HTTP 401, 403, 404, 422, 429 and 503 as appropriate. Unexpected server errors do not expose debug traces |

## Inertia → Flutter screen matrix

| Inertia screen | Flutter counterpart and implemented data/actions |
| --- | --- |
| Office / expected payouts | Payouts: period selector, expected/accrued source and note, exact total and local equivalent, period cashback gift amount, all three bonuses, branch turnover, rank/ID and wallet links, activity/program/expiry, personal and branch PV with/without upgrades, matched PV, rank volumes, remaining PV, pending state, refresh and visible-current-period polling |
| Balance | Regular/gift balances, monthly summary, ledger cursors, timestamps, counterparties, wallet type and before/after balances, exact decimal display, transfer and server-priced Payme top-up |
| Status | Current rank and branch volumes, rank achievements, purchase/volume/partner requirements and counted partner identities |
| Personal partners | Auth-scoped search, pagination, public ID, name and registration date |
| Tree | Own/subtree browsing, collapse, downline search, partner activity/rank details and controlled placement with search/pagination and confirmation |
| Order history | Paginated owned orders, statuses, totals and dates |
| Order details / confirmation | Item images, unit prices, quantity, PV, total, package activation/expiry/source, contents, delivery details, wallet, original currency total and rate |
| Settings | Account display, saved language, change password and logout |
| Notifications (web bell) | Mobile notification page, unread/read status, dates, cursor history, mark one/all read and supported cabinet action links |
| Catalog / category / search | Programs and categories, market-aware product search, server cursor pages, loading/empty/error states |
| Product | Gallery, description and sections, stock, price/PV, cart and favorites |
| Program / variant | Program PV/duration, variant selection and contents, package favorite and cart |
| Package upgrades | Server-qualified options, source package, price/PV/expiry/contents and add to cart |
| Cart / checkout | Server quote, quantity updates/removal, package contents, wallet selection, pickup/delivery, regions/districts, address/postal fields, validation and idempotent purchase |
| Favorites | Product/package navigation, saved items and removal |
| Login / branch / register / recovery | Existing account and Telegram verification flows, consent document, sponsor search, resend/edit, password reset |
| Verification / withdrawals | Existing web “coming soon” placeholders; no invented mobile operations |
| Public marketing pages / admin | Outside the mobile personal-cabinet menu |

Implementation coverage does not imply every screen was visually compared on a device. Verification evidence and remaining limits follow below.

## Team navigation investigation

The original video component attached every MP4 source immediately and disconnected only its IntersectionObserver during cleanup. On Team, thirteen videos entered buffering, even with `preload="none"`; the files total about 122 MB. Videos now attach their source only when visible. Cleanup pauses the player, removes the source, cancels media loading and prevents a stale observer callback from restarting playback. Native controls, autoplay for visible muted videos, reduced-motion handling and other animations remain.

The reported frozen navigation did not reproduce locally before the change. The media lifecycle defect is established; it cannot be conclusively identified as the sole cause of every reported freeze. After the change, browser checks passed Home → Team → Home, Team → Catalog, Team → Contacts, repeated transitions, and browser Back/Forward at the available mobile responsive viewport.

## Verification and remaining limits

- Laravel: 481 tests and 5,577 assertions passed. The final suite exited successfully after an existing WebsiteTest data-provider arity warning was corrected.
- Web: TypeScript check, all 1,109 translation keys per locale, client build and SSR build passed. Vite emitted its existing Inertia sourcemap warning.
- Flutter: static analysis and ten unit/widget tests passed; live/native suites are skipped in the default run. The live HTTP acceptance test was run separately and passed against disposable PostgreSQL data.
- The live client acceptance covered login, payouts, catalog search, cart, checkout with test funds, wallet balance, orders, ledger, session restore, locale storage and logout. It passed again with the final exact-decimal models. No external payment or real funds were used.
- Final Android debug APK and iOS simulator app builds passed. An earlier iPhone simulator build also launched successfully.
- Desktop browser and manual simulator UI verification were blocked by the session’s computer-use permission. The existing native secure-storage test was not executed; no integration_test dependency was added.
- External Telegram delivery, live Payme checkout, physical-device behavior and signed release builds were not exercised.
- The live preview seeder refuses any environment except testing with the isolated `foreverlife_mobile_test` database. Laravel regression tests require a separate database ending in `_test`. Normal application data received only the two additive migrations.

## Running and deployment notes

Apply the two new migrations for mobile tokens and nullable user locale. They have been applied to the configured local application database. No website architecture or dependencies changed. This workspace has no Git metadata, so formatting used an explicit changed-file list after Pint rejected `--dirty`.

Build Flutter with the real HTTPS Laravel origin in `--dart-define=API_BASE_URL=https://your-laravel-origin`. For an Android emulator talking to the host, use the emulator host address instead of 127.0.0.1. The default loopback origin is intended for local development. No production deployment was performed.

The readable Dart translation source mirrors the web cabinet dictionaries and falls back to Russian. Future wording changes should keep those shared strings synchronized. Source PHP, TypeScript and Dart are saved as normal formatted code; only standard build outputs are bundled.

Temporary preview processes and the isolated PostgreSQL test server were stopped after verification. The existing website development processes were left running.


## MITI learning module

Menu → «Обучение MITI» opens the same learning module as the website's `/office/miti` (`lib/screens/miti_screens.dart`, data in `lib/data/miti.dart`): first steps, lessons, media, materials, news and events. It uses the `/api/v1/miti/*` endpoints with the same bearer token. Laravel decides access: locked lessons are shown with the status that opens them, playback of a locked video answers 403, and locked material categories are not returned. The content language is the app language (`X-Locale`).

- Video: Laravel returns a signed Bunny player URL that expires after 15 minutes. `BunnyPlayer` (`lib/widgets/bunny_player.dart`) shows it in a WebView with Bunny's player.js. It resumes from the saved position and saves progress about every 15 seconds, on pause, at the end and when the player closes, through `PUT /miti/videos/{id}/progress`. The player page and MITI images are loaded with the website origin as referrer, because the Bunny pull zone refuses requests without one. Set the origin with `--dart-define=WEB_ORIGIN=https://foreverlife.pro` (this is the default).
- Materials: `ApiClient.download` streams the file through the API, which checks access, into the app's temporary folder. The native `foreverlife/links` channel then opens it with `openFile`: the share sheet on iOS, and a FileProvider viewer chooser on Android.
- Tests: `test/miti_test.dart` uses a fake `MitiApi`, injected through `ForeverLifeApp(mitiApi: …)`.

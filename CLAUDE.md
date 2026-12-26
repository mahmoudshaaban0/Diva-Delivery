# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Toolchain

- Flutter is pinned with FVM (`.fvmrc` → 3.47.7; VS Code points at `.fvm/versions/3.47.7`). Prefix commands with `fvm` (e.g. `fvm flutter ...`) so the pinned SDK is used.
- Lints: `very_good_analysis` (strict) with a few rules relaxed in `analysis_options.yaml` (`public_member_api_docs`, `avoid_positional_boolean_parameters`, `unnecessary_type_name_in_constructor`). Formatter page width is 80.

## Commands

```bash
fvm flutter pub get
fvm flutter analyze
fvm dart format lib test

# Run: a flavor is REQUIRED (main.dart looks up the Flavor enum from `appFlavor`
# and throws without one). Env values come from a JSON file per flavor.
fvm flutter run --flavor dev --dart-define-from-file=env/dev.json
fvm flutter run --flavor prod --dart-define-from-file=env/prod.json

# Tests (test/ is currently empty; mockito is available)
fvm flutter test
fvm flutter test test/path/to/file_test.dart --plain-name "test name"

# Code generation (json_serializable models, mockito mocks)
fvm dart run build_runner build --delete-conflicting-outputs

# Localization: regenerates lib/l10n/app_localizations*.dart from the .arb files
fvm flutter gen-l10n

# Flavor native config is generated from flavorizr.yaml
fvm dart run flutter_flavorizr
```

- Xcode builds and archives (e.g. TestFlight from the **prod** scheme) need no extra step: the Flutter "Run Script" build phase calls `ios/scripts/flutter_xcode_backend.sh`, which takes the flavor from the configuration name (`Release-prod` → `prod`) and rebuilds `DART_DEFINES` from `env/<flavor>.json`. Don't rely on `Generated.xcconfig` for env values: `flutter run` / VS Code `pub get` rewrite it, and Xcode reads it before scheme pre-actions run. Bump the build number in `pubspec.yaml` before each upload.
- `env/example.json` lists every key (`BASE_URL` plus the API endpoint keys). `env/dev.json` exists; create `env/prod.json` from the example. `Env.baseUrl` (`lib/core/constants/env.dart`) is empty if no file is passed. `env/dev.json` points at the Odoo staging server. The VS Code "Dev" launch configs pass it; the "Prod" ones pass only `--flavor`.

## Scaffolding with Mason

New code should be generated from the local bricks in `bricks/` (registered in `mason.yaml`), run from the project root:

- `mason make feature` – full feature: data source, response model, repository, cubit + state, screen, skeleton widget, and a `@module` that registers the data source, under `lib/features/<name>/`. Its `post_gen` hook adds `<NAME>_ENDPOINT` to every `env/*.json` and `Env.<name>Endpoint` to `env.dart`, then formats the output.
- `mason make screen` – screen in an existing feature. Its `post_gen` hook also adds an entry to the `AppRoutes` enum and a `GoRoute` in `AppRouter`.
- `mason make cubit` / `mason make bloc` – added to `lib/features/<feature>/presentation/<folder>/` (default folder `bloc`).

DI is injectable: generated repositories are `@lazySingleton`, cubits/blocs `@injectable`, and the data source is registered by the feature's `@module`. After generating, run `fvm dart run build_runner build --delete-conflicting-outputs` (it updates `lib/core/config/di/injectable.config.dart`). The generated code already follows the rules below; if you change a pattern, update the matching brick template too. After editing a brick, run `mason cache clear && mason get`, or Mason keeps using the old copy.

## Architecture

Feature-first layout: `lib/features/<feature>/{data/{datasources,models,repositories},presentation/{bloc,screens}}`, with shared infrastructure in `lib/core/`.

**Startup** (`main.dart` → `app.dart`): set `F.appFlavor` from `--flavor`, install `MyBlocObserver`, `await init()` (get_it setup, global `sl`), then `AppTemplate` provides the app-wide `ThemeCubit` and `LocaleCubit` (lazy singletons, saved through `KeyValueStorage`) and builds `MaterialApp.router` with `AppRouter.router` (go_router, routes named by the `AppRoutes` enum).

**Data flow / error handling** (follow the feature brick):
1. `DataSource` calls `ApiConsumer` (`DioConsumer`: base URL from `Env`, `AppInterceptors`, `PrettyDioLogger` in debug). Status codes below 500 don't throw in Dio. `DioConsumer` turns `DioException`s into `ServerException` subclasses (`lib/core/error/exceptions.dart`).
2. `Repository` never throws. It returns the sealed `Result<T>` (`Success` / `Error`, in `lib/core/networking/result.dart`), catches `ServerException` / `FormatException` / `Exception`, and logs through `AppLogger.instance`.
3. Cubit state extends `BaseState<T>` (`AppStatus` initial/loading/success/failure + `errorMessage`, Equatable, `copyWith`). Cubits `switch` on `Result` with pattern matching.

**Data layer rules**:
- The backend is Odoo JSON-RPC: send `body: {'params': {...}}` and read `response['result']`. HTTP is 200 even on failure, so check `result['success'] == true` and throw a typed exception otherwise (`result['error']` is a code like `not_found`, not user text: the UI shows a localized string). A top-level JSON-RPC `error` is turned into `ServerException` / `SessionExpiredException` by `DioConsumer`.
- Session: `AuthRepository` saves the login token in `AuthTokenStorage` (secure storage, `lib/core/storage/`), `AppInterceptors` sends it as `Authorization: Bearer <token>`, and logout clears it. A `token_missing` / `token_invalid` result (`AppConstants.sessionErrorCodes`) clears the session and goes to login (`AppInterceptors`), and the call fails with `SessionExpiredException`. Every Odoo route is `POST` (GET answers 405), even reads: `apiConsumer.post(endpoint, body: {'params': {}})`.
- Each feature's `@module` uses its fake data source until both `BASE_URL` and that feature's endpoint are set, so a flavor file can switch features to the real API one at a time.
- API endpoint paths live in the env files, not in code. Add each key to `env/example.json` (and the flavor files), expose it as a `String.fromEnvironment` constant on `Env` (`lib/core/constants/env.dart`), and use it as `Env.sendOtpEndpoint`. No `static const _endpoint` strings in data sources.
- All exceptions live in `lib/core/error/exceptions.dart` (extend `ServerException` or one of its subclasses). Don't create per-feature exception files.
- No private helper methods in data sources or repositories (`_unwrap`, `_asMap`, `_guard`). Write the response parsing, and the brick's `try`/`on ServerException`/`on FormatException`/`on Exception` block, inside each method, even though it repeats.

**Cubit state rules**: every cubit state extends `BaseState<T>` (generate it with `mason make cubit`). Emit only through `state.copyWith(...)`. Don't construct a fresh state in `emit(...)`, and don't add private helpers like `_failure()`. Map errors inline in the `switch` on `Result`, exactly like the feature brick does.

**Screen and widget rules**:
- No helper methods or functions in screens: no `Widget _buildX()`, no top-level helper functions, no getters that format data. Screens only compose widgets and hold screen logic (controllers, submit and listener handlers).
- Every piece of UI a screen uses is its own public widget class in its own file under `lib/features/<feature>/presentation/widgets/`, named with the feature prefix (e.g. `LoginPhoneField`, `OtpResendTimer`). Don't use private `_Widget` classes inside the screen file.
- Anything used by more than one feature belongs in the design system as an atom, molecule or organism (`lib/core/design_system/{atoms,molecules,organisms}/`), not in a feature folder.
- Data formatting (phone numbers, dates, digits) belongs in `lib/core/formatters/`, not in widgets or screens.
- Every regular expression lives in `AppRegex` (`lib/core/constants/app_regex.dart`), e.g. `AppRegex.saudiMobile.hasMatch(value)`. Don't declare `RegExp` fields inside widgets, formatters or other classes.
- For spacing use the gap widgets from `tokens/app_spacing.dart` (`gapH4`…`gapH24`, `gapW4`…`gapW24`, scaled getters, not `const`), or `16.vs` / `16.hs` for other values. No `SizedBox(height: …)` / `SizedBox(width: …)` spacers.
- Phone number field only: `AppTextField(alignLeft: true)` starts the cursor and text at the left in both languages, and `+966` always sits on the physical left (`LoginCountryCode`). Other Latin inputs (email, password) use `ltrInput: true`: typed LTR but aligned to the reading start, so in Arabic they sit on the right next to the icon, like the design.
- Read theme and strings inline at each use: `context.colors.textTitle`, `context.typography.bodyS`, `context.localizations.signIn`. Don't cache them in locals (`final colors = context.colors;`, `final l10n = ...`, `final typography = ...`).

**Design system** (`lib/core/design_system/`, atomic layout):
- `tokens/`: `AppColors` and `AppTypography` are `ThemeExtension`s with light/dark variants and `lerp` (the theme change is animated), plus spacing/insets/radius/shadows. Read them with `context.colors` and `context.typography` (`lib/core/utility/extensions.dart`), not hard-coded colors or `Theme.of(context).textTheme`.
- `atoms/` (e.g. `AppText`, which defaults to `typography.bodyM` and takes a `color`, buttons, text field, images) and `organisms/` (bottom sheet, empty/error states). Use these over raw Material widgets.
- `responsive.dart`: `ResponsiveScope` (placed in `MaterialApp.builder`) updates `SizeConfig` against a 375×812 design frame. Size with the `num` extensions `.w .h .r .sp .sw .sh` and the `.vs` / `.hs` spacer widgets. Scale factors are clamped. See `docs/responsive_explained.pdf`.
  - Tokens built from `.w/.h/.r/.sp` must be **getters**, not `static`/top-level fields (fields are computed once and go stale on rotation/resize).
  - Padding: use `AppInsets` (`only(start:, end:, top:, bottom:)`, `symmetric(horizontal:, vertical:)`, `all()`), which applies `.w` to horizontal, `.h` to vertical and `.r` to all-sides values. No raw `EdgeInsets(...)` with unscaled numbers. Spacing: `Row(spacing: 12.w)`, `Column(spacing: 16.h)`, or the `gapW*` / `gapH*` widgets.
  - Text: `context.typography` already returns styles scaled with `.sp` (`AppTypography.scaled`). Never apply `.sp` to those styles again.
  - Don't scale fixed component sizes (button height, borders, dividers). The button atoms use a fixed 46 height, and expanded buttons are capped at 400 wide and centered.

**Toasts**: show short messages with `context.showToast(...)` (`organisms/app_toast.dart`, Figma `Courier/Toast`). A "no connection" failure (state `isOffline`, set when the cubit gets `NoInternetConnectionException`) uses `iconAsset: Assets.vectorsIcWifiOff20` plus a retry action. On screens with a pinned footer, pass `bottomMargin: AppToast.aboveFooterMargin` (or the footer's own clearance, e.g. `LoginFooter.toastClearance`).

**Device permissions**: go through `PermissionService` (`lib/core/services/`, wraps `permission_handler`), never `permission_handler` directly in cubits or widgets. A new permission also needs its Android `<uses-permission>` in `android/app/src/main/AndroidManifest.xml`, and its iOS usage string in `ios/Runner/Info.plist`. iOS plugins build with Swift Package Manager here, so `permission_handler_apple` enables a permission from the `Info.plist` key alone (the `ios/Podfile` macros only matter if the project goes back to CocoaPods). Xcode caches that decision: after adding a key, run `rm -rf ~/Library/Developer/Xcode/DerivedData` and rebuild, or the permission stays compiled out (requests return denied without a prompt, and "Open settings" lands on the main Settings screen). Location is "while using the app" only: never request "Always". The `NSLocationAlwaysAndWhenInUseUsageDescription` key stays in `Info.plist` only because the location plugins still link that API (App Store check ITMS-90683). The screens before a system prompt have one neutral "Continue" button that always opens the prompt: no "Allow" wording and no "Later" / skip (App Review 5.1.1). Onboarding order after sign-in: location (required) → camera & photos (optional) → home. "Already granted, skip this step" is an async `redirect` on the route in `AppRouter` (checked before the screen is built), never a status check in the screen or cubit, which would flash the screen for a moment.

**Reusable pieces from Flow 02** (use these, don't rebuild them):
- Bottom sheets: `showAppBottomSheet(size: AppSheetSize.wrap, child: AppStatusSheet(...))` (Figma `Courier/Bottom Sheet`: status icon, title, text, optional content, two actions).
- `AppSwipeButton` (swipe-to-confirm, idle / checking / disabled; idle has a soft "slide to answer" shine), `AppStatusPill`, `AppDot`.
- Motion: keep it subtle and readable, and respect "reduce motion" (`MediaQuery.disableAnimationsOf`). `AppDot(pulse: true)` / `AppStatusPill(pulse: true)` only for live or attention states (in range, day started, new orders waiting), never for plain legend dots. Repeating animations never settle, so widget tests must use `pump(duration)`, not `pumpAndSettle`.
- Tabs (Home · Orders · Profile) use `persistent_bottom_nav_bar_v2` with go_router: a `StatefulShellRoute.indexedStack` in `AppRouter` builds `MainShell` (`lib/core/routing/main_shell.dart`, `PersistentTabView.router`), and `AppBottomNav` is its `navBarBuilder`: our own Figma-style bar (icon over label on every tab, soft pill on the active one; the pill slides and colors cross-fade when switching). Don't use the package's `StyleXBottomNavBar` styles: they don't match Figma and overflow. Build tab items with `AppBottomNav.item(context, ...)` so colors come from the theme, never a raw `ItemConfig`. One `StatefulShellBranch` per tab, same order as the tabs. A tab's inner screens go as sub-routes of its branch (nav bar stays visible); full-screen flows stay top-level routes. Tab screens don't add their own bottom bar.
- Money: `AppPrice(amount: …)` draws the riyal symbol left of the number (Figma `Icon/Riyal`). Numbers and dates show Western digits in both languages: use `AmountFormatter` and `DateFormatter.formatDayAndDate` / `formatTime`, never a raw `NumberFormat` / `DateFormat`.
- Location and maps: `LocationService` (current position, distance) and `DirectionsService` (open the maps app) in `lib/core/services/`.

**Reusable pieces from Flow 07** (use these, don't rebuild them):
- `AppPageHeader` (organism, Figma `Courier/Page Header`): title + description, optional back button (`onBack`). Inner full-screen screens pass `onBack: () => context.pop()`.
- Settings lists: `AppMenuGroup` holding `AppMenuRow`s (icon box, title, optional value + chevron, `destructive` red variant).
- Read-only details: `AppInfoCard` holding `AppInfoRow`s (label / value, `onCopy`). `AppInfoBanner` is the blue info banner. `AppRadioRow` is a single-choice pill.
- Pickers (`LanguageScreen`, `ThemeScreen`): a column of `AppRadioRow`s plus a "Save" button in `AppFooterBar`, disabled until the selection differs from the current value. Saving calls the cubit (`LocaleCubit.setLocale` / `ThemeCubit.setThemeMode`) and pops.
- `AppFooterBar` (organism): a pinned footer with a top hairline, used as `Scaffold.bottomNavigationBar`.
- `AppStatusSheet`:
  - `iconAsset` and the primary action are optional.
  - `primaryVariant: AppFilledVariant.red` makes the primary action red (destructive confirms).
  - `isPrimaryLoading` shows a spinner on the primary action while its request runs.
- `AppStatusPill(size: AppStatusPillSize.medium)` is the bigger pill.
- Formatters:
  - `LtrFormatter.isolate` / `.code` keeps Latin codes, phone numbers and emails in order inside Arabic text.
  - `NameFormatter.initials` builds avatar initials and skips the Arabic article "ال".
  - `DateFormatter.formatMonthYear` formats month and year.
- Photos: `ImagePickerService` (`lib/core/services/`, wraps `image_picker`). `PermissionService.locationAccess()` returns while in use / denied.

**Reusable pieces from Flow 03** (use these, don't rebuild them):
- `AppPageHeader(action:, bottom:)`: `action` is the 44-px button at the end of the title row (sort, call); `bottom` sits under it (e.g. `AppSearchBar`).
- `AppSearchBar` (molecule, Figma `Courier/Search Bar`): the screen owns the controller; it shows a clear button and a primary border once filled. Pass `WesternDigitsFormatter` when users may type Arabic digits.
- `AppTone` + `AppToneIcon` (atom, Figma `Courier/Tone Icon`): 16-px icon on a soft 32-px circle; blue = info / on the way, green = done, yellow = needs attention, red = failed, neutral.
- `AppStatusChip` (molecule, Figma `Courier/Status Chip`): order status pill with a 6-px dot, colored by `AppTone`. `OrderStatusChip` maps `OrderStatus` to it.
- `AppStatusView` (organism): centered empty / no-results state (status icon, title, text, optional soft 200-wide action).
- `AppInfoCard(title?, icon: AppToneIcon?)`: section cards like the order details. `AppInfoRow` takes exactly one of `value` / `amount` (riyal price) / `trailing`, plus `valueColor`, `onCopy`, `onTap` (link with chevron).
- `AppPrice(showCents: true)` → `1,280.00` (`AmountFormatter.money`). Dates: `DateFormatter.formatDayMonth`, `formatWeekdayDayMonth`, `formatFullDateAndTime`.
- `CallService` (`lib/core/services/`): opens the dialer (`tel:`); with `DirectionsService` for navigation.
- Order details is a top-level route `/order-details/:id` (no tab bar) and takes the tapped `OrderModel` as `extra` for an instant header.

**Reusable pieces from Flow 08** (use these, don't rebuild them):
- `AppLoadErrorView` (organism): full-screen "couldn't load" with nothing cached. `isOffline` → red wifi-off + retry (also reload by yourself on `NetworkInfo.onReconnected`); otherwise the yellow server-error state with retry + "التواصل مع الدعم". `AppStatusView(size: AppStatusViewSize.compact)` is the 16-px-title layout it uses.
- `AppConnectionBanner` (organism): dark "غير متصل · …" / green "عاد الاتصال · …" strip under the header; `AppConnectionStatus.none` collapses it, `bottomSpacing` adds the gap only while visible. Hide `restored` after ~3 s.
- Offline data: the orders repository saves each fresh list (`OrdersCacheDataSource`, `KeyValueStorage`) and returns that copy with `cachedAt` set when offline. Follow the same pattern for other lists that should work offline.
- `AppPushBanner` + `showAppPushBanner(...)` (organism): in-app notification from the top, closes after 4 s, on swipe up, or on tap.
- `AppChip` (molecule, Figma `Courier/Chip`): filter chip, 38 visual / 44 touch.
- Notifications are off while `NOTIFICATIONS_ENDPOINT` is empty (`Env.notificationsEnabled`): no bell, in-app banner, FCM setup or permission prompt.
- Contact support: every support button calls `showAppSupportSheet(context)` (organism; phone and email from `AppConstants`). `LinkService` (`lib/core/services/`) opens web pages (privacy policy) and email drafts.
- `NotificationsCubit` is a `@lazySingleton` provided by `MainShell` (home bell dot, notifications screen, push banner listener). Never close it from a screen. Incoming notifications come from `NotificationsDataSource.watchIncoming()` (NOTE: connect FCM there).
- Skeleton cards with an outline: put `AppSkeleton` *inside* the card around the bars (`OrderCardSkeleton`), or the shimmer fills the whole card.
- Notifications is a sub-route of the home branch (`AppRoutes.notifications` has a relative path).

**Reusable pieces from Flow 04** (use these, don't rebuild them):
- Delivery screen `/delivery/:id` (top-level, no tab bar, `extra: OrderModel`): opened from the order details footer and the pinned order's "متابعة الملاحة". Steps مع الكابتن → في الطريق → تم الوصول → تم التسليم / تعذّر (no location check; the courier sends each step, with his position as `geo_information` when known). Each step has its own route: `goToCustomer` / `arrived` (`GO_TO_CUSTOMER_ENDPOINT`, `ARRIVED_ENDPOINT`) and `reportFailure` with a reason from `getReasons` (`ORDER_REASONS_ENDPOINT`), sent to `NO_ANSWER_ENDPOINT` or `REFUSED_ENDPOINT` by `FailureReasonModel.isRefusal`. The server requires photos for both, so `DeliveryFailedSheet` holds `DeliveryFailedPhotos` (door or place required, extra optional; `DeliveryCubit.captureFailurePhoto`). `HandoverPhotoSlot(path:, isRequired:)` is the shared photo box.
- `OrdersRepository.changes` / `notifyChanged()`: fire after an order changes on the server; `OrdersCubit` reloads on it.
- Map: `flutter_map` with tiles from `Env.mapTileUrl` (`MAP_TILE_URL`, public OpenStreetMap by default: testing only, set a tile provider before going live). `DeliveryMap` shows the courier and the customer only (no route, navigation is in Google / Apple Maps) and fits the camera above a `Scaffold(extendBody: true)` panel.
- `AppCircleIconButton(variant:)`: `tint` (default), `surface` (over the map, with shadow), `green` (call). `onPressed: null` fades it.
- Services: `WhatsAppService.chat(phone)`, `DirectionsService.searchPlace(address)` (orders without coordinates; `OrderModel.hasLocation`), `LocationService.watchPosition()`.

**Reusable pieces from Flow 05** (use these, don't rebuild them):
- Handover screen `/handover/:id` (top-level, no tab bar, `extra: OrderModel`), opened by "تم التسليم" on the delivery screen. One screen, one `HandoverCubit`, pages `HandoverStep.method → cash | bank → proof → confirm → done`; back goes to the previous page (`HandoverCubit.back()`, `PopScope`). The collection pages only show for `order.needsCollection` (unpaid cash on delivery).
- Proof photos: camera only (`PermissionService.requestCamera()`, then `ImagePickerService.pick(camera, rearCamera: true)`); denied shows `HandoverCameraSheet` ("فتح الإعدادات"). Individual: order + house; business: order + storefront + signed invoice; bank transfer adds the receipt (`ProofPhotoKind`, `toJson` is the API key: `shipment`, `residence`, `branch`, `invoice`). Photos stay on the device until the final swipe, then each is uploaded and sent as its attachment id (see **File uploads**).
- The final swipe calls `DELIVERED_ENDPOINT` with the photos first (once, `HandoverState.isDelivered` skips it on a retry), then `COLLECT_PAYMENT_ENDPOINT` (unpaid cash on delivery only; `payment_type` is `cash` / `bank_transfer`, not the orders API `cod`, plus the collected `amount`; the server answers `invalid_status` "must be Delivered first" if it comes before) (`DeliveryRepository.collectPayment` / `delivered`). `DeliveryModule` stays on the fake until every delivery endpoint is set. The company bank account card is left out until the API sends it.
- `AppNextOrderCard` (organism, Figma `Courier/Next Order Card`): `OrdersActiveCard` and `HandoverNextOrderCard` wrap it.
- `AppDashedBorder` (atom): dashed rounded outline (empty photo slot).
- `AmountFormatter.input` (`345.00`, editable amounts) and `AppRegex.amountInput`.

**File uploads**: every photo or PDF goes to `UPLOAD_ENDPOINT` first through `UploadDataSource` (`lib/core/uploads/`, registered by `UploadModule`): one file per call, multipart field `file`, answer `{"success": true, "attachment_id": …, "filename", "mimetype"}` (`AttachmentModel`). Routes that need a file take its `attachment_id`, never base64 (profile `photo`, failure `photos` list, `receipt`, delivered `photos` map). A data source that sends files takes `UploadDataSource` in its constructor, and its `@module` keeps the fake until `UPLOAD_ENDPOINT` is set too. `AppInterceptors` leaves the multipart content type alone for `FormData`.

**Loading skeletons**: content that's loading shows a shimmer skeleton (`shimmer` package), never a centered `CircularProgressIndicator`. Wrap a layout of `AppSkeletonBox`es (`atoms/app_skeleton_box.dart`, `.circle` for avatars) in `AppSkeleton` (`atoms/app_skeleton.dart`, theme colors, sweeps in the reading direction). Each screen gets its own `<Feature>Skeleton` widget that mirrors the real layout (e.g. `HomeSkeleton`). Spinners stay only inside buttons (`AppFilledButton(isLoading: true)`) and the swipe button's checking state.

**OTP input**: use `AppOtpField` (molecule wrapping `pinput`). Keep `pinput` on **6.x**: 7.x is built on the decoupled `material_ui` package and crashes under the framework's `Scaffold`. SMS autofill works through `oneTimeCode` on iOS and `SmsCodeRetriever` (`lib/core/utility/`, `smart_auth` SMS User Consent API) on Android.

**Assets**: put files under `assets/{vectors,rasters,lotties,fonts}/`, then regenerate `lib/core/constants/assets.dart` with the VS Code extension "Flutter Assets Gen" (F1 → `Flutter Assets: Generate`, configured by `flutter_assets:` in `pubspec.yaml`). Don't edit that file by hand. Fields are named `<folder><FileName>` (e.g. `Assets.vectorsIcClock16`). `assets/vectors/` goes through the `vector_graphics_compiler` transformer, so it may only contain `.svg` files. Draw single-color icons with `AppSvgIcon` (tinted from the theme).

**Localization**: English (template `app_en.arb`) and Arabic (RTL) in `lib/l10n/`. Getters are non-nullable. Read strings with `context.localizations`. `Intl.defaultLocale` follows the active locale, so `DateFormat`/`NumberFormat` (`lib/core/formatters/`) use the app language.

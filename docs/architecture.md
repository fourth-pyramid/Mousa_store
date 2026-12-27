# Mousa Store — Architecture Guide

This document describes the production architecture of **Mousa Store**: directory layout, layer boundaries, app startup lifecycle, dependency injection, state management, networking, caching, routing, and error handling.

---

## 1. Architectural Style

Mousa Store follows **Feature-First Clean Architecture** with a shared `lib/core/` foundation:

- **Feature-First**: Every domain capability lives in its own module under `lib/features/<feature_name>/`.
- **3-Layer Separation inside each Feature**:
  - `data/` — Remote/Local DataSources, Data Models (JSON serialization), and `RepositoryImpl` (including in-memory TTL caching).
  - `domain/` — Entities, abstract `Repository` contracts, and single-purpose `UseCase` classes.
  - `presentation/` — `Bloc` / `Cubit` (events & states), `pages/` (screens), and `widgets/` (feature-scoped UI components).

```mermaid
flowchart LR
    UI["Presentation\n(Pages & Widgets)"] -->|"Events / Method Calls"| Bloc["Presentation\n(Bloc / SafeCubit)"]
    Bloc -->|"Calls"| UC["Domain\n(UseCases)"]
    UC -->|"Depends on Interface"| RepoI["Domain\n(Repository Interface)"]
    RepoImpl["Data\n(RepositoryImpl + TtlCache)"] -.->|"Implements"| RepoI
    RepoImpl -->|"Fetches / Saves"| DS["Data\n(Remote / Local DataSources)"]
    DS -->|"HTTP / Storage"| Core["Core Services\n(DioHelper / CacheHelper / AuthService)"]
    Bloc -->|"Emits Immutable State"| UI
```

> **Canonical Implementation Templates**: For exact Flutter & Dart 3 templates of Entities, Models, Remote/Local DataSources, Repositories (`fpdart` `Either<Failure, T>`), UseCases, Blocs, Events, States, Pages, and Views, follow [coding-standards.md](coding-standards.md) on every new feature and refactor.

### Layer Dependency Rules

1. `presentation/` may depend on `domain/`, `core/`, and (pragmatically in existing modules) `data/models/` when entities are typedef'd or shared; prefer referencing domain entities & use cases. **Never** call `DioHelper` or `DataSource` directly from a Page or Widget.
2. `domain/` must remain pure — no `flutter`/`material_ui` widgets, no `Dio`, no `SharedPreferences`.
3. `data/` implements `domain/repositories/` and handles API calls (`DioHelper`), local persistence (`CacheHelper`), and defensive JSON parsing (`JsonParsers`).
4. Cross-feature coupling should go through **Domain Repositories / UseCases** (e.g., `FetchHomeDataUseCase` composes `HomeRepository`, `CategoryRepository`, `BrandRepository`) or shared singleton Blocs registered in `getIt` (`CartBloc`, `FavoriteBloc`, `HomeBloc`).

---

## 2. Repository Structure

```text
lib/
├── main.dart                     # Entry point: parallel preload, DI, router, session-expiry hook
├── firebase_options.dart         # FlutterFire generated config
├── l10n/                         # ARB translations (app_ar.arb, app_en.arb) + generated localizations
├── core/
│   ├── config/                   # AppEnv (.env wrapper)
│   ├── design_system/            # Primitive tokens (colors, typography, spacing, radius, sizes, shadows, durations)
│   ├── di/                       # get_it setup (service_locator.dart, locator.dart)
│   ├── enums/                    # Shared enums (RequestStatus)
│   ├── errors/                   # Failure sealed hierarchy (Freezed)
│   ├── main/                     # AppInitializer, AppContent (MaterialApp.router + Theme/Locale/Connectivity)
│   ├── models/                   # Shared core models (Offer)
│   ├── routing/                  # AppRoutes, typed *Args classes, createAppRouter()
│   ├── service/                  # DioHelper, StabilityInterceptor, CacheHelper, TtlCache, AuthService,
│   │                             # InternetConnectionService, DeepLinkService, PrettyDioLogger
│   ├── theme/                    # AppThemeFactory + BuildContext extensions (context_colors, etc.)
│   ├── utils/                    # ContextExtensions, AppScreenUtils, SafeCubit, event_transformers,
│   │                             # ErrorSanitizer, JsonParsers, KeyedDebouncer, CustomSnackBar, AppLogger, etc.
│   └── widgets/                  # 34 reusable UI components (AppButton, AppImage, AppSkeletonizer, ...)
└── features/
    ├── auth/                     # Login, Signup, OTP, Forgot/Reset Password
    ├── brands/                   # Brands listing
    ├── cart/                     # Cart (auth + guest local cart), Checkout, Payment WebView
    ├── categories/               # Categories listing
    ├── category_items/           # Filtered/paginated product listings (category, brand, offers, recent)
    ├── favorites/                # Wishlist / Favorites
    ├── home/                     # Home dashboard (banners, categories, brands, offers, recent, all products)
    ├── layout/                   # Adaptive app shell (Floating Bottom Nav / NavigationRail)
    ├── notification/             # Push notifications (FCM + AwesomeNotifications) & inbox
    ├── onboarding/               # First-open onboarding flow
    ├── orders/                   # Order history, tracking, details
    ├── policies/                 # Dynamic policy pages by slug
    ├── product/                  # Product details, variants, gallery, reviews
    ├── profile/                  # Profile hub, Contact Us, Privacy Policy
    ├── search/                   # Debounced product search
    └── setting_profile/          # Theme, Language, Account & Address management
```

---

## 3. App Startup Lifecycle

Startup is optimized for fast Time-to-First-Frame (TTFF) with **no blocking network requests** before `runApp()`:

```mermaid
sequenceDiagram
    participant M as main()
    participant I as AppInitializer
    participant DI as getIt (ServiceLocator)
    participant R as GoRouter
    participant AC as AppContent

    M->>M: WidgetsFlutterBinding.ensureInitialized() + Global Error Handlers
    par Parallel Local Preload
        M->>M: dotenv.load()
        M->>M: SharedPreferences.getInstance()
        M->>M: CacheHelper.preloadSecureStorage()
    end
    M->>I: initialize()
    I->>I: CacheHelper.init() (hydrates in-memory token, user, deviceId)
    I->>DI: setupServiceLocator(initialThemeMode, initialLocale)
    I->>I: DioHelper.setDeviceId() + DioHelper.init() + setToken()
    M->>R: createAppRouter(navigatorKey, isFirstOpen)
    M->>M: Wire DioHelper.onSessionExpired -> logout + go('/auth')
    M->>AC: runApp(MultiBlocProvider[ThemeBloc, LanguageBloc] -> AppContent)
    AC->>AC: Post-frame: DeepLinkService.initialize() + PushNotificationService.initialize()
```

### Critical Startup Invariants
- **Never** await network calls in `main()` or `AppInitializer.initialize()`.
- `ThemeBloc` and `LanguageBloc` are seeded synchronously from `SharedPreferences` to prevent light/dark or locale flashes.
- `DeepLinkService` and `PushNotificationService` initialize in `addPostFrameCallback` after the navigator is mounted.

---

## 4. Dependency Injection (`lib/core/di/service_locator.dart`)

All dependencies are registered centrally in `setupServiceLocator()` in strict topological order:

1. **External & Cross-Cutting Services** (`InternetConnectionService`, `IInternetConnectionService`, `StabilityInterceptor`, `AuthService`)
2. **Feature Data Sources** (`*RemoteDataSource`, `*LocalDataSource`)
3. **Repositories** (`*Repository` → `*RepositoryImpl`)
4. **Domain Use Cases** (`*UseCase`)
5. **Blocs & Cubits**

### Registration Lifetime Rules

| Registration Method | When to Use | Examples in Codebase |
| :--- | :--- | :--- |
| `registerSingleton` | Must exist eagerly at startup | `ThemeBloc` |
| `registerLazySingleton` | Stateless services, DataSources, Repositories, UseCases, and **app-wide shared Blocs** | `Dio` interceptors, `AuthService`, all Repos & UseCases, `LanguageBloc`, `HomeBloc`, `CartBloc`, `FavoriteBloc` |
| `registerFactory` | **Screen-scoped Blocs/Cubits** created fresh per route/screen via `BlocProvider(create: (_) => getIt<...>())` | `LoginBloc`, `BrandBloc`, `CategoryBloc`, `ProductBloc`, `SearchBloc`, `CheckoutBloc`, `OrdersBloc`, `OrderDetailsBloc`, `NotificationBloc`, `ContactBloc`, `ProfileBloc`, `PolicyCubit` |
| `registerFactoryParam` | Screen-scoped Blocs requiring runtime parameters | `OtpBloc` (`OtpFlowType`), `CategoryItemsBloc` (`ItemFetchType`, `int?`) |

> **Important**: When providing a **singleton** Bloc (`HomeBloc`, `CartBloc`, `FavoriteBloc`), use `BlocProvider.value(value: getIt<...>())` — **never** `BlocProvider(create: (_) => getIt<...>())`, which would close the singleton when the widget disposes!

---

## 5. State Management (`flutter_bloc` + `freezed`)

### Standard Feature Bloc Pattern
- **Events**: `@freezed sealed class <Feature>Event with _$<Feature>Event`
- **State**: `@freezed abstract class <Feature>State with _$<Feature>State` with a status enum (`RequestStatus` from `lib/core/enums/request_status.dart` or a feature-specific enum like `BrandStatus`), data fields with `@Default(...)`, and `String? errorMessage`.
- **Simple State Holders**: Extend `SafeCubit<State>` (`lib/core/utils/safe_cubit.dart`) so async completions after `close()` safely no-op instead of throwing.

### Concurrency, Freshness & Performance Guards
- **Pagination / Rapid Taps**: Use `transformer: droppable()` from `lib/core/utils/event_transformers.dart` (see `HomeLoadMoreProductsRequested`).
- **Debouncing**: Use `KeyedDebouncer` (`lib/core/utils/keyed_debouncer.dart`) for search or per-item cart quantity updates.
- **Stale Async Protection**: For multi-section or cache-sensitive Blocs (`HomeBloc`), guard emits with `emit.isDone`, a `_generation` counter, and `CacheHelper.catalogCacheKey`.
- **Selective Rebuilds**: Always use `BlocSelector` or `BlocBuilder(buildWhen: ...)` on frequently updating Blocs (`CartBloc`, `HomeBloc`, `ThemeBloc`, `LanguageBloc`).

---

## 6. Networking, Caching & Offline Resilience

### 6.1 `DioHelper` (`lib/core/service/dio_helper.dart`)

Static Dio facade configured from `AppEnv` (`BASE_URL`, `API_TIMEOUT`).

**Interceptor Pipeline (in execution order):**
1. **`StabilityInterceptor`** — Measures request latency & reports timeouts/connection errors to `IInternetConnectionService`. Pass `extra: {StabilityInterceptor.skipKey: true}` for uploads/downloads.
2. **`PrettyDioLogger`** — Active in `kDebugMode` only.
3. **`DuplicateRequestInterceptor`** — Coalesces identical concurrent in-flight `GET` requests into a single network round-trip.
4. **Auth & Session Interceptor**:
   - Injects `Accept: application/json`, `X-Device-Id`, `Accept-Language`, and `Authorization: Bearer <token>`.
   - On `401 Unauthorized`:
     - If user is a **guest** (no access or refresh token), passes error through **without** refreshing or redirecting to login.
     - Otherwise runs **single-flight token refresh** (`_refreshInFlight`), retries the failed request once (`_retriedAfterRefresh`), and triggers `onSessionExpired` once (`_isHandlingSessionExpiry`) if refresh fails.

### 6.2 Local Storage (`CacheHelper`)
- **Hot in-memory cache** initialized once at startup for synchronous reads (`getToken()`, `getUser()`, `getDeviceId()`, `isFirstOpen()`).
- **Sensitive data** (`access_token`, `refresh_token`, `refresh_token_expiry`, `user_data`) stored in `FlutterSecureStorage` (auto-migrates legacy `SharedPreferences` keys).
- **Preferences** (`themeMode`, `appLanguage`, `is_first_open`, `device_id`) stored in `SharedPreferences` and **preserved across logout** (`CacheHelper.clearAll()`).
- **`CacheHelper.catalogCacheKey`**: Composite key `'$language|$_sessionRevision'` — automatically busts catalog caches on language change or login/logout.

### 6.3 In-Memory TTL Cache (`TtlCache<T>`)
- Default TTL: **5 minutes** (`lib/core/service/ttl_cache.dart`).
- Keyed by `CacheHelper.catalogCacheKey`.
- Coalesces concurrent loads (`_inFlight`) and **never overwrites cached data with a failed refresh**.
- Repositories expose `invalidateCache()` for pull-to-refresh or logout resets.

### 6.4 Connectivity & Offline Support
- `InternetConnectionService` monitors connectivity and request latency/failures.
- `InternetConnectionWrapper` wraps the entire app in `AppContent.builder` to display offline/unstable connection UI.
- Screens that should reload automatically when network returns mix in `AutoRefreshOnReconnect` (`lib/core/widgets/auto_refresh_on_reconnect.dart`).

---

## 7. Routing & Deep Linking (`lib/core/routing/`)

- **Router**: `GoRouter` built via `createAppRouter(...)` in `lib/core/routing/app_router.dart`.
- **Route Constants & Payloads**: All path strings and typed `*Args` payload classes live in `lib/core/routing/app_routes.dart`.
  - Use path helpers for parameterized routes: `AppRoutes.productPath(id)`, `AppRoutes.orderDetailsPath(id)`, `AppRoutes.policyPath(slug)`.
  - Pass complex arguments via `extra: const SomeArgs(...)` — never untyped `Map<String, dynamic>`.
- **App Shell**: `StatefulShellRoute.indexedStack` manages 4 persistent tabs (`/home`, `/cart`, `/favorites`, `/profile`) rendered by `LayoutPage` (Floating Bottom Nav on `< 600px`, `NavigationRail` on `>= 600px`).
- **Full-Screen Sub-Routes**: Nested under `/home` with `parentNavigatorKey: navigatorKey` so `context.go(...)` and deep links always preserve `/home` underneath the stack.
- **Deep Link Normalization**: `redirect` normalizes `mousastore://product/:id` and `/product/:id` → `/home/product/:id`, and validates numeric IDs safely (falling back to `/home`).
- **Testability**: `createAppRouter` accepts optional `shellBuilder`, `branchBuilders`, and `pageBuilders` so routing tests run without wiring real Blocs.

---

## 8. Data Modeling & Error Handling

### Models & Entities
- Use `@Freezed(toJson: false, fromJson: false)` with explicit defensive `fromJson` / `toJson` factories (see `Brand` in `lib/features/brands/domain/entities/brand.dart`).
- Use `JsonParsers.toInt` / `toIntOrNull` / `toDouble` / `toDoubleOrNull` (`lib/core/utils/json_parsers.dart`) because backend APIs may return numeric values as either numbers or strings.

### Error Handling & Sanitization
- `DioHelper` catches `DioException` and throws `CustomDioError` with a localized, sanitized message.
- `sanitizeErrorMessage(...)` (`lib/core/utils/error_sanitizer.dart`) strips `Exception:` prefixes and blocks raw backend/SQL/Laravel/HTML internals (`SQLSTATE`, `PDOException`, `Eloquent`, `<!doctype html`, etc.) from ever reaching end users.
- `CustomSnackBar.show(...)` runs `sanitizeErrorMessage` again as a final defense-in-depth layer.
- `Failure` sealed class (`lib/core/errors/failures.dart`) defines typed failure variants (`server`, `network`, `cache`, `auth`, `validation`, `unknown`).

---

## 9. Guest Mode & Auth Flow

- Users can browse catalog, search, and add items to a **Guest Cart** (`GuestCartLocalDataSource`) without logging in.
- Protected actions prompt login via `showLoginDialog` (`lib/core/utils/show_login_dialog.dart`) or navigate to `AppRoutes.auth` with `AuthArgs(returnOnSuccess: true)`.
- `AuthService` (`ChangeNotifier`) is the central auth state coordinator: handles `login`, `updateToken`, `updateUser`, and `logout` (clears cache, resets `HomeBloc`, clears Dio token, silently refreshes `CartBloc`, updates FCM token).

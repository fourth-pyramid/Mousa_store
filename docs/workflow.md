# Mousa Store — Development Workflow & Playbook

This playbook defines **how every task is executed** in Mousa Store — from understanding requirements to writing code, testing, and verifying quality before completion.

---

## 1. Standard Task Lifecycle (Every Task)

```text
1. Read Context  ──▶  2. Plan & Scope  ──▶  3. Implement  ──▶  4. Codegen / l10n  ──▶  5. Test & Analyze  ──▶  6. Verify & Commit
```

### Step 1: Read Context First
- Check [design-system.md](design-system.md) for any UI work, [architecture.md](architecture.md) for system structure, and **[coding-standards.md](coding-standards.md)** for the exact unified Dart 3 & Flutter templates for Views, Pages, Models, Entities, DataSources, Repositories, Blocs, Events, and States.
- If integrating an API endpoint, check `Mousa_Store.postman_collection.json` in the repo root and `lib/core/config/app_env.dart` for URL structure.

### Step 2: Plan & Scope
- Keep changes **focused and minimal** — avoid touching unrelated modules.
- Identify which layers are affected (`data`, `domain`, `presentation`, `core`, `l10n`, `test`).
- Confirm whether a Bloc should be a **factory** (screen-scoped) or **lazy singleton** (shared across tabs).

---

## 2. Task-Specific Playbooks

### Playbook A: Adding a New Feature

1. **Create the feature folder** under `lib/features/<feature_name>/`:
   ```text
   lib/features/<feature_name>/
   ├── data/
   │   ├── datasources/<feature>_remote_data_source.dart
   │   ├── models/<feature>_model.dart
   │   └── repositories/<feature>_repository_impl.dart
   ├── domain/
   │   ├── entities/<entity>.dart
   │   ├── repositories/<feature>_repository.dart
   │   └── usecases/<action>_use_case.dart
   └── presentation/
       ├── bloc/
       │   ├── <feature>_bloc.dart   (or <feature>_cubit.dart extending SafeCubit)
       │   ├── <feature>_event.dart
       │   └── <feature>_state.dart
       ├── pages/<feature>_view.dart (or <feature>_page.dart)
       └── widgets/...
   ```
2. **Data Layer**:
   - Define abstract DataSource + `Impl` using `DioHelper.getData` / `postData` / `putData` / `deleteData`.
   - Parse JSON defensively using `JsonParsers` (`lib/core/utils/json_parsers.dart`).
   - Add `TtlCache` keyed by `CacheHelper.catalogCacheKey` in `RepositoryImpl` if the data is read-heavy catalog data, and expose `invalidateCache()`.
3. **Domain Layer**:
   - Keep entities immutable with `@Freezed(toJson: false, fromJson: false)` (or `const` value classes).
   - Create focused single-responsibility `UseCase` classes with `call(...)`.
4. **Presentation Layer**:
   - Define `@freezed` Events (`sealed class`) and State (`abstract class`).
   - Use `droppable()` transformer for paginated load-more events and `KeyedDebouncer` for live search/quantity inputs.
   - Build responsive UI using `context.colors`, `context.typography`, `context.spacing`, `context.radius`, `context.l10n`, and `lib/core/widgets/` (`AppSkeletonizer`, `AppEmptyState`, `AppErrorState`, `AppImage`, `AppButton`).
5. **Wire Dependency Injection**:
   - Register DataSource → Repository → UseCase → Bloc/Cubit in `lib/core/di/service_locator.dart` in the matching numbered section (2, 3, 4, 5).
6. **Wire Routing**:
   - Add path constant (and path helper / typed `*Args` class if needed) in `lib/core/routing/app_routes.dart`.
   - Add `GoRoute` in `lib/core/routing/app_router.dart` using `resolvePage(...)` and `_buildPage(...)` so tests can override pages cleanly.
7. **Run Codegen & Write Tests**:
   - Run `dart run build_runner build --delete-conflicting-outputs`.
   - Add unit/Bloc tests under `test/features/<feature_name>/`.

---

### Playbook B: Building or Updating UI

- [ ] Import `package:material_ui/material_ui.dart` and `package:mousa_store/core/utils/context_extensions.dart`.
- [ ] Reuse existing components from `lib/core/widgets/` (`AppButton`, `AppTextField`, `AppImage`, `AppBottomSheet`, `AppSkeletonizer`, `AppEmptyState`, `AppErrorState`, `ProductGridCard`, `CustomSnackBar`).
- [ ] Zero hardcoded hex colors, zero hardcoded font names, zero hardcoded user-facing strings.
- [ ] Add all new strings to **both** `lib/l10n/app_ar.arb` and `lib/l10n/app_en.arb`, then run `flutter gen-l10n`.
- [ ] Use directional padding/positioning (`EdgeInsetsDirectional`, `PositionedDirectional`) so Arabic RTL mirrors cleanly.
- [ ] Use **`CustomScrollView` with Slivers** (`AppSliverList`, `AppSliverGrid`, `SliverList.builder`, `SliverGrid`, `SliverPadding`, `SliverToBoxAdapter`, `AppSkeletonizerSliver`) instead of `ListView` / `GridView` / `shrinkWrap: true`.
- [ ] Handle all 4 UI states explicitly: **Loading** (`AppSkeletonizer` / `AppSkeletonizerSliver`), **Success**, **Empty** (`AppEmptyState`), **Error** (`AppErrorState` with retry).
- [ ] Respect dark mode: no `AppShadows.card` in dark mode (use `isDark ? AppShadows.cardDark : AppShadows.card` + subtle border).
- [ ] Check responsive behavior across `< 360px`, `360–599px`, `600–839px`, and `>= 840px` using `AppBreakpoints` / `AppScreenUtils` / `ResponsiveConstrainedBox`.
- [ ] Avoid unnecessary rebuilds: wrap expensive subtrees with `const`, use `BlocSelector` / `buildWhen`, and avoid allocating objects inside `build()`.

---

### Playbook C: Fixing a Bug

1. **Reproduce & Trace**: Identify the exact failing path (Bloc, Repository, DataSource, Router, or Widget) — never guess or apply symptom-level patches.
2. **Write a Regression Test First** (or alongside the fix) that fails before the fix and passes after it.
3. **Check Cross-Cutting Side Effects**:
   - Does the fix interact with guest mode (no token)?
   - Does it handle language switches (`catalogCacheKey`), logout resets, or offline/reconnect (`AutoRefreshOnReconnect`)?
   - Can an async call finish after widget/cubit disposal (`mounted`, `emit.isDone`, `SafeCubit`)?
4. **Run Analyzer & Tests** to confirm zero regressions.

---

### Playbook D: Refactoring

- Keep behavior identical unless explicitly changing requirements.
- Ensure existing tests pass **before** and **after** refactoring.
- Prefer deleting dead code over commenting it out (`unused_element`, `unused_import`, `dead_code` are warnings in `analysis_options.yaml`).
- Update `docs/` if an architectural pattern, token, or widget contract changes.

---

## 3. Code Quality & Strict Linter Rules (`analysis_options.yaml`)

This repository enforces **strict Dart type safety** (`strict-casts`, `strict-inference`, `strict-raw-types`, `implicit-casts: false`, `implicit-dynamic: false`). Follow these rules while writing code to pass `flutter analyze` on the first run:

| Category | Enforced Rules |
| :--- | :--- |
| **Imports** | `always_use_package_imports` (use `package:mousa_store/...`), `directives_ordering` (dart → package alphabetical), use `package:material_ui/material_ui.dart` (not `flutter/material.dart`). |
| **Types & Signatures** | `always_declare_return_types`, `type_annotate_public_apis`, `omit_local_variable_types`, `avoid_types_on_closure_parameters`, `avoid_dynamic_calls`, `always_put_required_named_parameters_first`. |
| **Exceptions** | `avoid_catches_without_on_clauses` & `avoid_catching_errors` → use `on Object catch (e)` (or specific exception types like `on DioException catch (e)`), never bare `catch (e)` in new code. |
| **Async & Leaks** | `unawaited_futures` & `discarded_futures` → wrap intentional fire-and-forget calls in `unawaited(...)`. `cancel_subscriptions` & `close_sinks` are **errors**. `use_build_context_synchronously` is enforced (guard with `if (!context.mounted) return;`). |
| **Performance** | `prefer_const_constructors`, `prefer_const_literals_to_create_immutables`, `prefer_final_locals`, `use_colored_box`, `use_decorated_box`, `sized_box_shrink_expand`, `avoid_unnecessary_containers`. |
| **Style** | `prefer_single_quotes`, `require_trailing_commas`, `prefer_expression_function_bodies`, `use_super_parameters`, `sort_child_properties_last`, `cascade_invocations`, `avoid_print` (use `AppLogger.debug`). |

---

## 4. Code Generation & Localization Commands

Run these whenever applicable:

```bash
# After adding/modifying any @freezed entity, event, state, or Failure
dart run build_runner build --delete-conflicting-outputs

# After adding/modifying keys in lib/l10n/app_ar.arb or lib/l10n/app_en.arb
flutter gen-l10n
```

> Never manually edit `*.freezed.dart` or `lib/l10n/app_localizations*.dart`.

---

## 5. Testing Standards

Tests mirror `lib/` under `test/`:
- `test/core/...` — Core services, router, interceptors, helpers, responsive matrix, reusable widgets.
- `test/features/<feature>/...` — Bloc/Cubit tests and widget/view tests.

### Standard Testing Stack
- **`mocktail`** for mocks (`class MockBrandRepository extends Mock implements BrandRepository {}`).
- **`bloc_test`** for Bloc/Cubit state transition assertions (`blocTest<MyBloc, MyState>(...)`).
- **`fake_async`** for debounce, timer, and TTL cache tests.
- **Router tests**: Use `createAppRouter(..., shellBuilder: ..., branchBuilders: ..., pageBuilders: ...)` so route redirects and arguments are tested cleanly in isolation.

### Commands
```bash
# Run a single test file
flutter test test/features/brands/brand_bloc_test.dart

# Run all tests
flutter test
```

---

## 6. Post-Task Performance, FPS & Rebuild Audit (Mandatory)

After completing any feature, UI change, or state-management edit, audit the changed code for **widget rebuilds, frame timing (FPS), and memory/scrolling performance** before finishing:

### 6.1 Widget Rebuilds Audit
- [ ] **Narrow Bloc Subscriptions**: Use `BlocSelector` or `BlocBuilder(buildWhen: ...)` — never rebuild an entire page when only a badge, price, or single section changes.
- [ ] **Scoped Inherited Lookups**: Use `MediaQuery.sizeOf(context)`, `MediaQuery.paddingOf(context)`, `MediaQuery.devicePixelRatioOf(context)`, and `MediaQuery.disableAnimationsOf(context)` instead of `MediaQuery.of(context)`.
- [ ] **Zero Heavy Work in `build()`**: No sorting, filtering, JSON parsing, regex creation, `ThemeData` allocation, or controller creation inside `build()`.
- [ ] **Const & Leaf Extraction**: Mark static subtrees `const` and extract stateful/animated leaves into small dedicated widgets so parent builds stay cheap.
- [ ] **Async & Event Throttling**: Use `droppable()` for pagination/load-more and `KeyedDebouncer` for live search or rapid quantity taps; verify no duplicate network calls fire on rebuilds.

### 6.2 FPS & Rendering Budget Audit (Target: 60 / 120 FPS, 0 Jank)
- [ ] **Isolate Repaints**: Wrap continuously animated widgets (shimmers, floating/pulsing empty states, carousels, overlays) in `RepaintBoundary`.
- [ ] **CustomScrollView + Lazy Slivers (No `ListView` / `GridView`)**: Always use `CustomScrollView` with `AppSliverGrid`, `AppSliverList`, `SliverList.builder`, `SliverGrid`, `SliverPadding`, and `SliverToBoxAdapter` instead of `ListView`, `GridView`, or `shrinkWrap: true` / eagerly rendered long `Column`s.
- [ ] **Image Decoding & Memory**: Always use `AppImage` so `memCacheWidth`/`memCacheHeight`/`cacheWidth`/`cacheHeight` are sized to physical pixels (preventing raster jank & OOM on scroll).
- [ ] **Avoid Expensive `saveLayer()` Operations**: Avoid `BackdropFilter`, `ColorFiltered`, or animating raw `Opacity` over complex scrolling lists; prefer `FadeTransition`, `AnimatedContainer`, `ColoredBox`, and `DecoratedBox`.
- [ ] **Smooth Transitions**: Never block UI frames with synchronous disk I/O or unawaited heavy loops during navigation, tab switches, or scroll.

### 6.3 Performance Verification
- Run performance regression tests whenever touching Blocs, caching, lists, or debouncing:
  ```bash
  flutter test test/core/performance_helpers_test.dart test/features/home/home_performance_test.dart test/features/cart/cart_quantity_performance_test.dart
  ```
- For UI-heavy or scroll-heavy changes when a device/emulator is connected, inspect **Profile Mode** (`flutter run --profile`) with Flutter DevTools **Performance** (UI/Raster frame times < `16.6ms` at 60Hz / `< 8.3ms` at 120Hz) and **Track Widget Rebuilds** to confirm no unnecessary rebuild storms or dropped frames.
- For sensitive subtrees (badges, carousels, list items), add a lightweight widget test asserting rebuild counts when unrelated state changes.

---

## 7. Definition of Done (Verification Checklist)

Before marking **any** task complete or opening a PR, verify every applicable item:

- [ ] **Static Analysis**: `flutter analyze` passes with **0 errors** and **0 new warnings/lints**.
- [ ] **Tests**: `flutter test` passes (including new unit/Bloc/widget tests covering the change).
- [ ] **Performance, FPS & Rebuilds Audit**: Completed Section 6 (no unnecessary rebuilds, no scroll jank/heavy ops in `build()`, `AppImage` + `RepaintBoundary` + `BlocSelector`/`buildWhen` verified, performance tests pass).
- [ ] **Codegen Up-to-Date**: All `.freezed.dart` and `app_localizations*.dart` files are regenerated and committed.
- [ ] **Localization Parity**: Every new key exists in both `app_ar.arb` and `app_en.arb` with accurate translations.
- [ ] **Design System Compliance**: No hardcoded colors/fonts/strings; uses `context.colors`, `context.typography`, `context.spacing`, `context.radius`, and core widgets.
- [ ] **Matrix Sanity Check**: Verified for Light + Dark mode, Arabic RTL + English LTR, Guest + Authenticated states, and Phone + Tablet widths.
- [ ] **No Debug Artifacts**: No `print(...)` calls, no leftover TODO hacks, no secrets committed (`.env` stays untracked).

---

## 8. Git Commit Conventions

Follow **Conventional Commits** matching the repository history:

```text
<type>: <short imperative summary>
```

| Type | When to Use |
| :--- | :--- |
| `feat:` | New user-facing feature or core capability |
| `fix:` | Bug fix |
| `perf:` | Performance or rebuild optimization |
| `refactor:` | Code restructuring without behavior change |
| `test:` | Adding or updating tests |
| `docs:` | Documentation updates (`docs/`, `README.md`) |
| `chore:` | Dependencies, build config, tooling |

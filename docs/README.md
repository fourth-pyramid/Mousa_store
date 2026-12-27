# Mousa Store — Engineering Documentation

Welcome to the engineering documentation for **Mousa Store** (`mousa_store`), a bilingual (Arabic / English) Flutter e-commerce mobile application.

Use this folder as the **single source of truth** before starting any new feature, bug fix, UI update, or refactor.

---

## Documentation Map

| Document | Purpose | Read Before |
| :--- | :--- | :--- |
| [Design System](design-system.md) | Color tokens, typography (`ReadexPro`), spacing, radii, sizes, shadows, motion, responsive breakpoints, RTL/l10n, and reusable `core/widgets` catalog. | Building or modifying any UI screen, widget, theme, or layout. |
| [Architecture](architecture.md) | Feature-first Clean Architecture, startup lifecycle, DI (`get_it`), state management (`flutter_bloc` + `freezed`), networking (`DioHelper`), caching (`TtlCache`, `CacheHelper`), routing (`go_router`), and error handling. | Adding features, APIs, Blocs/Cubits, routes, models, or touching `core/`. |
| [Coding Standards & Blueprints](coding-standards.md) | **Canonical Flutter & Dart 3 templates** for Entities, Models, Remote/Local DataSources, Repositories (`Either<Failure, T>`), UseCases, Blocs, Events, States, Pages, and Views (`CustomScrollView` + Slivers). | Writing **any** new class, screen, Bloc, model, or data source. |
| [Workflow & Playbook](workflow.md) | Step-by-step playbooks for every task type, strict analyzer/lint rules, code generation commands, testing standards, performance/FPS/rebuild audit, and Definition of Done. | Starting, implementing, testing, or reviewing **any** task. |

---

## Project Snapshot

| Area | Technology / Convention |
| :--- | :--- |
| **SDK** | Flutter / Dart `^3.10.0` |
| **UI Package** | `package:material_ui/material_ui.dart` (used project-wide instead of `package:flutter/material.dart`) |
| **State Management** | `flutter_bloc` (`^9.1.1`), `freezed` (`^4.0.1`), `SafeCubit` |
| **Dependency Injection** | `get_it` (`^9.2.0`) via `lib/core/di/service_locator.dart` |
| **Navigation** | `go_router` (`^18.2.1`) via `lib/core/routing/app_router.dart` & `app_routes.dart` |
| **Networking** | `dio` (`^5.9.1`) via `DioHelper` + `StabilityInterceptor` + `DuplicateRequestInterceptor` |
| **Storage & Secrets** | `flutter_secure_storage`, `shared_preferences`, `flutter_dotenv` (`.env`) |
| **Localization** | `flutter_localizations` + `intl` (`lib/l10n/app_ar.arb`, `app_en.arb`), default locale `ar` |
| **Responsive Layout** | Native `AppBreakpoints`, `AppScreenUtils`, `ResponsiveConstrainedBox` (no `flutter_screenutil`) |
| **Loading & Media** | `AppSkeletonizer` (`skeletonizer`), `AppImage` (`cached_network_image`) |
| **Testing** | `flutter_test`, `bloc_test`, `mocktail`, `fake_async` |

---

## Quick Commands

```bash
# Install dependencies
flutter pub get

# Generate Freezed files (*.freezed.dart)
dart run build_runner build --delete-conflicting-outputs

# Generate Localization files after editing lib/l10n/*.arb
flutter gen-l10n

# Run static analysis (strict mode enabled)
flutter analyze

# Run full test suite
flutter test
```

---

## Golden Rules (TL;DR)

1. **Always check existing core widgets & tokens first** — never hardcode colors, font families, spacing, or build duplicate buttons/inputs/loaders.
2. **Import `package:material_ui/material_ui.dart`** and use **package imports** (`package:mousa_store/...`) everywhere.
3. **Keep layers clean**: `Presentation (UI/Bloc)` → `Domain (UseCase/Repository/Entity)` → `Data (RepositoryImpl/DataSource/Model)`.
4. **Support both themes & both locales**: every UI change must work in Light + Dark mode, Arabic (RTL) + English (LTR), and Phone + Tablet widths.
5. **Verify before finishing**: zero analyzer errors/warnings, passing tests, and a post-task **Performance, FPS & Rebuilds Audit** for every UI or state change.

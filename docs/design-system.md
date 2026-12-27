# Mousa Store — Design System Guide (SPORTCORE)

This document defines the visual language, design tokens, theme extensions, responsive rules, localization standards, and reusable widget catalog implemented in `lib/core/design_system/`, `lib/core/theme/`, and `lib/core/widgets/`.

---

## 1. Visual Philosophy

- **Identity**: Neutral Graphite minimalism paired with a high-contrast Crimson Accent (`#E10600`) for primary CTAs, active tabs, badges, and sale highlights.
- **Typography**: Single unified bundled variable font **`ReadexPro`** (`assets/fonts/ReadexPro-Variable.ttf`) tuned for balanced Arabic and English readability.
- **Light vs. Dark Mode**:
  - **Light Mode** uses crisp white backgrounds (`#FFFFFF`), soft neutral surfaces (`#F5F5F5`), subtle hairlines (`#E9E9E9`), and soft layered shadows (`AppShadows.card`, `AppShadows.subtle`).
  - **Dark Mode** uses deep graphite surfaces (`#0B0B0B` → `#161616` → `#222222`) and relies on **surface elevation steps and subtle hairlines instead of shadows** (`AppShadows.cardDark = []`).
- **Accessibility**: Minimum interactive touch target is `48px` (`AppSizes.minTouchTarget`). `AppSkeletonizer` automatically respects `MediaQuery.disableAnimationsOf(context)`.

---

## 2. How to Access Tokens (Mandatory Pattern)

Import **one** barrel file in presentation files:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
```

> `context_extensions.dart` re-exports `design_system.dart`, giving you `context.colors`, `context.typography`, `context.spacing`, `context.radius`, `context.sizes`, `context.shadows`, `context.durations`, `context.l10n`, `context.theme`, plus `AppBreakpoints`, `AppScreenUtils`, and `ResponsiveConstrainedBox`.

### Non-Negotiable Token Rules

- **DO** use `context.colors.*` for **every** color in UI widgets (`lib/core/widgets/` and `lib/features/*/presentation/`) so Light and Dark modes resolve automatically.
- **DO** use `context.typography.*` for all `TextStyle`s (override with `.copyWith(...)` only when necessary).
- **DO** use `context.spacing.*`, `context.radius.*`, `context.sizes.*`, `context.durations.*`, and `context.shadows.*`.
- **DO NOT** use `AppColorTokens.*`, `Color(0xFF...)`, `Colors.grey[...]`, raw `fontFamily`, or magic border radii inside UI widgets.
- **Exceptions for `AppColorTokens.*` only:** token/theme definitions (`app_colors.dart`, `context_colors.dart`, `app_theme.dart`), background services without a `BuildContext` (e.g., `push_notification_service.dart`), and intentionally fixed-dark overlays where contrast must not invert in Light mode (e.g., `auth_header.dart`, `onboarding_page.dart`, `onboarding_item.dart`).
- **DO NOT** import `package:flutter/material.dart` — use `package:material_ui/material_ui.dart`.

---

## 3. Design Tokens Reference

### 3.1 Colors (`lib/core/design_system/app_colors.dart` & `context_colors.dart`)

#### Primitive Palette (`AppColorTokens` — internal theme definition only, never call directly in UI widgets)

| Role | Light Token | Hex | Dark Token | Hex |
| :--- | :--- | :--- | :--- | :--- |
| **Primary** | `primary` | `#111111` | `darkTextPrimary` | `#FFFFFF` |
| **Background** | `background` | `#FFFFFF` | `darkBackground` | `#0B0B0B` |
| **Surface** | `surface` | `#F5F5F5` | `darkSurface` | `#161616` |
| **Surface Strong** | `surfaceStrong` | `#E9E9E9` | `darkSurfaceStrong` | `#222222` |
| **Text Primary** | `textPrimary` | `#111111` | `darkTextPrimary` | `#FFFFFF` |
| **Text Secondary** | `textSecondary` | `#666666` | `darkTextSecondary` | `#B3B3B3` |
| **Text Muted** | `textMuted` | `#999999` | `darkTextMuted` | `#777777` |
| **Accent / Brand CTA** | `accent` | `#E10600` | `accent` | `#E10600` |
| **Success** | `success` | `#16A34A` | `success` | `#16A34A` |
| **Error** | `error` | `#DC2626` | `error` | `#DC2626` |
| **Warning** | `warning` | `#D97706` | `warning` | `#D97706` |
| **Info** | `info` | `#2563EB` | `info` | `#2563EB` |

#### Semantic Accessor (`context.colors.*`)

| Token | Usage |
| :--- | :--- |
| `primary` / `onPrimary` | Primary solid buttons, active borders, high-emphasis ink. |
| `accent` / `secondary` / `onSecondary` | Brand CTA buttons, active tab indicators, discount tags, cart badge. |
| `background` | Page scaffold background. |
| `surface` / `card` / `inputFill` | Cards, input backgrounds, bottom sheets, secondary panels. |
| `surfaceStrong` | Pressed/elevated subtle surfaces, disabled fills, drag handles. |
| `border` / `divider` | Hairline 1px borders and dividers. |
| `textPrimary` / `textSecondary` / `textMuted` | Text hierarchy (headings → body secondary → hints/captions). |
| `success` / `error` / `warning` / `info` / `pending` | Status indicators, toasts, order badges, validation errors. |
| `disabled` / `transparent` | Disabled tracks and transparent surfaces. |

---

### 3.2 Typography (`lib/core/design_system/app_typography.dart` & `context_typography.dart`)

Font family: **`ReadexPro`** (bundled variable font — no network font fetching).

| Token (`context.typography.*`) | Size | Weight | Line Height | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `display` / `displayLarge` | `24` | `w600` | `32` | Hero headlines / splash titles |
| `h1` / `headlineLarge` | `20` | `w600` | `28` | Page titles |
| `h2` / `titleLarge` | `18` | `w500` | `24` | Section titles |
| `h3` / `titleMedium` | `16` | `w500` | `22` | Card titles / sheet titles / AppBar titles |
| `bodyLarge` / `titleSmall` | `15` | `w400` | `24` | Emphasized paragraphs |
| `body` / `bodyMedium` | `14` | `w400` | `22` | Default body copy |
| `bodySmall` | `13` | `w400` | `20` | Descriptions & secondary copy (`textSecondary`) |
| `label` / `labelLarge` | `13` | `w500` | `18` | Form labels, chips, tabs |
| `labelMedium` | `13` | `w500` | `18` | Secondary form labels (`textSecondary`) |
| `caption` | `12` | `w400` | `18` | Metadata, timestamps, nav labels (`textMuted`) |
| `button` | `14` | `w500` | `20` | Button text |
| `price` | `16` | `w600` | `22` | Uses `FontFeature.tabularFigures()` for aligned numerals |
| `overline` | `12` | `w500` | `16` | Eyebrow labels (`textMuted`) |

---

### 3.3 Spacing (`lib/core/design_system/app_spacing.dart` & `context_spacing.dart`)

4px-base logical pixel scale:

| Token (`context.spacing.*`) | Value (`px`) | Typical Usage |
| :--- | :--- | :--- |
| `xxs` | `4` | Tight inline gaps, icon-to-badge spacing |
| `xs` | `8` | Related element spacing, label-to-input gap |
| `sm` / `cardGap` | `12` | Grid gaps, card list spacing |
| `md` | `16` | Standard card inner padding, horizontal gutter |
| `lg` / `screenPadding` | `20` | Default horizontal screen padding |
| `xl` | `24` | Group separation, modal padding |
| `xxl` / `section` | `32` | Major vertical section separation |
| `sectionLarge` | `48` | Large hero / empty-state spacing |

---

### 3.4 Border Radius (`lib/core/design_system/app_radius.dart` & `context_radius.dart`)

| Token (`context.radius.*`) | Value (`px`) | `BorderRadius` Helper | Semantic Alias |
| :--- | :--- | :--- | :--- |
| `xs` | `8` | `xsBorder` | `chipBorder` |
| `sm` | `12` | `smBorder` | `buttonBorder`, `searchBorder` |
| `md` | `16` | `mdBorder` | `cardBorder` |
| `lg` | `20` | `lgBorder` | `dialogBorder` |
| `xl` | `24` | `xlBorder` | `bottomSheet` (top-only `24`) |
| `pill` | `999` | `pillBorder` | Full capsule / pill badges |

---

### 3.5 Sizes (`lib/core/design_system/app_sizes.dart` & `context_sizes.dart`)

| Token (`context.sizes.*`) | Value (`px`) | Usage |
| :--- | :--- | :--- |
| `buttonHeight` | `48` | Standard button height |
| `inputHeight` | `48` | Standard text field height |
| `searchBarHeight` | `48` | Search input height |
| `minTouchTarget` | `48` | Minimum accessible tap target |
| `iconSm` / `iconMd` / `iconLg` / `iconXl` | `14` / `18` / `22` / `28` | Icon sizing scale |
| `navBarHeight` | `64` | Floating bottom nav bar height |
| `navIconSize` | `24` | Navigation bar icon size |

---

### 3.6 Shadows (`lib/core/design_system/app_shadows.dart` & `context_shadows.dart`)

| Token | Usage |
| :--- | :--- |
| `none` / `cardDark` | Flat surfaces and **all Dark Mode cards** (use border/surface contrast instead). |
| `subtle` | Light elevation (floating bottom nav in light mode, small chips). |
| `card` | Standard layered light-mode card shadow. |
| `cardLifted` | Active / hovered / emphasized cards. |
| `nav` | Navigation containers. |
| `float` | Floating overlays, toasts, FAB-like elements. |

> **Deprecated**: `accentGlow` is intentionally empty (`[]`) — do not add colored glows.

---

### 3.7 Motion Durations (`lib/core/design_system/app_durations.dart` & `context_durations.dart`)

| Token | Duration | Usage |
| :--- | :--- | :--- |
| `fast` | `150ms` | Micro-interactions, tab switches, toggles |
| `pageTransition` / `normal` | `250ms` | Standard state/route transitions |
| `bottomSheet` | `280ms` | Modal bottom sheets, custom route transitions |
| `carousel` | `400ms` | Banner/product carousel slides |

---

## 4. Responsive Layout & Breakpoints (`lib/core/utils/screen_utils.dart`)

We use **native Flutter layout primitives** (`LayoutBuilder`, `MediaQuery.sizeOf`, `ConstrainedBox`) — **never** `flutter_screenutil`.

### Breakpoints (`AppBreakpoints`)

| Constant | Width (`px`) | Layout Category |
| :--- | :--- | :--- |
| `compactPhoneMaxWidth` | `< 360` | Compact phones |
| `phoneMaxWidth` | `360 ..< 600` | Standard & large phones (Floating Bottom Nav) |
| `tabletMaxWidth` | `600 ..< 840` | Small tablets / foldables (Collapsed `NavigationRail`) |
| Expanded / Desktop | `>= 840` | Large tablets / expanded layouts (Extended `NavigationRail`) |

### Max-Width Caps

- `AppBreakpoints.maxFormWidth = 520` — Auth forms, dialogs, profile edit forms.
- `AppBreakpoints.maxSheetWidth = 640` — Bottom sheets, floating nav bar.
- `AppBreakpoints.maxContentWidth = 840` — Centered single-column pages (`ResponsiveConstrainedBox`).

### Helpers

- `AppScreenUtils.isCompactPhone(context)` / `isMobile(context)` / `isTablet(context)` / `isDesktop(context)`
- `AppScreenUtils.adaptiveGridColumns(maxWidth, phoneColumns: 2, tabletColumns: 3, expandedColumns: 4)`
- `ResponsiveConstrainedBox(maxWidth: ..., child: ...)`

---

## 5. Localization & RTL Standards

- **Supported Locales**: Arabic (`ar`, default) and English (`en`).
- **Source Files**: `lib/l10n/app_ar.arb` and `lib/l10n/app_en.arb`.
- **Access**: `context.l10n.<key>` — never hardcode user-facing Arabic or English strings in widgets.
- **Directional Layout**:
  - Prefer `EdgeInsetsDirectional`, `PositionedDirectional`, `AlignmentDirectional`, `BorderRadiusDirectional`, `TextAlign.start` over `left`/`right` wherever layout should mirror in RTL.
  - Use `Icons.arrow_back` / directional icons that mirror automatically or explicitly handle RTL when needed.
  - Phone numbers, OTPs, emails, and order codes should explicitly set `textDirection: TextDirection.ltr` when appropriate.

---

## 6. Reusable Core Widget Catalog (`lib/core/widgets/`)

Always reuse these widgets before writing custom equivalents:

### Buttons & Interactive Controls
| Widget | File | Notes |
| :--- | :--- | :--- |
| `AppButton` | `custom_button.dart` | **Preferred** button with scale press animation, loading spinner, icon, and 5 variants (`primary`, `secondary`, `accent`, `outline`, `ghost`). *(Prefer over legacy `CustomButton`.)* |
| `AppIconButton` | `app_icon_button.dart` | Consistent icon button respecting touch target & colors. |
| `CustomFadeButton` | `custom_fade_button.dart` | Subtle opacity tap wrapper for custom interactive surfaces. |
| `FavoriteButton` | `favorite_button.dart` | Connected favorite toggle button synced with `FavoriteBloc`. |
| `QuickAddToCartButton` | `quick_add_to_cart_button.dart` | Quick-add cart action button synced with `CartBloc`. |
| `CartIconButton` | `cart_icon_button.dart` | AppBar cart icon with live badge count. |
| `AppQuantitySelector` | `app_quantity_selector.dart` | Plus/minus quantity stepper control. |
| `AppChip` | `app_chip.dart` | Filter/selection chip styled to the design system. |

### Inputs & Forms
| Widget | File | Notes |
| :--- | :--- | :--- |
| `AppTextField` | `custom_form_field.dart` | **Preferred** labeled `TextFormField` with unfocus-on-tap-outside & themed borders. (`CustomFormField` wraps it with a default required-field validator.) |
| `AppSearchField` | `app_search_field.dart` | Search bar input styled with `searchBorder` & `searchBarHeight`. |
| `AppPhoneField` | `app_phone_field.dart` | Country-code aware phone input (`PhoneNumber`, `Country`). |
| `AppOtpField` | `app_otp_field.dart` | OTP verification code input boxes. |

### Product, Cards, Lists & Media
> **Scrolling Standard**: Always use **`CustomScrollView` with Slivers** (`AppSliverList`, `AppSliverGrid`, `SliverList.builder`, `SliverGrid`, `SliverPadding`, `SliverToBoxAdapter`, `AppSkeletonizerSliver`) instead of `ListView`, `GridView`, or `SingleChildScrollView` + `shrinkWrap: true`.

| Widget | File | Notes |
| :--- | :--- | :--- |
| `AppImage` | `app_image.dart` | **Mandatory** for all network & asset images. Auto-computes `memCacheWidth`/`memCacheHeight`/`cacheWidth`/`cacheHeight` via DPR & `LayoutBuilder` to prevent OOM and oversized image warnings. |
| `ProductGridCard` | `product_grid_card.dart` | Standard e-commerce product card (discount calculation, price, favorite, quick-add, navigation to product details). |
| `AppGridCard` / `AppListCard` | `app_grid_card.dart` / `app_list_card.dart` | Generic card layouts for grid & list items. |
| `AppSliverGrid<T>` / `AppSliverList<T>` | `app_sliver_grid.dart` / `app_sliver_list.dart` | **Preferred** sliver grid/list builders inside `CustomScrollView` (use instead of `ListView` / `GridView`). |
| `AppSectionHeader` | `app_section_header.dart` | Section title + optional "See All" action row. |
| `AppPrice` | `app_price.dart` | Price display with tabular numerals & optional strikethrough old price. |
| `AppRating` | `app_rating.dart` | Star rating display. |
| `AppBadge` | `app_badge.dart` | Status/discount badge (`neutral`, `accent`, `success`, `outline`). |
| `AppCarouselSlider` & `AppExpandingDotsIndicator` | `app_carousel_slider.dart` / `app_page_indicator.dart` | Native carousel slider + expanding dots indicator (no external carousel package). |

### Loading, States, Overlays & Connectivity
| Widget | File | Notes |
| :--- | :--- | :--- |
| `AppSkeletonizer` / `AppSkeletonizerSliver` | `app_skeletonizer.dart` | **Preferred** skeleton loading wrapper (theme-aware shimmer + reduced-motion support + pointer blocking). |
| `AppShimmer`, `AppSkeletonBox`, `AppSkeletonCard`, `AppSkeletonGrid` | `app_shimmer.dart` / `app_skeleton.dart` | Standalone shimmer placeholders when skeletonizer isn't applicable. |
| `CustomLoadingIndicator` | `custom_loading_indicator.dart` | Branded circular loading spinner for inline/blocking actions. |
| `AppEmptyState` | `app_empty_state.dart` | Animated empty state with icon badge, title, description, primary & secondary CTAs. |
| `AppErrorState` | `app_error_state.dart` | Standardized error state with retry button (`context.l10n` fallbacks). |
| `AppBottomSheet` | `app_bottom_sheet.dart` | Modal bottom sheet (`AppBottomSheet.show(...)`) capped at `AppBreakpoints.maxSheetWidth` with drag handle & close button. |
| `CustomSnackBar` | `core/utils/custom_snack_bar.dart` | **Preferred** top overlay toast (`CustomSnackBar.show(context, msg, type: ...)`). Automatically sanitizes error messages via `sanitizeErrorMessage`. |
| `InternetConnectionWrapper` & `AutoRefreshOnReconnect` | `internet_connection_wrapper.dart` / `auto_refresh_on_reconnect.dart` | Global offline/unstable network banner + mixin to auto-refresh screens when connectivity returns. |

---

## 7. Theme Configuration (`lib/core/theme/app_theme.dart`)

`AppThemeFactory` builds `_lightTheme` and `_darkTheme` once (cached statically in `_AppContentState`). Key defaults:
- `AppBarTheme`: height `56`, `elevation: 0`, `scrolledUnderElevation: 0`, `surfaceTintColor: Colors.transparent`, `centerTitle: true`.
- `CardThemeData`: `elevation: 0`, `margin: EdgeInsets.zero`, `AppRadius.cardBorder`.
- `InputDecorationTheme`: filled (`surface` / `darkSurface`), `AppRadius.smBorder`, `1.5px` focused border.
- `ElevatedButtonTheme`: `accent` background, white foreground, `elevation: 0`.
- System status/nav bars are edge-to-edge transparent, synchronized via `AnnotatedRegion<SystemUiOverlayStyle>` in `AppContent`.

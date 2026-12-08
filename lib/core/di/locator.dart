import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';

export 'package:mousa_store/core/di/service_locator.dart';

/// Backwards-compatible setupDi alias delegating to centralized setupServiceLocator
void setupDi({
  ThemeMode initialThemeMode = ThemeMode.system,
  Locale initialLocale = const Locale('ar'),
}) => setupServiceLocator(
  initialThemeMode: initialThemeMode,
  initialLocale: initialLocale,
);

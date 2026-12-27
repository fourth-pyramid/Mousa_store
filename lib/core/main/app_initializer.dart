import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InitializationResult {
  InitializationResult({
    required this.isFirstOpen,
    required this.tokenValid,
    required this.themeMode,
    required this.locale,
  });

  final bool isFirstOpen;
  final bool tokenValid;
  final ThemeMode themeMode;
  final Locale locale;
}

class AppInitializer {
  AppInitializer(this.prefs, {this.preloadedSecureData});

  final SharedPreferences prefs;
  final Map<String, String>? preloadedSecureData;

  Future<InitializationResult> initialize({
    bool deferSecureStorage = false,
  }) async {
    CacheHelper.onTokenHydrated = DioHelper.setToken;
    Timeline.startSync('Startup: CacheHelper.init');
    await CacheHelper.init(
      prefs: prefs,
      preloadedSecureData: preloadedSecureData,
      deferSecureStorage: deferSecureStorage,
    );
    Timeline.finishSync();
    final isFirstOpen = CacheHelper.isFirstOpen();
    final themeMode = getInitialThemeMode();
    final locale = getInitialLanguage();

    Timeline.startSync('Startup: setupServiceLocator');
    setupDi(initialThemeMode: themeMode, initialLocale: locale);
    Timeline.finishSync();

    Timeline.startSync('Startup: DioHelper.configure');
    DioHelper.reset();
    DioHelper.setDeviceId(CacheHelper.getDeviceId());
    DioHelper.setLanguage(locale.languageCode);

    final accessToken = CacheHelper.getToken();
    final tokenValid = accessToken != null && accessToken.isNotEmpty;

    if (tokenValid) {
      DioHelper.setToken(accessToken);
    }
    Timeline.finishSync();

    return InitializationResult(
      isFirstOpen: isFirstOpen,
      tokenValid: tokenValid,
      themeMode: themeMode,
      locale: locale,
    );
  }

  ThemeMode getInitialThemeMode() {
    final themeText = prefs.getString('themeMode');
    if (themeText?.contains('dark') ?? false) {
      return ThemeMode.dark;
    } else if (themeText?.contains('light') ?? false) {
      return ThemeMode.light;
    } else {
      return ThemeMode.system;
    }
  }

  Locale getInitialLanguage() {
    final langCode = prefs.getString('appLanguage') ?? 'ar';
    DioHelper.setLanguage(langCode);
    return Locale(langCode);
  }
}

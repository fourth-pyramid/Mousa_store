import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/main/app_content.dart';
import 'package:mousa_store/core/main/app_initializer.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/language_bloc.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/theme_bloc.dart';
import 'package:mousa_store/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Global navigator key for deep linking & push notifications
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.debug('🛡️ Global Error Caught: $error');
    return true;
  };

  late SharedPreferences prefs;
  late Map<String, String> secureData;
  await Future.wait<void>([
    dotenv.load(),
    SharedPreferences.getInstance().then((value) {
      prefs = value;
    }),
    CacheHelper.preloadSecureStorage().then((value) {
      secureData = value;
    }),
  ]);

  final initializer = AppInitializer(prefs, preloadedSecureData: secureData);
  final result = await initializer.initialize();

  // Handle automatic session expiration and redirection (single-flight guarded in DioHelper)
  DioHelper.onSessionExpired = () {
    unawaited(getIt<AuthService>().logout());
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/auth',
      (route) => false,
    );
  };

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<ThemeBloc>()),
        BlocProvider(create: (context) => getIt<LanguageBloc>()),
      ],
      child: AppContent(
        navigatorKey: navigatorKey,
        isFirstOpen: result.isFirstOpen,
        initialTokenValid: result.tokenValid,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}

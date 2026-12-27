import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/main/app_content.dart';
import 'package:mousa_store/core/main/app_initializer.dart';
import 'package:mousa_store/core/routing/app_router.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/language_bloc.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/theme_bloc.dart';
import 'package:mousa_store/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Global root navigator key shared with GoRouter.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  final startupTask = TimelineTask()..start('Startup: main');
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.debug('🛡️ Global Error Caught: $error');
    return true;
  };

  final preloadTask = TimelineTask(parent: startupTask)
    ..start('Startup: SharedPreferences + dotenv');
  late SharedPreferences prefs;
  await Future.wait<void>([
    dotenv.load(),
    SharedPreferences.getInstance().then((value) {
      prefs = value;
    }),
  ]);
  preloadTask.finish();

  final initTask = TimelineTask(parent: startupTask)
    ..start('Startup: AppInitializer');
  final initializer = AppInitializer(prefs);
  final result = await initializer.initialize(deferSecureStorage: true);
  initTask.finish();

  Timeline.startSync('Startup: createAppRouter');
  final appRouter = createAppRouter(
    navigatorKey: navigatorKey,
    isFirstOpen: result.isFirstOpen,
  );
  Timeline.finishSync();

  // Handle automatic session expiration and redirection (single-flight guarded in DioHelper)
  DioHelper.onSessionExpired = () {
    unawaited(getIt<AuthService>().logout());
    appRouter.go(AppRoutes.auth);
  };

  Timeline.startSync('Startup: runApp');
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<ThemeBloc>()),
        BlocProvider.value(value: getIt<LanguageBloc>()),
      ],
      child: AppContent(
        router: appRouter,
        initialTokenValid: result.tokenValid,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  Timeline.finishSync();
  startupTask.finish();
}

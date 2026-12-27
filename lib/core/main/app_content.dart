import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/deep_link_service.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/core/widgets/internet_connection_wrapper.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_bloc.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_event.dart';
import 'package:mousa_store/features/notification/data/datasources/push_notification_service.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/language_bloc.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/theme_bloc.dart';

class AppContent extends StatefulWidget {
  const AppContent({
    required this.router,
    required this.localizationsDelegates,
    required this.supportedLocales,
    required this.initialTokenValid,
    super.key,
  });

  final GoRouter router;
  final bool initialTokenValid;
  final Iterable<LocalizationsDelegate<dynamic>> localizationsDelegates;
  final Iterable<Locale> supportedLocales;

  @override
  State<AppContent> createState() => _AppContentState();
}

class _AppContentState extends State<AppContent> {
  static final _lightTheme = AppThemeFactory().lightTheme;
  static final _darkTheme = AppThemeFactory().darkTheme;

  Timer? _pushInitTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      DeepLinkService.instance
        ..initialize(widget.router)
        ..markNavigatorReady();
      PushNotificationService.attachRouter(widget.router);
      PushNotificationService.markNavigatorReady();
      _pushInitTimer = Timer(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        unawaited(PushNotificationService.initialize());
      });
    });
  }

  @override
  void dispose() {
    _pushInitTimer?.cancel();
    _pushInitTimer = null;
    super.dispose();
  }

  void _onLocaleChanged() {
    if (CacheHelper.getToken() != null && getIt.isRegistered<FavoriteBloc>()) {
      getIt<FavoriteBloc>().add(const FavoritesFetchRequested());
    }
    if (getIt.isRegistered<CartBloc>()) {
      getIt<CartBloc>().add(const CartFetchRequested(silent: true));
    }
    if (getIt.isRegistered<HomeBloc>()) {
      getIt<HomeBloc>().add(const HomeAllDataRequested());
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<LanguageBloc, LanguageState>(
        listenWhen: (previous, current) => previous.locale != current.locale,
        listener: (context, state) => _onLocaleChanged(),
        child: BlocBuilder<ThemeBloc, ThemeState>(
          buildWhen: (previous, current) =>
              previous.themeMode != current.themeMode,
          builder: (context, themeState) =>
              BlocBuilder<LanguageBloc, LanguageState>(
                buildWhen: (previous, current) =>
                    previous.locale != current.locale,
                builder: (context, languageState) => MaterialApp.router(
                  routerConfig: widget.router,
                  locale: languageState.locale,
                  builder: (context, child) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;

                    return AnnotatedRegion<SystemUiOverlayStyle>(
                      value: SystemUiOverlayStyle(
                        statusBarColor: Colors.transparent,
                        statusBarIconBrightness: isDark
                            ? Brightness.light
                            : Brightness.dark,
                        statusBarBrightness: isDark
                            ? Brightness.dark
                            : Brightness.light,
                        systemNavigationBarColor: Colors.transparent,
                        systemNavigationBarDividerColor: Colors.transparent,
                        systemNavigationBarIconBrightness: isDark
                            ? Brightness.light
                            : Brightness.dark,
                        systemNavigationBarContrastEnforced: false,
                        systemStatusBarContrastEnforced: false,
                      ),
                      child: InternetConnectionWrapper(child: child!),
                    );
                  },
                  themeAnimationStyle: const AnimationStyle(
                    curve: Curves.easeIn,
                    duration: Duration(milliseconds: 500),
                    reverseCurve: Curves.easeOut,
                    reverseDuration: Duration(milliseconds: 500),
                  ),
                  debugShowCheckedModeBanner: false,
                  themeMode: themeState.themeMode,
                  theme: themeState.themeMode == ThemeMode.dark
                      ? _darkTheme
                      : _lightTheme,
                  darkTheme: themeState.themeMode == ThemeMode.light
                      ? null
                      : _darkTheme,
                  localizationsDelegates: widget.localizationsDelegates,
                  supportedLocales: widget.supportedLocales,
                ),
              ),
        ),
      );
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/main/app_initializer.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/service/internet_connection_service.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/language_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    DioHelper.clearToken();
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('AppInitializer Tests', () {
    test('preserves isFirstOpen == true on fresh install', () async {
      final prefs = await SharedPreferences.getInstance();
      final result = await AppInitializer(
        prefs,
        preloadedSecureData: const {},
      ).initialize();

      expect(result.isFirstOpen, isTrue);
      expect(CacheHelper.isFirstOpen(), isTrue);
      expect(result.tokenValid, isFalse);
      expect(result.themeMode, equals(ThemeMode.system));
      expect(result.locale, equals(const Locale('ar')));
    });

    test(
      'hydrates token, theme, and English locale synchronously into DI',
      () async {
        SharedPreferences.setMockInitialValues({
          'is_first_open': false,
          'themeMode': 'ThemeMode.dark',
          'appLanguage': 'en',
        });
        final prefs = await SharedPreferences.getInstance();

        final result = await AppInitializer(
          prefs,
          preloadedSecureData: const {'access_token': 'valid-token'},
        ).initialize();

        expect(result.isFirstOpen, isFalse);
        expect(result.tokenValid, isTrue);
        expect(result.themeMode, equals(ThemeMode.dark));
        expect(result.locale, equals(const Locale('en')));
        expect(
          DioHelper.dio.options.headers['Authorization'],
          equals('Bearer valid-token'),
        );
        expect(
          getIt<LanguageBloc>().state.locale,
          equals(const Locale('en')),
        );
      },
    );

    test(
      'deferSecureStorage keeps InternetConnectionService lazy and hydrates token after init',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          'access_token': 'async-token',
        });
        SharedPreferences.setMockInitialValues({
          'is_first_open': false,
          'appLanguage': 'ar',
        });
        final prefs = await SharedPreferences.getInstance();

        final result = await AppInitializer(
          prefs,
        ).initialize(deferSecureStorage: true);

        expect(result.isFirstOpen, isFalse);
        expect(getIt.isRegistered<InternetConnectionService>(), isTrue);

        await CacheHelper.ensureSecureStorageLoaded();
        expect(CacheHelper.getToken(), equals('async-token'));
        expect(
          DioHelper.dio.options.headers['Authorization'],
          equals('Bearer async-token'),
        );
      },
    );
  });
}

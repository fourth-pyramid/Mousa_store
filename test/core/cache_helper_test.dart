import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/features/auth/data/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await CacheHelper.init();
  });

  group('CacheHelper Tests', () {
    test('isFirstOpen and setFirstOpenDone works as expected', () async {
      expect(CacheHelper.isFirstOpen(), isTrue);

      final result = await CacheHelper.setFirstOpenDone();
      expect(result, isTrue);
      expect(CacheHelper.isFirstOpen(), isFalse);
    });

    test(
      'saveUser and getUser stores in memory and returns cached user',
      () async {
        final user = User(
          id: 42,
          firstName: 'Ahmed',
          lastName: 'Ali',
          email: 'ahmed@example.com',
          phone: '01234567890',
          userType: 'customer',
          isVerified: true,
        );

        final saved = await CacheHelper.saveUser(user);
        expect(saved, isTrue);

        final cachedUser = CacheHelper.getUser();
        expect(cachedUser, isNotNull);
        expect(cachedUser?.id, equals(42));
        expect(cachedUser?.firstName, equals('Ahmed'));
        expect(cachedUser?.email, equals('ahmed@example.com'));

        await CacheHelper.clearUser();
        expect(CacheHelper.getUser(), isNull);
      },
    );

    test(
      'clearAll clears user and tokens while preserving preferences',
      () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('themeMode', 'ThemeMode.dark');
        await prefs.setString('appLanguage', 'en');
        await prefs.setString('device_id', 'device-123');
        await CacheHelper.setFirstOpenDone();

        final user = User(
          id: 1,
          firstName: 'Test',
          lastName: 'User',
          email: 'test@example.com',
          phone: '01000000000',
          userType: 'customer',
          isVerified: true,
        );
        await CacheHelper.saveUser(user);
        expect(CacheHelper.getUser(), isNotNull);

        await CacheHelper.clearAll();

        expect(CacheHelper.getUser(), isNull);
        expect(CacheHelper.getToken(), isNull);
        // preserved across logouts
        expect(CacheHelper.isFirstOpen(), isFalse);
        expect(prefs.getString('themeMode'), equals('ThemeMode.dark'));
        expect(prefs.getString('appLanguage'), equals('en'));
        expect(prefs.getString('device_id'), equals('device-123'));
      },
    );

    test('init hydrates tokens from preloadedSecureData', () async {
      final prefs = await SharedPreferences.getInstance();
      await CacheHelper.init(
        prefs: prefs,
        preloadedSecureData: const {'access_token': 'preloaded-jwt'},
      );

      expect(CacheHelper.getToken(), equals('preloaded-jwt'));
    });

    test(
      'generates persistent UUID v4 device_id on init and preserves across clearAll',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final deviceId = CacheHelper.getDeviceId();
        final uuidV4Regex = RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        );

        expect(uuidV4Regex.hasMatch(deviceId), isTrue);
        expect(prefs.getString('device_id'), equals(deviceId));

        await CacheHelper.clearAll();
        expect(CacheHelper.getDeviceId(), equals(deviceId));
        expect(prefs.getString('device_id'), equals(deviceId));

        await CacheHelper.init(prefs: prefs);
        expect(CacheHelper.getDeviceId(), equals(deviceId));
      },
    );

    test(
      'deferSecureStorage hydrates token asynchronously and notifies callback',
      () async {
        SharedPreferences.setMockInitialValues({});
        FlutterSecureStorage.setMockInitialValues({
          'access_token': 'deferred-jwt',
        });
        String? hydratedToken;
        CacheHelper.onTokenHydrated = (token) => hydratedToken = token;
        addTearDown(() => CacheHelper.onTokenHydrated = null);

        final prefs = await SharedPreferences.getInstance();
        await CacheHelper.init(prefs: prefs, deferSecureStorage: true);

        await CacheHelper.ensureSecureStorageLoaded();
        expect(CacheHelper.isSecureStorageHydrated, isTrue);
        expect(CacheHelper.getToken(), equals('deferred-jwt'));
        expect(hydratedToken, equals('deferred-jwt'));
      },
    );

    test(
      'guest fast path after clearAll skips secure storage hydration',
      () async {
        await CacheHelper.saveToken('session-jwt');
        await CacheHelper.clearAll();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('has_secure_session'), isFalse);

        // Even if secure storage has a stale value, guest hint skips reading it.
        FlutterSecureStorage.setMockInitialValues({
          'access_token': 'should-not-be-read',
        });
        await CacheHelper.init(prefs: prefs, deferSecureStorage: true);

        expect(CacheHelper.isSecureStorageHydrated, isTrue);
        expect(CacheHelper.getToken(), isNull);
      },
    );
  });
}

// ignore_for_file: avoid_classes_with_only_static_members // Static utility helper for global local storage and key-value cache

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/features/auth/data/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static SharedPreferences? _prefs;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // In-memory cache for ultra-fast synchronous access
  static const String _deviceIdKey = 'device_id';
  static const String _hasSecureSessionKey = 'has_secure_session';
  static int _sessionRevision = 0;
  static String? _cachedDeviceId;
  static String? _cachedAccessToken;
  static String? _cachedRefreshToken;
  static int? _cachedRefreshTokenExpiry;
  static User? _cachedUser;
  static bool _isSecureStorageHydrated = false;
  static Future<void>? _secureHydrationFuture;

  /// Optional callback invoked when background secure-storage hydration
  /// restores a non-empty access token.
  static void Function(String token)? onTokenHydrated;

  /// Whether secure-storage session hydration has completed for the current
  /// [init] cycle.
  static bool get isSecureStorageHydrated => _isSecureStorageHydrated;

  /// Completes once secure-storage session hydration has finished.
  static Future<void> ensureSecureStorageLoaded() =>
      _secureHydrationFuture ?? Future<void>.value();

  static bool _hasLegacyPrefsKeys(SharedPreferences? prefs) {
    if (prefs == null) return false;
    return prefs.containsKey('access_token') ||
        prefs.containsKey('refresh_token') ||
        prefs.containsKey('user_data');
  }

  /// Generates an RFC 4122 UUID v4 string without requiring an external package.
  static String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int start, int end) => bytes
        .sublist(start, end)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }

  /// Cache namespaces must change when locale or session changes.
  static String get catalogCacheKey =>
      '${_prefs?.getString('appLanguage') ?? 'ar'}|$_sessionRevision';

  static Future<Map<String, String>> preloadSecureStorage() async {
    try {
      return await _secureStorage.readAll();
    } on Object catch (e) {
      AppLogger.debug('⚠️ Error reading secure storage: $e');
      return const {};
    }
  }

  static Future<void> init({
    SharedPreferences? prefs,
    Map<String, String>? preloadedSecureData,
    bool deferSecureStorage = false,
  }) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    _cachedRefreshTokenExpiry = null;
    _cachedUser = null;
    _isSecureStorageHydrated = false;
    _secureHydrationFuture = null;

    // 0. Load or generate persistent device_id (independent of push permissions)
    _cachedDeviceId = _prefs?.getString(_deviceIdKey);
    if (_cachedDeviceId == null || _cachedDeviceId!.trim().isEmpty) {
      _cachedDeviceId = _generateUuidV4();
      if (deferSecureStorage) {
        unawaited(_prefs?.setString(_deviceIdKey, _cachedDeviceId!));
      } else {
        await _prefs?.setString(_deviceIdKey, _cachedDeviceId!);
      }
    }

    // Fast path 1: caller already preloaded secure storage data.
    if (preloadedSecureData != null) {
      _applySecureData(preloadedSecureData);
      await _migrateLegacyPrefs();
      final hasSession = _hasAnySessionData();
      if (deferSecureStorage) {
        unawaited(_prefs?.setBool(_hasSecureSessionKey, hasSession));
      } else {
        await _prefs?.setBool(_hasSecureSessionKey, hasSession);
      }
      _isSecureStorageHydrated = true;
      _secureHydrationFuture = Future<void>.value();
      return;
    }

    // Fast path 2: known guest launch with no legacy prefs keys to migrate.
    if (_prefs?.getBool(_hasSecureSessionKey) == false &&
        !_hasLegacyPrefsKeys(_prefs)) {
      _isSecureStorageHydrated = true;
      _secureHydrationFuture = Future<void>.value();
      return;
    }

    final hydrationFuture = _hydrateSecureStorageAndMigrate(
      deferPrefsWrites: deferSecureStorage,
    );
    _secureHydrationFuture = hydrationFuture;
    if (!deferSecureStorage) {
      await hydrationFuture;
    }
  }

  static bool _hasAnySessionData() =>
      (_cachedAccessToken?.isNotEmpty ?? false) ||
      (_cachedRefreshToken?.isNotEmpty ?? false) ||
      _cachedUser != null;

  static void _applySecureData(Map<String, String> stored) {
    _cachedAccessToken = stored['access_token'];
    _cachedRefreshToken = stored['refresh_token'];
    final expiryStr = stored['refresh_token_expiry'];
    if (expiryStr != null) {
      _cachedRefreshTokenExpiry = int.tryParse(expiryStr);
    }

    final userJsonStr = stored['user_data'];
    if (userJsonStr != null) {
      final userMap = jsonDecode(userJsonStr) as Map<String, dynamic>;
      _cachedUser = User.fromJson(userMap);
    }
  }

  static Future<void> _migrateLegacyPrefs() async {
    if (_cachedAccessToken == null && _prefs != null) {
      final oldToken = _prefs!.getString('access_token');
      if (oldToken != null && oldToken.isNotEmpty) {
        await saveToken(oldToken);
        await _prefs!.remove('access_token');
      }
    }

    if (_cachedRefreshToken == null && _prefs != null) {
      final oldRefreshToken = _prefs!.getString('refresh_token');
      final oldExpiry = _prefs!.getInt('refresh_token_expiry') ?? 0;
      if (oldRefreshToken != null && oldRefreshToken.isNotEmpty) {
        await saveRefreshTokenWithExpiry(oldRefreshToken, oldExpiry);
        await _prefs!.remove('refresh_token');
        await _prefs!.remove('refresh_token_expiry');
      }
    }

    if (_cachedUser == null && _prefs != null) {
      final oldUserStr = _prefs!.getString('user_data');
      if (oldUserStr != null && oldUserStr.isNotEmpty) {
        try {
          final userMap = jsonDecode(oldUserStr) as Map<String, dynamic>;
          final user = User.fromJson(userMap);
          await saveUser(user);
        } on Object catch (e) {
          AppLogger.debug('⚠️ Error migrating user data to secure storage: $e');
        }
        await _prefs!.remove('user_data');
      }
    }
  }

  static Future<void> _hydrateSecureStorageAndMigrate({
    required bool deferPrefsWrites,
  }) async {
    final task = TimelineTask()
      ..start('Startup: CacheHelper.hydrateSecureStorage');
    try {
      // 1. Load tokens and user from secure storage
      try {
        final stored = await preloadSecureStorage();
        _applySecureData(stored);
      } on Object catch (e) {
        AppLogger.debug('⚠️ Error parsing secure storage: $e');
      }

      // 2. Migration: if old tokens/user exist in SharedPreferences, migrate to SecureStorage
      await _migrateLegacyPrefs();

      final hasSession = _hasAnySessionData();
      if (deferPrefsWrites) {
        unawaited(_prefs?.setBool(_hasSecureSessionKey, hasSession));
      } else {
        await _prefs?.setBool(_hasSecureSessionKey, hasSession);
      }

      final token = _cachedAccessToken;
      if (token != null && token.isNotEmpty) {
        onTokenHydrated?.call(token);
      }
    } finally {
      _isSecureStorageHydrated = true;
      task.finish();
    }
  }

  // ======== Device ID ========

  static String getDeviceId() {
    if (_cachedDeviceId != null && _cachedDeviceId!.trim().isNotEmpty) {
      return _cachedDeviceId!;
    }
    final stored = _prefs?.getString(_deviceIdKey);
    if (stored != null && stored.trim().isNotEmpty) {
      _cachedDeviceId = stored;
      return stored;
    }
    final generated = _generateUuidV4();
    _cachedDeviceId = generated;
    if (_prefs != null) {
      unawaited(_prefs!.setString(_deviceIdKey, generated));
    }
    return generated;
  }

  static Future<String> ensureDeviceId() async {
    if (_cachedDeviceId != null && _cachedDeviceId!.trim().isNotEmpty) {
      return _cachedDeviceId!;
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    final stored = prefs.getString(_deviceIdKey);
    if (stored != null && stored.trim().isNotEmpty) {
      _cachedDeviceId = stored;
      return stored;
    }
    final generated = _generateUuidV4();
    _cachedDeviceId = generated;
    await prefs.setString(_deviceIdKey, generated);
    return generated;
  }

  // ======== First Open ========

  static Future<bool> setFirstOpenDone() async {
    if (_prefs == null) return false;
    return _prefs!.setBool('is_first_open', false);
  }

  static bool isFirstOpen() {
    if (_prefs == null) return true;
    return _prefs!.getBool('is_first_open') ?? true;
  }

  // ======== FCM Registration Deduplication ========

  static const String _lastFcmRegistrationKey = 'last_fcm_registration_sig';

  static String? getLastFcmRegistrationSignature() =>
      _prefs?.getString(_lastFcmRegistrationKey);

  static Future<void> saveLastFcmRegistrationSignature(
    String signature,
  ) async {
    await _prefs?.setString(_lastFcmRegistrationKey, signature);
  }

  // ======== Access Token (Secure Storage) ========

  static Future<bool> saveToken(String token) async {
    if (_cachedAccessToken == null) _sessionRevision++;
    _cachedAccessToken = token;
    unawaited(_prefs?.setBool(_hasSecureSessionKey, true));
    try {
      await _secureStorage.write(key: 'access_token', value: token);
      return true;
    } on Object catch (e) {
      AppLogger.debug('Error saving token to secure storage: $e');
      return false;
    }
  }

  static String? getToken() => _cachedAccessToken;

  static Future<void> clearToken() async {
    _sessionRevision++;
    _cachedAccessToken = null;
    try {
      await _secureStorage.delete(key: 'access_token');
    } on Object catch (e) {
      AppLogger.debug('Error deleting token from secure storage: $e');
    }
  }

  // ======== Refresh Token (Secure Storage) ========

  static Future<bool> saveRefreshToken(
    String token, {
    int daysValid = 7,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final expiry = now + daysValid * 24 * 60 * 60 * 1000;
    return saveRefreshTokenWithExpiry(token, expiry);
  }

  static Future<bool> saveRefreshTokenWithExpiry(
    String token,
    int expiry,
  ) async {
    _cachedRefreshToken = token;
    _cachedRefreshTokenExpiry = expiry;
    unawaited(_prefs?.setBool(_hasSecureSessionKey, true));
    try {
      await _secureStorage.write(key: 'refresh_token', value: token);
      await _secureStorage.write(
        key: 'refresh_token_expiry',
        value: expiry.toString(),
      );
      return true;
    } on Object catch (e) {
      AppLogger.debug('Error saving refresh token: $e');
      return false;
    }
  }

  static String? getRefreshToken() {
    if (_cachedRefreshToken == null) return null;

    final expiry = _cachedRefreshTokenExpiry ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;

    if (now > expiry) {
      unawaited(clearRefreshToken());
      return null;
    }

    return _cachedRefreshToken;
  }

  static Future<void> clearRefreshToken() async {
    _cachedRefreshToken = null;
    _cachedRefreshTokenExpiry = null;
    try {
      await _secureStorage.delete(key: 'refresh_token');
      await _secureStorage.delete(key: 'refresh_token_expiry');
    } on Object catch (e) {
      AppLogger.debug('Error clearing refresh token: $e');
    }
  }

  static Future<void> clearAll() async {
    await clearToken();
    await clearRefreshToken();
    await clearUser();
    if (_prefs != null) {
      final isFirst = isFirstOpen();
      final themeMode = _prefs!.getString('themeMode');
      final appLanguage = _prefs!.getString('appLanguage');
      final deviceId = _prefs!.getString('device_id');

      await _prefs!.clear();

      // Preserve user & device preferences across logouts
      if (!isFirst) {
        await _prefs!.setBool('is_first_open', false);
      }
      if (themeMode != null) {
        await _prefs!.setString('themeMode', themeMode);
      }
      if (appLanguage != null) {
        await _prefs!.setString('appLanguage', appLanguage);
      }
      if (deviceId != null) {
        await _prefs!.setString('device_id', deviceId);
      }
      await _prefs!.setBool(_hasSecureSessionKey, false);
    }
  }

  // ======== User Data (Secure Storage) ========

  static Future<bool> saveUser(User user) async {
    _cachedUser = user;
    unawaited(_prefs?.setBool(_hasSecureSessionKey, true));
    try {
      final userJson = jsonEncode(user.toJson());
      await _secureStorage.write(key: 'user_data', value: userJson);
      return true;
    } on Object catch (e) {
      AppLogger.debug('Error saving user to secure storage: $e');
      return false;
    }
  }

  static User? getUser() => _cachedUser;

  static Future<void> clearUser() async {
    _cachedUser = null;
    try {
      await _secureStorage.delete(key: 'user_data');
    } on Object catch (e) {
      AppLogger.debug('Error deleting user from secure storage: $e');
    }
  }
}

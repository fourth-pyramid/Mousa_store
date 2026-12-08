// ignore_for_file: avoid_classes_with_only_static_members // Static utility helper for global local storage and key-value cache

import 'dart:async';
import 'dart:convert';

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
  static int _sessionRevision = 0;
  static String? _cachedAccessToken;
  static String? _cachedRefreshToken;
  static int? _cachedRefreshTokenExpiry;
  static User? _cachedUser;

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
  }) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    _cachedRefreshTokenExpiry = null;
    _cachedUser = null;

    // 1. Load tokens and user from secure storage
    try {
      final stored = preloadedSecureData ?? await preloadSecureStorage();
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
    } on Object catch (e) {
      AppLogger.debug('⚠️ Error parsing secure storage: $e');
    }

    // 2. Migration: if old tokens/user exist in SharedPreferences, migrate to SecureStorage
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

  // ======== First Open ========

  static Future<bool> setFirstOpenDone() async {
    if (_prefs == null) return false;
    return _prefs!.setBool('is_first_open', false);
  }

  static bool isFirstOpen() {
    if (_prefs == null) return true;
    return _prefs!.getBool('is_first_open') ?? true;
  }

  // ======== Access Token (Secure Storage) ========

  static Future<bool> saveToken(String token) async {
    if (_cachedAccessToken == null) _sessionRevision++;
    _cachedAccessToken = token;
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
    }
  }

  // ======== User Data (Secure Storage) ========

  static Future<bool> saveUser(User user) async {
    _cachedUser = user;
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

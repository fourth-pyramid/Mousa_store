import 'dart:async';
import 'dart:math';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:mousa_store/core/design_system/app_colors.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/firebase_options.dart';
import 'package:mousa_store/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _ensureFirebaseInitialized() async {
  if (Firebase.apps.isNotEmpty) return;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
}

/// ================= BACKGROUND HANDLER =================
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await _ensureFirebaseInitialized();
  AppLogger.debug('🔕 Background message: ${message.messageId}');
}

@pragma('vm:entry-point')
Future<void> onAwesomeNotificationActionReceived(
  ReceivedAction receivedAction,
) async {
  final payload = receivedAction.payload;
  if (payload != null && payload.isNotEmpty) {
    unawaited(
      PushNotificationService.handleNotificationTap(
        payload.map((k, v) => MapEntry(k, v ?? '')),
      ),
    );
  }
}

/// ================= SERVICE =================
class PushNotificationService {
  static FirebaseMessaging get _fcm => FirebaseMessaging.instance;
  // ponytail: dedup concurrent sendTokenToBackend calls with the same token
  static final Set<String> _inFlight = {};
  static String? _lastToken;
  static bool _isInitialized = false;
  static bool _permissionsRequested = false;
  static final Completer<void> _navigatorReady = Completer<void>();

  /// Signals that the root Navigator is mounted and safe for notification routing.
  static void markNavigatorReady() {
    if (!_navigatorReady.isCompleted) {
      _navigatorReady.complete();
    }
  }

  /// ============== INITIALIZE =================
  static Future<void> initialize({bool requestPermission = false}) async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      await _ensureFirebaseInitialized();

      /// -------- Awesome Notifications --------
      await AwesomeNotifications().initialize(
        'resource://drawable/ic_notification',
        [
          NotificationChannel(
            channelKey: 'basic_channel',
            channelName: 'Basic Notifications',
            channelDescription: 'Used for basic push notifications',
            importance: NotificationImportance.High,
            channelShowBadge: true,
            defaultColor: AppColorTokens.accent,
            ledColor: AppColorTokens.accent,
          ),
        ],
        debug: kDebugMode,
      );

      await AwesomeNotifications().setListeners(
        onActionReceivedMethod: onAwesomeNotificationActionReceived,
      );

      /// -------- Firebase Background --------
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      if (requestPermission) {
        await requestPermissionsIfNeeded();
      }

      /// -------- Foreground Messages --------
      FirebaseMessaging.onMessage.listen((message) {
        AppLogger.debug('🔔 Foreground message received');
        AppLogger.debug('Notification payload received');

        if (message.notification != null) {
          unawaited(
            AwesomeNotifications().createNotification(
              content: NotificationContent(
                id: Random().nextInt(2147483647),
                channelKey: 'basic_channel',
                icon: 'resource://drawable/ic_notification',
                color: AppColorTokens.accent,
                title: message.notification!.title,
                body: message.notification!.body,
                payload: message.data.map(
                  (key, value) => MapEntry(key, value.toString()),
                ),
              ),
            ),
          );
        }
      });

      /// -------- Open App From Notification --------
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        AppLogger.debug('📲 App opened from notification');
        unawaited(handleNotificationTap(message.data));
      });

      final initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        unawaited(handleNotificationTap(initialMessage.data));
      }

      /// -------- Listen for FCM Registration & Token Refresh --------
      _fcm.onRegistered.listen((token) {
        AppLogger.debug('FCM token registered');
        _lastToken = token;
        unawaited(sendTokenToBackend(token));
      });

      /// -------- Register with FCM --------
      await _fcm.register();
    } on Object catch (e) {
      _isInitialized = false;
      AppLogger.debug('❌ Push Notification Init Error: $e');
    }
  }

  /// Requests OS notification permissions once the user enters the main app.
  static Future<void> requestPermissionsIfNeeded() async {
    if (_permissionsRequested) return;
    _permissionsRequested = true;

    try {
      await _ensureFirebaseInitialized();

      final isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }

      final settings = await _fcm.requestPermission();
      AppLogger.debug(
        '🔔 Notification permission: ${settings.authorizationStatus}',
      );
    } on Object catch (e) {
      _permissionsRequested = false;
      AppLogger.debug('❌ Notification Permission Error: $e');
    }
  }

  static Future<void> handleNotificationTap(Map<String, dynamic> data) async {
    final type = data['type']?.toString().trim();
    if (type == null || type.isEmpty) return;

    if (navigatorKey.currentState == null && !_navigatorReady.isCompleted) {
      await _navigatorReady.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
    }

    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    final productId = int.tryParse(data['product_id']?.toString() ?? '');
    final orderId = int.tryParse(data['order_id']?.toString() ?? '');

    if ((type == 'product' || type == 'offer' || type == 'favorite_offer') &&
        productId != null) {
      unawaited(navigator.pushNamed('/product', arguments: productId));
    } else if ((type == 'order' || type == 'order_status') &&
        orderId != null) {
      final isLoggedIn =
          getIt.isRegistered<AuthService>() && getIt<AuthService>().isLoggedIn;
      if (!isLoggedIn) {
        unawaited(navigator.pushNamed('/auth'));
        return;
      }
      unawaited(navigator.pushNamed('/order-details', arguments: orderId));
    }
  }

  static Future<void> updateTokenToServer() async {
    try {
      await _ensureFirebaseInitialized();
      if (_lastToken != null) {
        await sendTokenToBackend(_lastToken!);
      }
      await _fcm.register();
    } on Object catch (e) {
      AppLogger.debug('❌ Update Token To Server Error: $e');
    }
  }

  static Future<String> _getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();

    var deviceId = prefs.getString('device_id');

    if (deviceId == null) {
      // ponytail: native random token without uuid dependency
      final rand = Random.secure();
      final values = List<int>.generate(16, (i) => rand.nextInt(256));
      deviceId = values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await prefs.setString('device_id', deviceId);
    }

    return deviceId;
  }

  static Future<void> sendTokenToBackend(String token) async {
    // ponytail: skip if this exact token is already being sent
    if (!_inFlight.add(token)) return;
    try {
      final deviceId = await _getDeviceId();

      final authToken = CacheHelper.getToken();
      final endpoint = authToken != null ? 'fcm-token-user' : 'fcm-token';

      AppLogger.debug('Sending FCM registration to backend');

      final response = await DioHelper.postData(
        url: endpoint,
        data: {'fcm_token': token, 'device_id': deviceId},
      );

      if (response.statusCode == 200) {
        AppLogger.debug('✅ Token sent successfully');
      } else {
        AppLogger.debug('❌ Failed to send token: ${response.statusCode}');
      }
    } on Object catch (e) {
      AppLogger.debug('🔴 Send token error: $e');
    } finally {
      _inFlight.remove(
        token,
      ); // allow re-send if token genuinely refreshed later
    }
  }
}

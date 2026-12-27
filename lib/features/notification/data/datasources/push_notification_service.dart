import 'dart:async';
import 'dart:developer';
import 'dart:math';

import 'package:awesome_notifications/awesome_notifications.dart'
    hide NotificationModel;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:mousa_store/core/design_system/app_colors.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/features/notification/data/models/notification_model.dart';
import 'package:mousa_store/firebase_options.dart';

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
  static Future<void>? _initInFlight;
  static GoRouter? _router;

  /// Completes once an in-flight [initialize] call finishes.
  static Future<void> waitForInitialization() =>
      _initInFlight ?? Future<void>.value();
  static final Completer<void> _navigatorReady = Completer<void>();
  static final StreamController<NotificationModel> _foregroundController =
      StreamController<NotificationModel>.broadcast();

  /// Broadcast stream emitting normalized foreground push notifications.
  static Stream<NotificationModel> get onForegroundMessage =>
      _foregroundController.stream;

  /// Attaches the root [GoRouter] used to handle notification taps.
  static void attachRouter(GoRouter router) {
    _router = router;
  }

  /// Signals that the root Navigator is mounted and safe for notification routing.
  static void markNavigatorReady() {
    if (!_navigatorReady.isCompleted) {
      _navigatorReady.complete();
    }
  }

  /// ============== INITIALIZE =================
  static Future<void> initialize({bool requestPermission = false}) {
    if (_isInitialized) return Future<void>.value();
    final existing = _initInFlight;
    if (existing != null) return existing;
    _isInitialized = true;

    final future = _initializeImpl(requestPermission: requestPermission);
    _initInFlight = future;
    return future.whenComplete(() {
      if (identical(_initInFlight, future)) {
        _initInFlight = null;
      }
    });
  }

  static Future<void> _initializeImpl({bool requestPermission = false}) async {
    final task = TimelineTask()
      ..start('Startup: PushNotificationService.initialize');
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

        final createdAt =
            message.data['created_at']?.toString() ??
            message.sentTime?.toIso8601String() ??
            DateTime.now().toIso8601String();
        final title =
            message.notification?.title ??
            message.data['title']?.toString() ??
            '';
        final body =
            message.notification?.body ??
            message.data['body']?.toString() ??
            '';

        if (title.isNotEmpty || body.isNotEmpty) {
          final model = NotificationModel.fromJson({
            'id': message.data['id'] ?? message.messageId,
            'title': title,
            'body': body,
            'type': message.data['type'],
            'created_at': createdAt,
            'is_read': false,
            'data': message.data,
          });
          _foregroundController.add(model);
        }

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
    } finally {
      task.finish();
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

    if (_router == null && !_navigatorReady.isCompleted) {
      await _navigatorReady.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
    }

    final router = _router;
    if (router == null) return;

    final productId = int.tryParse(data['product_id']?.toString() ?? '');
    final orderId = int.tryParse(data['order_id']?.toString() ?? '');

    if ((type == 'product' || type == 'offer' || type == 'favorite_offer') &&
        productId != null &&
        productId > 0) {
      router.go(AppRoutes.productPath(productId));
    } else if ((type == 'order' || type == 'order_status') &&
        orderId != null &&
        orderId > 0) {
      router.go(AppRoutes.orderDetailsPath(orderId));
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

  static Future<String> _getDeviceId() => CacheHelper.ensureDeviceId();

  static Future<void> sendTokenToBackend(String token) async {
    // ponytail: skip if this exact token is already being sent
    if (!_inFlight.add(token)) return;
    try {
      final deviceId = await _getDeviceId();

      final authToken = CacheHelper.getToken();
      final isLoggedIn = authToken != null && authToken.isNotEmpty;
      final endpoint = isLoggedIn ? 'fcm-token-user' : 'fcm-token';
      final userId = isLoggedIn ? CacheHelper.getUser()?.id : null;
      final signature = '$endpoint|$deviceId|${userId ?? ''}|$token';

      if (CacheHelper.getLastFcmRegistrationSignature() == signature) {
        AppLogger.debug('⏭️ FCM token already registered for this session');
        return;
      }

      AppLogger.debug('Sending FCM registration to backend');

      final response = await DioHelper.postData(
        url: endpoint,
        data: {
          'fcm_token': token,
          'device_id': deviceId,
          'user_id': ?userId,
        },
      );

      if (response.statusCode == 200) {
        await CacheHelper.saveLastFcmRegistrationSignature(signature);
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

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:go_router/go_router.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/app_logger.dart';

class DeepLinkService {
  DeepLinkService._();
  static final DeepLinkService instance = DeepLinkService._();

  StreamSubscription<Uri>? _linkSubscription;
  GoRouter? _router;
  final _appLinks = AppLinks();
  Completer<void> _navigatorReady = Completer<void>();

  // Track the last processed link to prevent double navigation
  int? _lastProcessedId;
  DateTime? _lastProcessTime;

  /// Initialize the deep link service with [GoRouter].
  void initialize(GoRouter router) {
    _router = router;
    if (!_navigatorReady.isCompleted) {
      _navigatorReady.complete();
    }
    unawaited(_handleInitialUri());
    _handleIncomingLinks();
  }

  /// Signals that the root router has been mounted and is ready for routing.
  void markNavigatorReady() {
    if (!_navigatorReady.isCompleted) {
      _navigatorReady.complete();
    }
  }

  /// Handle the initial URI when the app is launched from a link
  Future<void> _handleInitialUri() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        await handleDeepLink(initialUri);
      }
    } on Object catch (e) {
      AppLogger.debug('DeepLinkService initial link error: $e');
    }
  }

  /// Listen to incoming links while the app is running
  void _handleIncomingLinks() {
    unawaited(_linkSubscription?.cancel());
    _linkSubscription = _appLinks.uriLinkStream.listen(
      handleDeepLink,
      onError: (Object err) {
        AppLogger.debug('DeepLinkService stream error: $err');
      },
    );
  }

  /// Process the deep link URI and navigate to the appropriate screen
  Future<void> handleDeepLink(Uri uri) async {
    if (_router == null && !_navigatorReady.isCompleted) {
      await _navigatorReady.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
    }

    if (_router == null) return;

    // Handle product deep links
    // Formats supported:
    // - mousastore://product/123 (host: product, path: /123)
    // - https://mousa-store.fourthpyramidagcy.com/product/123
    int? productId;

    if (uri.scheme == 'mousastore') {
      if (uri.host == 'product') {
        productId = int.tryParse(uri.pathSegments.firstOrNull ?? '');
      }
    } else if (uri.host == 'mousa-store.fourthpyramidagcy.com') {
      if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'product') {
        productId = int.tryParse(uri.pathSegments[1]);
      }
    }

    if (productId != null && productId > 0) {
      // Deduplication check: ignore if it's the same product within 2 seconds
      final now = DateTime.now();
      if (_lastProcessedId == productId &&
          _lastProcessTime != null &&
          now.difference(_lastProcessTime!) < const Duration(seconds: 2)) {
        return;
      }

      _lastProcessedId = productId;
      _lastProcessTime = now;
      _navigateToProduct(productId);
    }
  }

  /// Navigate to product details screen keeping `/home` underneath.
  void _navigateToProduct(int productId) {
    _router?.go(AppRoutes.productPath(productId));
  }

  /// Generate a shareable link for a product
  static String generateProductLink(int productId) =>
      'https://mousa-store.fourthpyramidagcy.com/product/$productId';

  /// Dispose the service
  void dispose() {
    if (_linkSubscription != null) {
      unawaited(_linkSubscription!.cancel());
    }
    _linkSubscription = null;
    _router = null;
    _lastProcessedId = null;
    _lastProcessTime = null;
    if (_navigatorReady.isCompleted) {
      _navigatorReady = Completer<void>();
    }
  }
}

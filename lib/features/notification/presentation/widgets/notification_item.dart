import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/domain/repositories/cart_repository.dart';
import 'package:mousa_store/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:mousa_store/features/notification/data/models/notification_model.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:mousa_store/features/orders/presentation/pages/order_details_view.dart';
import 'package:mousa_store/features/product/data/models/product.dart';
import 'package:mousa_store/features/product/presentation/pages/product_details_page.dart';

class NotificationItem extends StatelessWidget {
  static final _dateFormats = <String, DateFormat>{};
  static DateFormat _dateFormat(String locale) => _dateFormats.putIfAbsent(
    locale,
    () => DateFormat('dd/MM/yyyy hh:mm a', locale),
  );

  const NotificationItem({required this.notification, super.key});

  final NotificationModel notification;

  String _formatDateTime(BuildContext context) =>
      _dateFormat(Localizations.localeOf(context).toString())
          .format(notification.time);

  Future<void> _handleNotificationTap(BuildContext context) async {
    final bloc = context.read<NotificationBloc>();
    if (!notification.isRead && !bloc.isNotificationRead(notification.id)) {
      bloc.markAsReadLocally(notification.id);
    }

    if (notification.data != null) {
      final productIdRaw = notification.data!['product_id'];
      final orderIdRaw = notification.data!['order_id'];

      final productId = productIdRaw is int
          ? productIdRaw
          : (productIdRaw is String ? int.tryParse(productIdRaw) : null);

      final orderId = orderIdRaw is int
          ? orderIdRaw
          : (orderIdRaw is String ? int.tryParse(orderIdRaw) : null);

      if (productId != null && _shouldNavigateToProduct(notification.type)) {
        try {
          final results = await Future.wait<dynamic>([
            getIt<CartRepository>().getCart(),
            getIt<FavoriteRepository>().getFavorites(),
          ]);

          final cartResponse = results[0];
          final favorites = results[1] as List<dynamic>?;

          var isInCart = false;
          if (cartResponse != null && cartResponse is CartResponse) {
            final cart = cartResponse.cart;
            if (cart != null) {
              isInCart = cart.items.any((item) => item.productId == productId);
            }
          }

          var isInFavorites = false;
          if (favorites != null) {
            isInFavorites = favorites.any(
              (p) => p is Product && p.id == productId,
            );
          }

          if ((notification.type == NotificationType.cartOffer ||
                  notification.type == NotificationType.lowStock) &&
              !isInCart) {
            if (context.mounted) {
              _showErrorMessage(
                context,
                customMessage: context.l10n.item_not_in_cart,
              );
            }
            return;
          }

          if ((notification.type == NotificationType.favoriteOffer ||
                  notification.type == NotificationType.lowStockFavorite) &&
              !isInFavorites) {
            if (context.mounted) {
              _showErrorMessage(
                context,
                customMessage: context.l10n.item_not_in_favorites,
              );
            }
            return;
          }

          if (notification.type == NotificationType.limitedStock &&
              !isInCart &&
              !isInFavorites) {
            if (context.mounted) {
              _showErrorMessage(
                context,
                customMessage: context.l10n.item_not_in_cart_or_favorites,
              );
            }
            return;
          }
        } on Exception {
          if (context.mounted) _showErrorMessage(context);
          return;
        }
      }

      if (!context.mounted) return;

      if (productId != null && _shouldNavigateToProduct(notification.type)) {
        unawaited(
          Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (context) => ProductDetailsView(productId: productId),
            ),
          ),
        );
      } else if (orderId != null &&
          (notification.type == NotificationType.orderStatus ||
              notification.type == NotificationType.order)) {
        unawaited(
          Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (context) => OrderDetailsView(orderId: orderId),
            ),
          ),
        );
      } else {
        _showErrorMessage(context);
      }
    } else {
      _showErrorMessage(context);
    }
  }

  void _showErrorMessage(BuildContext context, {String? customMessage}) {
    final message =
        customMessage ??
        (notification.type == NotificationType.favoriteOffer ||
                notification.type == NotificationType.cartOffer
            ? context.l10n.offer_no_longer_available
            : (notification.type == NotificationType.orderStatus ||
                  notification.type == NotificationType.order)
            ? context.l10n.cannot_display_order_details
            : context.l10n.content_not_available);

    CustomSnackBar.show(context, message);
  }

  bool _shouldNavigateToProduct(NotificationType type) =>
      type == NotificationType.product ||
      type == NotificationType.favoriteOffer ||
      type == NotificationType.cartOffer ||
      type == NotificationType.lowStock ||
      type == NotificationType.lowStockFavorite ||
      type == NotificationType.limitedStock ||
      type == NotificationType.specialOffer;

  @override
  Widget build(BuildContext context) {
    final isUnread = context.select<NotificationBloc, bool>(
      (bloc) =>
          !notification.isRead && !bloc.isNotificationRead(notification.id),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: isUnread
            ? context.colors.primary.withAlpha((0.15 * 255).toInt())
            : context.colors.transparent,
        borderRadius: context.radius.mdBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _handleNotificationTap(context),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _NotificationIconWidget(notification: notification),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: context.typography.body.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.subtitle,
                        style: context.typography.bodySmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatDateTime(context),
                        style: context.typography.caption.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationIconWidget extends StatelessWidget {
  const _NotificationIconWidget({required this.notification});

  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    final (icon, bg, color) = switch (notification.type) {
      NotificationType.orderConfirmed ||
      NotificationType.orderShipped ||
      NotificationType.paymentSuccess ||
      NotificationType.order ||
      NotificationType.orderStatus =>
        _isOrderCancelled()
            ? (
                Icons.cancel_outlined,
                const Color(0xFFFFEBEE),
                context.colors.error,
              )
            : (
                Icons.local_shipping_outlined,
                const Color(0xFFE3F2FD),
                context.colors.info,
              ),
      NotificationType.product ||
      NotificationType.specialOffer ||
      NotificationType.cartOffer ||
      NotificationType.favoriteOffer => (
        Icons.local_offer_outlined,
        const Color(0xFFFFECB3),
        context.colors.pending,
      ),
      NotificationType.reward => (
        Icons.card_giftcard,
        const Color(0xFFFFE0B2),
        context.colors.pending,
      ),
      NotificationType.limitedStock ||
      NotificationType.lowStock ||
      NotificationType.lowStockFavorite => (
        Icons.warning_amber_rounded,
        const Color(0xFFFFF3E0),
        context.colors.warning,
      ),
      NotificationType.broadcast => (
        Icons.campaign_outlined,
        const Color(0xFFF3E5F5),
        context.colors.primary,
      ),
    };

    return SizedBox(
      width: 48,
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: context.radius.smBorder,
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }

  bool _isOrderCancelled() =>
      notification.subtitle.contains('إلغاء') ||
      notification.title.contains('إلغاء') ||
      (notification.data != null &&
          notification.data!['status'] == 'cancelled');
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:mousa_store/features/notification/data/models/notification_model.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_bloc.dart';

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
        final cartState = context.read<CartBloc>().state;
        final favoriteState = context.read<FavoriteBloc>().state;
        final isInCart =
            cartState.cart?.items.any((item) => item.productId == productId) ??
            false;
        final isInFavorites = favoriteState.isFavorite(productId);

        if ((notification.type == NotificationType.cartOffer ||
                notification.type == NotificationType.lowStock) &&
            !isInCart) {
          _showErrorMessage(
            context,
            customMessage: context.l10n.item_not_in_cart,
          );
          return;
        }

        if ((notification.type == NotificationType.favoriteOffer ||
                notification.type == NotificationType.lowStockFavorite) &&
            !isInFavorites) {
          _showErrorMessage(
            context,
            customMessage: context.l10n.item_not_in_favorites,
          );
          return;
        }

        if (notification.type == NotificationType.limitedStock &&
            !isInCart &&
            !isInFavorites) {
          _showErrorMessage(
            context,
            customMessage: context.l10n.item_not_in_cart_or_favorites,
          );
          return;
        }
      }

      if (!context.mounted) return;

      if (productId != null && _shouldNavigateToProduct(notification.type)) {
        unawaited(context.push(AppRoutes.productPath(productId)));
      } else if (orderId != null &&
          (notification.type == NotificationType.orderStatus ||
              notification.type == NotificationType.order)) {
        unawaited(context.push(AppRoutes.orderDetailsPath(orderId)));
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tintAlpha = isDark ? 0.18 : 0.12;
    final (icon, bg, color) = switch (notification.type) {
      NotificationType.orderConfirmed ||
      NotificationType.orderShipped ||
      NotificationType.paymentSuccess ||
      NotificationType.order ||
      NotificationType.orderStatus =>
        _isOrderCancelled()
            ? (
                Icons.cancel_outlined,
                context.colors.error.withValues(alpha: tintAlpha),
                context.colors.error,
              )
            : (
                Icons.local_shipping_outlined,
                context.colors.info.withValues(alpha: tintAlpha),
                context.colors.info,
              ),
      NotificationType.product ||
      NotificationType.specialOffer ||
      NotificationType.cartOffer ||
      NotificationType.favoriteOffer => (
        Icons.local_offer_outlined,
        context.colors.pending.withValues(alpha: tintAlpha),
        context.colors.pending,
      ),
      NotificationType.reward => (
        Icons.card_giftcard,
        context.colors.pending.withValues(alpha: tintAlpha),
        context.colors.pending,
      ),
      NotificationType.limitedStock ||
      NotificationType.lowStock ||
      NotificationType.lowStockFavorite => (
        Icons.warning_amber_rounded,
        context.colors.warning.withValues(alpha: tintAlpha),
        context.colors.warning,
      ),
      NotificationType.broadcast => (
        Icons.campaign_outlined,
        context.colors.primary.withValues(alpha: tintAlpha),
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

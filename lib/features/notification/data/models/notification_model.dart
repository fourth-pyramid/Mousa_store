import 'package:mousa_store/core/utils/json_parsers.dart';

enum NotificationType {
  orderConfirmed,
  specialOffer,
  orderShipped,
  reward,
  paymentSuccess,
  limitedStock,
  // API Types
  product,
  order,
  lowStock,
  broadcast,
  cartOffer,
  orderStatus,
  lowStockFavorite,
  favoriteOffer,
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
    this.data,
    this.readAt,
    this.isReadFlag,
    this.isHighlighted = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    NotificationType getNotificationType(String? type) {
      switch (type) {
        case 'product':
          return NotificationType.product;
        case 'order':
          return NotificationType.order;
        case 'low_stock':
          return NotificationType.lowStock;
        case 'low_stock_favorite':
          return NotificationType.lowStockFavorite;
        case 'broadcast':
          return NotificationType.broadcast;
        case 'cart_offer':
          return NotificationType.cartOffer;
        case 'favorite_offer':
          return NotificationType.favoriteOffer;
        case 'offer':
          return NotificationType.specialOffer;
        case 'order_status':
          return NotificationType.orderStatus;
        default:
          return NotificationType.broadcast;
      }
    }

    // Handle nested 'data' field which might come as a Map
    Map<String, dynamic>? extraData;
    if (json['data'] != null && json['data'] is Map) {
      extraData = Map<String, dynamic>.from(json['data'] as Map);
    }

    final rawIsRead = json['is_read'];
    final parsedIsRead = rawIsRead is bool
        ? rawIsRead
        : (rawIsRead is int ? rawIsRead == 1 : null);

    final rawTime = json['created_at'] ?? json['createdAt'] ?? json['sent_at'];
    final parsedTime = rawTime != null
        ? (DateTime.tryParse(rawTime.toString())?.toLocal() ?? DateTime.now())
        : DateTime.now();

    return NotificationModel(
      id:
          JsonParsers.toIntOrNull(json['id']) ??
          (json['id']?.toString().hashCode ?? 0),
      title: json['title'] as String? ?? '',
      subtitle: json['body'] as String? ?? '',
      time: parsedTime,
      type: getNotificationType(json['type'] as String?),
      data: extraData,
      isReadFlag: parsedIsRead,
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'].toString())?.toLocal()
          : null,
    );
  }

  final int id;
  final String title;
  final String subtitle;
  final DateTime time;
  final NotificationType type;
  final Map<String, dynamic>? data;
  final DateTime? readAt;
  final bool? isReadFlag;
  final bool isHighlighted;

  bool get isRead => isReadFlag ?? (readAt != null);
}

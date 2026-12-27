import 'package:mousa_store/core/utils/json_parsers.dart';

class ShippingRateModel {
  const ShippingRateModel({
    required this.governorateId,
    required this.shipping,
    this.estimatedDays,
    this.tax = 0.0,
    this.governorateNameAr,
    this.governorateNameEn,
  });

  factory ShippingRateModel.fromJson(Map<String, dynamic> json) =>
      ShippingRateModel(
        governorateId: JsonParsers.toInt(json['governorate_id']),
        shipping: JsonParsers.toDouble(json['shipping']),
        estimatedDays: json['estimated_days']?.toString(),
        tax: JsonParsers.toDouble(json['tax']),
        governorateNameAr:
            json['governorate_name_ar']?.toString() ??
            json['name_ar']?.toString(),
        governorateNameEn:
            json['governorate_name_en']?.toString() ??
            json['name_en']?.toString(),
      );

  final int governorateId;
  final double shipping;
  final String? estimatedDays;
  final double tax;
  final String? governorateNameAr;
  final String? governorateNameEn;
}

class CouponApplyResult {
  const CouponApplyResult({
    required this.code,
    required this.discountAmount,
    required this.discountType,
    required this.discountValue,
    required this.subtotal,
    required this.finalTotal,
  });

  factory CouponApplyResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return CouponApplyResult(
      code: data['code']?.toString() ?? '',
      discountAmount: JsonParsers.toDouble(data['discount_amount']),
      discountType: data['discount_type']?.toString() ?? '',
      discountValue: JsonParsers.toDouble(data['discount_value']),
      subtotal: JsonParsers.toDouble(data['subtotal']),
      finalTotal: JsonParsers.toDouble(data['final_total']),
    );
  }

  final String code;
  final double discountAmount;
  final String discountType;
  final double discountValue;
  final double subtotal;
  final double finalTotal;
}

class PaymentMethodModel {
  const PaymentMethodModel({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.description,
    this.descriptionAr,
    this.descriptionEn,
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) =>
      PaymentMethodModel(
        code: (json['code'] ?? json['method'] ?? json['slug'] ?? '')
            .toString(),
        nameAr: json['name_ar']?.toString() ?? json['name']?.toString() ?? '',
        nameEn: json['name_en']?.toString() ?? json['name']?.toString() ?? '',
        description: json['description']?.toString(),
        descriptionAr: json['description_ar']?.toString(),
        descriptionEn: json['description_en']?.toString(),
        sortOrder: JsonParsers.toInt(json['sort_order']),
        isActive:
            json['is_active'] == null ||
            json['is_active'] == true ||
            json['is_active'] == 1,
      );

  final String code;
  final String nameAr;
  final String nameEn;
  final String? description;
  final String? descriptionAr;
  final String? descriptionEn;
  final int sortOrder;
  final bool isActive;

  String localizedName(String languageCode) => languageCode == 'ar'
      ? (nameAr.isNotEmpty ? nameAr : nameEn)
      : (nameEn.isNotEmpty ? nameEn : nameAr);

  String? localizedDescription(String languageCode) {
    final preferred = languageCode == 'ar' ? descriptionAr : descriptionEn;
    final fallback = languageCode == 'ar' ? descriptionEn : descriptionAr;
    final value = (preferred != null && preferred.trim().isNotEmpty)
        ? preferred
        : ((description != null && description!.trim().isNotEmpty)
              ? description
              : fallback);
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }
}

class CheckoutResponseModel {
  const CheckoutResponseModel({
    required this.success,
    required this.message,
    required this.orderId,
    this.orderNumber,
    this.taxRate = 0.0,
    this.taxAmount = 0.0,
    this.discountAmount = 0.0,
    this.couponCode,
    this.shipping = 0.0,
    this.estimatedDays,
  });

  factory CheckoutResponseModel.fromJson(Map<String, dynamic> json) {
    final order = json['order'] is Map<String, dynamic>
        ? json['order'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return CheckoutResponseModel(
      success: json['success'] as bool? ?? order.isNotEmpty,
      message: (json['message'] ?? 'Order created successfully').toString(),
      orderId: JsonParsers.toInt(order['id'] ?? json['order_id']),
      orderNumber:
          (order['order_number'] ?? order['orderNumber'])?.toString(),
      taxRate: JsonParsers.toDouble(json['tax_rate']),
      taxAmount: JsonParsers.toDouble(json['tax_amount']),
      discountAmount: JsonParsers.toDouble(json['discount_amount']),
      couponCode: json['coupon_code']?.toString(),
      shipping: JsonParsers.toDouble(json['shipping']),
      estimatedDays: json['estimated_days']?.toString(),
    );
  }

  final bool success;
  final String message;
  final int orderId;
  final String? orderNumber;
  final double taxRate;
  final double taxAmount;
  final double discountAmount;
  final String? couponCode;
  final double shipping;
  final String? estimatedDays;
}

class PayOrderResponseModel {
  const PayOrderResponseModel({
    this.paymentUrl,
    this.referenceCode,
    this.provider,
    this.message,
  });

  factory PayOrderResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final url = data['payment_url']?.toString();
    return PayOrderResponseModel(
      paymentUrl: (url != null && url.trim().isNotEmpty) ? url : null,
      referenceCode: data['reference_code']?.toString(),
      provider: data['provider']?.toString(),
      message: (json['message'] ?? data['message'])?.toString(),
    );
  }

  final String? paymentUrl;
  final String? referenceCode;
  final String? provider;
  final String? message;
}

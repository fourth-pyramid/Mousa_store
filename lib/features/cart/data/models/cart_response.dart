import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mousa_store/core/models/offer.dart';
import 'package:mousa_store/core/utils/json_parsers.dart';
import 'package:mousa_store/features/brands/data/models/brand_model.dart';
import 'package:mousa_store/features/brands/domain/entities/brand.dart';
import 'package:mousa_store/features/categories/data/models/category_model.dart';
import 'package:mousa_store/features/categories/domain/entities/category.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

part 'cart_response.freezed.dart';

@Freezed(toJson: false, fromJson: false)
abstract class CartResponse with _$CartResponse {
  const factory CartResponse({
    required bool success,
    String? message,
    Cart? cart,
    double? taxRate,
    double? taxAmount,
  }) = _CartResponse;

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null &&
        json['data'] is List &&
        (json['data'] as List).isEmpty) {
      return CartResponse(
        success: json['success'] as bool? ?? false,
        message: json['message'] as String?,
        taxRate: JsonParsers.toDoubleOrNull(json['tax_rate']),
        taxAmount: JsonParsers.toDoubleOrNull(json['tax_amount']),
      );
    }

    return CartResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      taxRate: JsonParsers.toDoubleOrNull(json['tax_rate']),
      taxAmount: JsonParsers.toDoubleOrNull(json['tax_amount']),
      cart: json['cart'] != null
          ? Cart.fromJson(json['cart'] as Map<String, dynamic>)
          : null,
    );
  }
}

@Freezed(toJson: false, fromJson: false)
abstract class Cart with _$Cart {
  const factory Cart({
    required int id,
    required int userId,
    required double total,
    required List<CartItem> items,
    String? status,
    double? taxRate,
    double? taxAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Cart;

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
    id: JsonParsers.toInt(json['id']),
    userId: JsonParsers.toInt(json['user_id']),
    status: json['status'] as String?,
    total: JsonParsers.toDouble(json['total']),
    taxRate: JsonParsers.toDoubleOrNull(json['tax_rate']),
    taxAmount: JsonParsers.toDoubleOrNull(json['tax_amount']),
    createdAt: json['created_at'] != null
        ? DateTime.tryParse(json['created_at'] as String)
        : null,
    updatedAt: json['updated_at'] != null
        ? DateTime.tryParse(json['updated_at'] as String)
        : null,
    items:
        (json['items'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList() ??
        const [],
  );
}

@Freezed(toJson: false, fromJson: false)
abstract class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({
    required int id,
    required String name,
    required String desc,
    required String price,
    required String imagePath,
    required List<String> imagesPath,
    required int quantity,
    int? productId,
    int? propertyId,
    double? lineTotal,
    int? stock,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? brandId,
    Brand? brand,
    List<Category>? categories,
    List<Offer>? offers,
    Properties? properties,
    Map<String, String>? itemAttributes,
  }) = _CartItem;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final product = Product.fromJson(json);
    final parsedPropertyId =
        JsonParsers.toIntOrNull(json['property_id']) ?? product.id;
    return CartItem(
      id: product.id,
      productId: JsonParsers.toIntOrNull(json['product_id']),
      propertyId: parsedPropertyId,
      name: product.name,
      desc: product.desc,
      price: product.price,
      imagePath: product.imagePath,
      imagesPath: product.imagesPath,
      quantity: JsonParsers.toInt(json['quantity'], fallback: 1),
      lineTotal: JsonParsers.toDoubleOrNull(json['line_total']),
      stock: product.stock,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
      brandId: product.brandId,
      brand: product.brand,
      categories: product.categories,
      offers: product.offers,
      properties: product.properties,
      itemAttributes: json['attributes'] is Map<String, dynamic>
          ? Map<String, String>.from(
              (json['attributes'] as Map<String, dynamic>).map(
                (k, v) => MapEntry(k, v.toString()),
              ),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'product_id': productId,
    'property_id': propertyId ?? id,
    'name': name,
    'desc': desc,
    'price': price,
    'image_path': imagePath,
    'images_path': imagesPath,
    'quantity': quantity,
    'line_total': lineTotal,
    'stock': stock,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'brand_id': brandId,
    'brand': brand == null ? null : BrandModel.fromEntity(brand!).toJson(),
    'categories': categories
        ?.map((e) => CategoryModel.fromEntity(e).toJson())
        .toList(),
    'offers': offers?.map((e) => e.toJson()).toList(),
    'properties': properties?.toJson(),
    'attributes': itemAttributes,
  };

  double get baseUnitPrice => double.tryParse(price) ?? 0.0;

  double get discountPercent =>
      (offers?.isNotEmpty ?? false) ? offers!.first.discountPrice : 0.0;

  double get discountedUnitPrice => discountPercent > 0
      ? baseUnitPrice * (1 - discountPercent / 100)
      : baseUnitPrice;

  double get subtotalBeforeDiscount => baseUnitPrice * quantity;

  double get effectiveLineTotal => lineTotal ?? (discountedUnitPrice * quantity);

  double get offerDiscountAmount =>
      (subtotalBeforeDiscount - effectiveLineTotal).clamp(0.0, double.infinity);
}

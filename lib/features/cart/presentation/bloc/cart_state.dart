import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';

part 'cart_state.freezed.dart';

enum CartSuccessType { added, removed, updated }

@freezed
abstract class CartState with _$CartState {
  const CartState._();

  const factory CartState({
    @Default(RequestStatus.initial) RequestStatus status,
    @Default(RequestStatus.initial) RequestStatus actionStatus,
    Cart? cart,
    String? errorMessage,
    CartSuccessType? successType,
  }) = _CartState;

  int get cartCount =>
      cart?.items.fold<int>(0, (sum, item) => sum + item.quantity) ?? 0;

  int quantityForProduct(int productId) {
    final items = cart?.items;
    if (items == null || items.isEmpty) return 0;
    return items
        .where(
          (item) =>
              item.productId == productId ||
              (item.propertyId ?? item.id) == productId,
        )
        .fold<int>(0, (sum, item) => sum + item.quantity);
  }

  int quantityForProperty(int propertyId) {
    final items = cart?.items;
    if (items == null || items.isEmpty) return 0;
    return items
        .where((item) => (item.propertyId ?? item.id) == propertyId)
        .fold<int>(0, (sum, item) => sum + item.quantity);
  }

  bool containsProduct(int productId) => quantityForProduct(productId) > 0;

  bool containsProperty(int propertyId) => quantityForProperty(propertyId) > 0;
}

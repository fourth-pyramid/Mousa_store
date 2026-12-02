import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';

part 'cart_event.freezed.dart';

@freezed
sealed class CartEvent with _$CartEvent {
  const factory CartEvent.fetchRequested({
    @Default(false) bool silent,
    int? governorateId,
  }) = CartFetchRequested;

  const factory CartEvent.itemAdded({
    required int propertyId,
    required int quantity,
    CartItem? guestItem,
  }) = CartItemAdded;

  const factory CartEvent.quantityUpdated({
    required int cartItemId,
    required int quantity,
  }) = CartQuantityUpdated;

  const factory CartEvent.itemRemoved({required int cartItemId}) =
      CartItemRemoved;

  const factory CartEvent.guestCleared() = CartGuestCleared;

  const factory CartEvent.resetRequested() = CartResetRequested;
}

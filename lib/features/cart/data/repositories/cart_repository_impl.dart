import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:mousa_store/features/cart/data/datasources/guest_cart_local_data_source.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(
    this._remoteDataSource,
    this._guestCartLocalDataSource,
  );

  final CartRemoteDataSource _remoteDataSource;
  final GuestCartLocalDataSource _guestCartLocalDataSource;

  bool get _isLoggedIn => CacheHelper.getToken() != null;

  @override
  Future<CartResponse> getCart({int? governorateId}) async {
    if (!_isLoggedIn) {
      return _guestCartLocalDataSource.getCart();
    }
    final response = await _remoteDataSource.getCart(
      governorateId: governorateId,
    );
    return CartResponse.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartResponse> addToCart({
    required int propertyId,
    required int quantity,
    CartItem? guestItem,
  }) async {
    if (!_isLoggedIn) {
      if (guestItem == null) {
        throw StateError('Guest cart item details are required');
      }
      return _guestCartLocalDataSource.addItem(guestItem);
    }
    final response = await _remoteDataSource.addToCart(
      propertyId: propertyId,
      quantity: quantity,
    );
    return CartResponse.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartResponse> updateCartItem({
    required int cartItemId,
    required int quantity,
  }) async {
    if (!_isLoggedIn) {
      return _guestCartLocalDataSource.updateItemQuantity(
        propertyId: cartItemId,
        quantity: quantity,
      );
    }
    final response = await _remoteDataSource.updateCartItem(
      cartItemId: cartItemId,
      quantity: quantity,
    );
    return CartResponse.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> removeFromCart({required int cartItemId}) {
    if (!_isLoggedIn) {
      return _guestCartLocalDataSource.removeItem(propertyId: cartItemId);
    }
    return _remoteDataSource.removeFromCart(cartItemId: cartItemId);
  }

  @override
  Future<void> clearGuestCart() => _guestCartLocalDataSource.clear();
}

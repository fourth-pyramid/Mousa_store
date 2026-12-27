import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';

abstract interface class CartRepository {
  Future<Either<Failure, CartResponse>> getCart({
    int? governorateId,
    CancelToken? cancelToken,
  });

  Future<Either<Failure, CartResponse>> addToCart({
    required int propertyId,
    required int quantity,
    CartItem? guestItem,
  });

  Future<Either<Failure, CartResponse>> updateCartItem({
    required int cartItemId,
    required int quantity,
  });

  Future<Either<Failure, Unit>> removeFromCart({required int cartItemId});

  Future<Either<Failure, Unit>> clearGuestCart();
}

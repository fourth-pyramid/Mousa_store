import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/domain/repositories/cart_repository.dart';

class GetCartUseCase {
  const GetCartUseCase(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, CartResponse>> call({
    int? governorateId,
    CancelToken? cancelToken,
  }) => _repository.getCart(
    governorateId: governorateId,
    cancelToken: cancelToken,
  );
}

class AddToCartUseCase {
  const AddToCartUseCase(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, CartResponse>> call({
    required int propertyId,
    required int quantity,
    CartItem? guestItem,
  }) => _repository.addToCart(
    propertyId: propertyId,
    quantity: quantity,
    guestItem: guestItem,
  );
}

class UpdateCartItemUseCase {
  const UpdateCartItemUseCase(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, CartResponse>> call({
    required int cartItemId,
    required int quantity,
  }) =>
      _repository.updateCartItem(cartItemId: cartItemId, quantity: quantity);
}

class RemoveFromCartUseCase {
  const RemoveFromCartUseCase(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, Unit>> call({required int cartItemId}) =>
      _repository.removeFromCart(cartItemId: cartItemId);
}

class ClearGuestCartUseCase {
  const ClearGuestCartUseCase(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.clearGuestCart();
}

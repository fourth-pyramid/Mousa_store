import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:mousa_store/features/cart/data/datasources/guest_cart_local_data_source.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/domain/repositories/cart_repository.dart';

final class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(
    this._remoteDataSource,
    this._guestCartLocalDataSource,
  );

  final CartRemoteDataSource _remoteDataSource;
  final GuestCartLocalDataSource _guestCartLocalDataSource;

  @override
  Future<Either<Failure, CartResponse>> getCart({
    int? governorateId,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.getCart(
        governorateId: governorateId,
        cancelToken: cancelToken,
      );
      return Right(
        CartResponse.fromJson(response.data as Map<String, dynamic>),
      );
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, CartResponse>> addToCart({
    required int propertyId,
    required int quantity,
    CartItem? guestItem,
  }) async {
    try {
      final response = await _remoteDataSource.addToCart(
        propertyId: propertyId,
        quantity: quantity,
      );
      return Right(
        CartResponse.fromJson(response.data as Map<String, dynamic>),
      );
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, CartResponse>> updateCartItem({
    required int cartItemId,
    required int quantity,
  }) async {
    try {
      final response = await _remoteDataSource.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );
      return Right(
        CartResponse.fromJson(response.data as Map<String, dynamic>),
      );
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeFromCart({
    required int cartItemId,
  }) async {
    try {
      await _remoteDataSource.removeFromCart(cartItemId: cartItemId);
      return const Right(unit);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> clearGuestCart() async {
    try {
      await _guestCartLocalDataSource.clear();
      return const Right(unit);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}

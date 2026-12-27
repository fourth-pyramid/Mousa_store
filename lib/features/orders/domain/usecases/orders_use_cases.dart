import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/data/models/order_model.dart';
import 'package:mousa_store/features/orders/domain/repositories/orders_repository.dart';

class GetOrdersUseCase {
  const GetOrdersUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, List<OrderModel>>> call({CancelToken? cancelToken}) =>
      _repository.getOrders(cancelToken: cancelToken);
}

class GetOrderDetailsUseCase {
  const GetOrderDetailsUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, OrderDetailsData>> call(
    int orderId, {
    CancelToken? cancelToken,
  }) => _repository.getOrderDetails(orderId, cancelToken: cancelToken);
}

class TrackOrderUseCase {
  const TrackOrderUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, OrderDetailsData>> call({
    required String orderNumber,
    String? contact,
    CancelToken? cancelToken,
  }) => _repository.trackOrder(
    orderNumber: orderNumber,
    contact: contact,
    cancelToken: cancelToken,
  );
}

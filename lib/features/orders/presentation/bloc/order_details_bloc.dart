import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:mousa_store/features/orders/presentation/bloc/order_details_event.dart';
import 'package:mousa_store/features/orders/presentation/bloc/order_details_state.dart';

final class OrderDetailsBloc
    extends Bloc<OrderDetailsEvent, OrderDetailsState> {
  OrderDetailsBloc({required GetOrderDetailsUseCase getOrderDetailsUseCase})
    : _getOrderDetailsUseCase = getOrderDetailsUseCase,
      super(const OrderDetailsState()) {
    on<OrderDetailsFetchRequested>(_onOrderDetailsFetchRequested);
  }

  final GetOrderDetailsUseCase _getOrderDetailsUseCase;
  CancelToken? _cancelToken;

  Future<void> _onOrderDetailsFetchRequested(
    OrderDetailsFetchRequested event,
    Emitter<OrderDetailsState> emit,
  ) async {
    _cancelToken?.cancel('Cancelled by a newer order details request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(state.copyWith(status: OrderDetailsStatus.loading));
    final result = await _getOrderDetailsUseCase(
      event.orderId,
      cancelToken: cancelToken,
    );
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrderDetailsStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (orderDetails) => emit(
        state.copyWith(
          status: OrderDetailsStatus.success,
          orderDetails: orderDetails,
        ),
      ),
    );
  }

  // Compatibility helper
  Future<void> getOrderDetails(int orderId) async {
    add(OrderDetailsFetchRequested(orderId));
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('OrderDetailsBloc closed');
    return super.close();
  }
}

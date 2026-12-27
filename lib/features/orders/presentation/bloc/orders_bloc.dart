import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/orders/data/models/order_model.dart';
import 'package:mousa_store/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_event.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_state.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';

final class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc({
    required GetOrdersUseCase getOrdersUseCase,
    TrackOrderUseCase? trackOrderUseCase,
  }) : _getOrdersUseCase = getOrdersUseCase,
       _trackOrderUseCase = trackOrderUseCase,
       super(const OrdersState()) {
    on<OrdersFetchRequested>(_onOrdersFetchRequested);
    on<OrdersSearchQueryChanged>(_onOrdersSearchQueryChanged);
    on<OrdersFilterChanged>(_onOrdersFilterChanged);
    on<OrdersFiltersCleared>(_onOrdersFiltersCleared);
    on<OrdersTrackRequested>(_onOrdersTrackRequested);
    on<OrdersTrackReset>(_onOrdersTrackReset);
  }

  final GetOrdersUseCase _getOrdersUseCase;
  final TrackOrderUseCase? _trackOrderUseCase;
  CancelToken? _cancelToken;
  List<OrderModel> _allOrders = [];

  Future<void> _onOrdersFetchRequested(
    OrdersFetchRequested event,
    Emitter<OrdersState> emit,
  ) async {
    _cancelToken?.cancel('Cancelled by a newer orders request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(state.copyWith(status: OrdersStatus.loading));
    final result = await _getOrdersUseCase(cancelToken: cancelToken);
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrdersStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (orders) {
        _allOrders = List<OrderModel>.from(orders)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        var activeCount = 0;
        var completedCount = 0;
        var cancelledCount = 0;
        for (final order in _allOrders) {
          switch (OrderStatusHelper.resolveStepKey(order.status)) {
            case OrderStepKey.pending:
            case OrderStepKey.paid:
            case OrderStepKey.processing:
              activeCount++;
            case OrderStepKey.completed:
              completedCount++;
            case OrderStepKey.cancelled:
              cancelledCount++;
          }
        }

        emit(
          state.copyWith(
            status: OrdersStatus.success,
            errorMessage: null,
            orders: _applyFilters(
              source: _allOrders,
              query: state.searchQuery,
              filter: state.selectedFilter,
            ),
            totalOrdersCount: _allOrders.length,
            activeOrdersCount: activeCount,
            completedOrdersCount: completedCount,
            cancelledOrdersCount: cancelledCount,
          ),
        );
      },
    );
  }

  void _onOrdersSearchQueryChanged(
    OrdersSearchQueryChanged event,
    Emitter<OrdersState> emit,
  ) {
    final query = event.query;
    emit(
      state.copyWith(
        searchQuery: query,
        orders: _applyFilters(
          source: _allOrders,
          query: query,
          filter: state.selectedFilter,
        ),
      ),
    );
  }

  void _onOrdersFilterChanged(
    OrdersFilterChanged event,
    Emitter<OrdersState> emit,
  ) {
    if (state.selectedFilter == event.filter) return;
    emit(
      state.copyWith(
        selectedFilter: event.filter,
        orders: _applyFilters(
          source: _allOrders,
          query: state.searchQuery,
          filter: event.filter,
        ),
      ),
    );
  }

  void _onOrdersFiltersCleared(
    OrdersFiltersCleared event,
    Emitter<OrdersState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: '',
        selectedFilter: OrderStatusFilter.all,
        orders: _allOrders,
      ),
    );
  }

  List<OrderModel> _applyFilters({
    required List<OrderModel> source,
    required String query,
    required OrderStatusFilter filter,
  }) {
    final normalizedQuery = query
        .trim()
        .replaceFirst(RegExp('^#+'), '')
        .toLowerCase();

    return source.where((order) {
      if (!OrderStatusHelper.matchesFilter(order.status, filter)) {
        return false;
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }
      final normalizedNumber = order.orderNumber
          .replaceFirst(RegExp('^#+'), '')
          .toLowerCase();
      return normalizedNumber.contains(normalizedQuery);
    }).toList();
  }

  Future<void> _onOrdersTrackRequested(
    OrdersTrackRequested event,
    Emitter<OrdersState> emit,
  ) async {
    final trackUseCase = _trackOrderUseCase;
    if (trackUseCase == null) return;

    emit(
      state.copyWith(
        trackStatus: OrdersStatus.loading,
        trackedOrder: null,
        trackErrorMessage: null,
        trackRequiresContact: false,
      ),
    );

    final result = await trackUseCase(
      orderNumber: event.orderNumber,
      contact: event.contact,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          trackStatus: OrdersStatus.failure,
          trackRequiresContact: failure is ValidationFailure,
          trackErrorMessage: failure.errorMessage,
        ),
      ),
      (orderDetails) => emit(
        state.copyWith(
          trackStatus: OrdersStatus.success,
          trackedOrder: orderDetails,
          trackRequiresContact: false,
        ),
      ),
    );
  }

  void _onOrdersTrackReset(
    OrdersTrackReset event,
    Emitter<OrdersState> emit,
  ) {
    emit(
      state.copyWith(
        trackStatus: OrdersStatus.initial,
        trackedOrder: null,
        trackErrorMessage: null,
        trackRequiresContact: false,
      ),
    );
  }

  // Compatibility helpers
  Future<void> getOrders() async {
    add(const OrdersFetchRequested());
  }

  void updateSearchQuery(String query) {
    add(OrdersSearchQueryChanged(query));
  }

  void updateFilter(OrderStatusFilter filter) {
    add(OrdersFilterChanged(filter));
  }

  void clearFilters() {
    add(const OrdersFiltersCleared());
  }

  void trackOrder({required String orderNumber, String? contact}) {
    add(OrdersTrackRequested(orderNumber: orderNumber, contact: contact));
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('OrdersBloc closed');
    return super.close();
  }
}

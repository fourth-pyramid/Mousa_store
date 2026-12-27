import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/data/models/order_model.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';

part 'orders_state.freezed.dart';

enum OrdersStatus { initial, loading, success, failure }

@freezed
abstract class OrdersState with _$OrdersState {
  const factory OrdersState({
    @Default(OrdersStatus.initial) OrdersStatus status,
    @Default([]) List<OrderModel> orders,
    @Default('') String searchQuery,
    @Default(OrderStatusFilter.all) OrderStatusFilter selectedFilter,
    @Default(0) int totalOrdersCount,
    @Default(0) int activeOrdersCount,
    @Default(0) int completedOrdersCount,
    @Default(0) int cancelledOrdersCount,
    String? errorMessage,
    @Default(OrdersStatus.initial) OrdersStatus trackStatus,
    OrderDetailsData? trackedOrder,
    String? trackErrorMessage,
    @Default(false) bool trackRequiresContact,
  }) = _OrdersState;
}

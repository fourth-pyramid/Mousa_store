import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';

part 'orders_event.freezed.dart';

@freezed
sealed class OrdersEvent with _$OrdersEvent {
  const factory OrdersEvent.fetchRequested() = OrdersFetchRequested;
  const factory OrdersEvent.searchQueryChanged(String query) =
      OrdersSearchQueryChanged;
  const factory OrdersEvent.filterChanged(OrderStatusFilter filter) =
      OrdersFilterChanged;
  const factory OrdersEvent.filtersCleared() = OrdersFiltersCleared;
  const factory OrdersEvent.trackRequested({
    required String orderNumber,
    String? contact,
  }) = OrdersTrackRequested;
  const factory OrdersEvent.trackReset() = OrdersTrackReset;
}

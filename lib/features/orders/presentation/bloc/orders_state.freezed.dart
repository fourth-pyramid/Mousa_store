// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'orders_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrdersState {

 OrdersStatus get status; List<OrderModel> get orders; String get searchQuery; OrderStatusFilter get selectedFilter; int get totalOrdersCount; int get activeOrdersCount; int get completedOrdersCount; int get cancelledOrdersCount; String? get errorMessage; OrdersStatus get trackStatus; OrderDetailsData? get trackedOrder; String? get trackErrorMessage; bool get trackRequiresContact;
/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersStateCopyWith<OrdersState> get copyWith => _$OrdersStateCopyWithImpl<OrdersState>(this as OrdersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrdersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.orders, _this.orders)&&(identical(other.searchQuery, _this.searchQuery) || other.searchQuery == _this.searchQuery)&&(identical(other.selectedFilter, _this.selectedFilter) || other.selectedFilter == _this.selectedFilter)&&(identical(other.totalOrdersCount, _this.totalOrdersCount) || other.totalOrdersCount == _this.totalOrdersCount)&&(identical(other.activeOrdersCount, _this.activeOrdersCount) || other.activeOrdersCount == _this.activeOrdersCount)&&(identical(other.completedOrdersCount, _this.completedOrdersCount) || other.completedOrdersCount == _this.completedOrdersCount)&&(identical(other.cancelledOrdersCount, _this.cancelledOrdersCount) || other.cancelledOrdersCount == _this.cancelledOrdersCount)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&(identical(other.trackStatus, _this.trackStatus) || other.trackStatus == _this.trackStatus)&&(identical(other.trackedOrder, _this.trackedOrder) || other.trackedOrder == _this.trackedOrder)&&(identical(other.trackErrorMessage, _this.trackErrorMessage) || other.trackErrorMessage == _this.trackErrorMessage)&&(identical(other.trackRequiresContact, _this.trackRequiresContact) || other.trackRequiresContact == _this.trackRequiresContact));
}


@override
int get hashCode {
  final _this = this as OrdersState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.orders),_this.searchQuery,_this.selectedFilter,_this.totalOrdersCount,_this.activeOrdersCount,_this.completedOrdersCount,_this.cancelledOrdersCount,_this.errorMessage,_this.trackStatus,_this.trackedOrder,_this.trackErrorMessage,_this.trackRequiresContact);
}

@override
String toString() {
  final _this = this as OrdersState;
  return 'OrdersState(status: ${_this.status}, orders: ${_this.orders}, searchQuery: ${_this.searchQuery}, selectedFilter: ${_this.selectedFilter}, totalOrdersCount: ${_this.totalOrdersCount}, activeOrdersCount: ${_this.activeOrdersCount}, completedOrdersCount: ${_this.completedOrdersCount}, cancelledOrdersCount: ${_this.cancelledOrdersCount}, errorMessage: ${_this.errorMessage}, trackStatus: ${_this.trackStatus}, trackedOrder: ${_this.trackedOrder}, trackErrorMessage: ${_this.trackErrorMessage}, trackRequiresContact: ${_this.trackRequiresContact})';
}


}

/// @nodoc
abstract mixin class $OrdersStateCopyWith<$Res>  {
  factory $OrdersStateCopyWith(OrdersState value, $Res Function(OrdersState) _then) = _$OrdersStateCopyWithImpl;
@useResult
$Res call({
 OrdersStatus status, List<OrderModel> orders, String searchQuery, OrderStatusFilter selectedFilter, int totalOrdersCount, int activeOrdersCount, int completedOrdersCount, int cancelledOrdersCount, String? errorMessage, OrdersStatus trackStatus, OrderDetailsData? trackedOrder, String? trackErrorMessage, bool trackRequiresContact
});




}
/// @nodoc
class _$OrdersStateCopyWithImpl<$Res>
    implements $OrdersStateCopyWith<$Res> {
  _$OrdersStateCopyWithImpl(this._self, this._then);

  final OrdersState _self;
  final $Res Function(OrdersState) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? orders = null,Object? searchQuery = null,Object? selectedFilter = null,Object? totalOrdersCount = null,Object? activeOrdersCount = null,Object? completedOrdersCount = null,Object? cancelledOrdersCount = null,Object? errorMessage = freezed,Object? trackStatus = null,Object? trackedOrder = freezed,Object? trackErrorMessage = freezed,Object? trackRequiresContact = null,}) {
  return _then(OrdersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrdersStatus,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderModel>,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,selectedFilter: null == selectedFilter ? _self.selectedFilter : selectedFilter // ignore: cast_nullable_to_non_nullable
as OrderStatusFilter,totalOrdersCount: null == totalOrdersCount ? _self.totalOrdersCount : totalOrdersCount // ignore: cast_nullable_to_non_nullable
as int,activeOrdersCount: null == activeOrdersCount ? _self.activeOrdersCount : activeOrdersCount // ignore: cast_nullable_to_non_nullable
as int,completedOrdersCount: null == completedOrdersCount ? _self.completedOrdersCount : completedOrdersCount // ignore: cast_nullable_to_non_nullable
as int,cancelledOrdersCount: null == cancelledOrdersCount ? _self.cancelledOrdersCount : cancelledOrdersCount // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,trackStatus: null == trackStatus ? _self.trackStatus : trackStatus // ignore: cast_nullable_to_non_nullable
as OrdersStatus,trackedOrder: freezed == trackedOrder ? _self.trackedOrder : trackedOrder // ignore: cast_nullable_to_non_nullable
as OrderDetailsData?,trackErrorMessage: freezed == trackErrorMessage ? _self.trackErrorMessage : trackErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,trackRequiresContact: null == trackRequiresContact ? _self.trackRequiresContact : trackRequiresContact // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OrdersState].
extension OrdersStatePatterns on OrdersState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrdersState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrdersState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrdersState value)  $default,){
final _that = this;
switch (_that) {
case _OrdersState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrdersState value)?  $default,){
final _that = this;
switch (_that) {
case _OrdersState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrdersStatus status,  List<OrderModel> orders,  String searchQuery,  OrderStatusFilter selectedFilter,  int totalOrdersCount,  int activeOrdersCount,  int completedOrdersCount,  int cancelledOrdersCount,  String? errorMessage,  OrdersStatus trackStatus,  OrderDetailsData? trackedOrder,  String? trackErrorMessage,  bool trackRequiresContact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrdersState() when $default != null:
return $default(_that.status,_that.orders,_that.searchQuery,_that.selectedFilter,_that.totalOrdersCount,_that.activeOrdersCount,_that.completedOrdersCount,_that.cancelledOrdersCount,_that.errorMessage,_that.trackStatus,_that.trackedOrder,_that.trackErrorMessage,_that.trackRequiresContact);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrdersStatus status,  List<OrderModel> orders,  String searchQuery,  OrderStatusFilter selectedFilter,  int totalOrdersCount,  int activeOrdersCount,  int completedOrdersCount,  int cancelledOrdersCount,  String? errorMessage,  OrdersStatus trackStatus,  OrderDetailsData? trackedOrder,  String? trackErrorMessage,  bool trackRequiresContact)  $default,) {final _that = this;
switch (_that) {
case _OrdersState():
return $default(_that.status,_that.orders,_that.searchQuery,_that.selectedFilter,_that.totalOrdersCount,_that.activeOrdersCount,_that.completedOrdersCount,_that.cancelledOrdersCount,_that.errorMessage,_that.trackStatus,_that.trackedOrder,_that.trackErrorMessage,_that.trackRequiresContact);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrdersStatus status,  List<OrderModel> orders,  String searchQuery,  OrderStatusFilter selectedFilter,  int totalOrdersCount,  int activeOrdersCount,  int completedOrdersCount,  int cancelledOrdersCount,  String? errorMessage,  OrdersStatus trackStatus,  OrderDetailsData? trackedOrder,  String? trackErrorMessage,  bool trackRequiresContact)?  $default,) {final _that = this;
switch (_that) {
case _OrdersState() when $default != null:
return $default(_that.status,_that.orders,_that.searchQuery,_that.selectedFilter,_that.totalOrdersCount,_that.activeOrdersCount,_that.completedOrdersCount,_that.cancelledOrdersCount,_that.errorMessage,_that.trackStatus,_that.trackedOrder,_that.trackErrorMessage,_that.trackRequiresContact);case _:
  return null;

}
}

}

/// @nodoc


class _OrdersState implements OrdersState {
  const _OrdersState({this.status = OrdersStatus.initial,  List<OrderModel> orders = const [], this.searchQuery = '', this.selectedFilter = OrderStatusFilter.all, this.totalOrdersCount = 0, this.activeOrdersCount = 0, this.completedOrdersCount = 0, this.cancelledOrdersCount = 0, this.errorMessage, this.trackStatus = OrdersStatus.initial, this.trackedOrder, this.trackErrorMessage, this.trackRequiresContact = false}): _orders = orders;
  

@override@JsonKey() final  OrdersStatus status;
 final  List<OrderModel> _orders;
@override@JsonKey() List<OrderModel> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

@override@JsonKey() final  String searchQuery;
@override@JsonKey() final  OrderStatusFilter selectedFilter;
@override@JsonKey() final  int totalOrdersCount;
@override@JsonKey() final  int activeOrdersCount;
@override@JsonKey() final  int completedOrdersCount;
@override@JsonKey() final  int cancelledOrdersCount;
@override final  String? errorMessage;
@override@JsonKey() final  OrdersStatus trackStatus;
@override final  OrderDetailsData? trackedOrder;
@override final  String? trackErrorMessage;
@override@JsonKey() final  bool trackRequiresContact;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrdersStateCopyWith<_OrdersState> get copyWith => __$OrdersStateCopyWithImpl<_OrdersState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdersState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.orders, _orders)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.selectedFilter, selectedFilter) || other.selectedFilter == selectedFilter)&&(identical(other.totalOrdersCount, totalOrdersCount) || other.totalOrdersCount == totalOrdersCount)&&(identical(other.activeOrdersCount, activeOrdersCount) || other.activeOrdersCount == activeOrdersCount)&&(identical(other.completedOrdersCount, completedOrdersCount) || other.completedOrdersCount == completedOrdersCount)&&(identical(other.cancelledOrdersCount, cancelledOrdersCount) || other.cancelledOrdersCount == cancelledOrdersCount)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.trackStatus, trackStatus) || other.trackStatus == trackStatus)&&(identical(other.trackedOrder, trackedOrder) || other.trackedOrder == trackedOrder)&&(identical(other.trackErrorMessage, trackErrorMessage) || other.trackErrorMessage == trackErrorMessage)&&(identical(other.trackRequiresContact, trackRequiresContact) || other.trackRequiresContact == trackRequiresContact));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_orders),searchQuery,selectedFilter,totalOrdersCount,activeOrdersCount,completedOrdersCount,cancelledOrdersCount,errorMessage,trackStatus,trackedOrder,trackErrorMessage,trackRequiresContact);
}

@override
String toString() {
    return 'OrdersState(status: $status, orders: $orders, searchQuery: $searchQuery, selectedFilter: $selectedFilter, totalOrdersCount: $totalOrdersCount, activeOrdersCount: $activeOrdersCount, completedOrdersCount: $completedOrdersCount, cancelledOrdersCount: $cancelledOrdersCount, errorMessage: $errorMessage, trackStatus: $trackStatus, trackedOrder: $trackedOrder, trackErrorMessage: $trackErrorMessage, trackRequiresContact: $trackRequiresContact)';
}


}

/// @nodoc
abstract mixin class _$OrdersStateCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory _$OrdersStateCopyWith(_OrdersState value, $Res Function(_OrdersState) _then) = __$OrdersStateCopyWithImpl;
@override @useResult
$Res call({
 OrdersStatus status, List<OrderModel> orders, String searchQuery, OrderStatusFilter selectedFilter, int totalOrdersCount, int activeOrdersCount, int completedOrdersCount, int cancelledOrdersCount, String? errorMessage, OrdersStatus trackStatus, OrderDetailsData? trackedOrder, String? trackErrorMessage, bool trackRequiresContact
});




}
/// @nodoc
class __$OrdersStateCopyWithImpl<$Res>
    implements _$OrdersStateCopyWith<$Res> {
  __$OrdersStateCopyWithImpl(this._self, this._then);

  final _OrdersState _self;
  final $Res Function(_OrdersState) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? orders = null,Object? searchQuery = null,Object? selectedFilter = null,Object? totalOrdersCount = null,Object? activeOrdersCount = null,Object? completedOrdersCount = null,Object? cancelledOrdersCount = null,Object? errorMessage = freezed,Object? trackStatus = null,Object? trackedOrder = freezed,Object? trackErrorMessage = freezed,Object? trackRequiresContact = null,}) {
  return _then(_OrdersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrdersStatus,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderModel>,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,selectedFilter: null == selectedFilter ? _self.selectedFilter : selectedFilter // ignore: cast_nullable_to_non_nullable
as OrderStatusFilter,totalOrdersCount: null == totalOrdersCount ? _self.totalOrdersCount : totalOrdersCount // ignore: cast_nullable_to_non_nullable
as int,activeOrdersCount: null == activeOrdersCount ? _self.activeOrdersCount : activeOrdersCount // ignore: cast_nullable_to_non_nullable
as int,completedOrdersCount: null == completedOrdersCount ? _self.completedOrdersCount : completedOrdersCount // ignore: cast_nullable_to_non_nullable
as int,cancelledOrdersCount: null == cancelledOrdersCount ? _self.cancelledOrdersCount : cancelledOrdersCount // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,trackStatus: null == trackStatus ? _self.trackStatus : trackStatus // ignore: cast_nullable_to_non_nullable
as OrdersStatus,trackedOrder: freezed == trackedOrder ? _self.trackedOrder : trackedOrder // ignore: cast_nullable_to_non_nullable
as OrderDetailsData?,trackErrorMessage: freezed == trackErrorMessage ? _self.trackErrorMessage : trackErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,trackRequiresContact: null == trackRequiresContact ? _self.trackRequiresContact : trackRequiresContact // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'orders_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrdersEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrdersEvent()';
}


}

/// @nodoc
class $OrdersEventCopyWith<$Res>  {
$OrdersEventCopyWith(OrdersEvent _, $Res Function(OrdersEvent) __);
}


/// Adds pattern-matching-related methods to [OrdersEvent].
extension OrdersEventPatterns on OrdersEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OrdersFetchRequested value)?  fetchRequested,TResult Function( OrdersSearchQueryChanged value)?  searchQueryChanged,TResult Function( OrdersFilterChanged value)?  filterChanged,TResult Function( OrdersFiltersCleared value)?  filtersCleared,TResult Function( OrdersTrackRequested value)?  trackRequested,TResult Function( OrdersTrackReset value)?  trackReset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OrdersFetchRequested() when fetchRequested != null:
return fetchRequested(_that);case OrdersSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case OrdersFilterChanged() when filterChanged != null:
return filterChanged(_that);case OrdersFiltersCleared() when filtersCleared != null:
return filtersCleared(_that);case OrdersTrackRequested() when trackRequested != null:
return trackRequested(_that);case OrdersTrackReset() when trackReset != null:
return trackReset(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OrdersFetchRequested value)  fetchRequested,required TResult Function( OrdersSearchQueryChanged value)  searchQueryChanged,required TResult Function( OrdersFilterChanged value)  filterChanged,required TResult Function( OrdersFiltersCleared value)  filtersCleared,required TResult Function( OrdersTrackRequested value)  trackRequested,required TResult Function( OrdersTrackReset value)  trackReset,}){
final _that = this;
switch (_that) {
case OrdersFetchRequested():
return fetchRequested(_that);case OrdersSearchQueryChanged():
return searchQueryChanged(_that);case OrdersFilterChanged():
return filterChanged(_that);case OrdersFiltersCleared():
return filtersCleared(_that);case OrdersTrackRequested():
return trackRequested(_that);case OrdersTrackReset():
return trackReset(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OrdersFetchRequested value)?  fetchRequested,TResult? Function( OrdersSearchQueryChanged value)?  searchQueryChanged,TResult? Function( OrdersFilterChanged value)?  filterChanged,TResult? Function( OrdersFiltersCleared value)?  filtersCleared,TResult? Function( OrdersTrackRequested value)?  trackRequested,TResult? Function( OrdersTrackReset value)?  trackReset,}){
final _that = this;
switch (_that) {
case OrdersFetchRequested() when fetchRequested != null:
return fetchRequested(_that);case OrdersSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case OrdersFilterChanged() when filterChanged != null:
return filterChanged(_that);case OrdersFiltersCleared() when filtersCleared != null:
return filtersCleared(_that);case OrdersTrackRequested() when trackRequested != null:
return trackRequested(_that);case OrdersTrackReset() when trackReset != null:
return trackReset(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  fetchRequested,TResult Function( String query)?  searchQueryChanged,TResult Function( OrderStatusFilter filter)?  filterChanged,TResult Function()?  filtersCleared,TResult Function( String orderNumber,  String? contact)?  trackRequested,TResult Function()?  trackReset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OrdersFetchRequested() when fetchRequested != null:
return fetchRequested();case OrdersSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case OrdersFilterChanged() when filterChanged != null:
return filterChanged(_that.filter);case OrdersFiltersCleared() when filtersCleared != null:
return filtersCleared();case OrdersTrackRequested() when trackRequested != null:
return trackRequested(_that.orderNumber,_that.contact);case OrdersTrackReset() when trackReset != null:
return trackReset();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  fetchRequested,required TResult Function( String query)  searchQueryChanged,required TResult Function( OrderStatusFilter filter)  filterChanged,required TResult Function()  filtersCleared,required TResult Function( String orderNumber,  String? contact)  trackRequested,required TResult Function()  trackReset,}) {final _that = this;
switch (_that) {
case OrdersFetchRequested():
return fetchRequested();case OrdersSearchQueryChanged():
return searchQueryChanged(_that.query);case OrdersFilterChanged():
return filterChanged(_that.filter);case OrdersFiltersCleared():
return filtersCleared();case OrdersTrackRequested():
return trackRequested(_that.orderNumber,_that.contact);case OrdersTrackReset():
return trackReset();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  fetchRequested,TResult? Function( String query)?  searchQueryChanged,TResult? Function( OrderStatusFilter filter)?  filterChanged,TResult? Function()?  filtersCleared,TResult? Function( String orderNumber,  String? contact)?  trackRequested,TResult? Function()?  trackReset,}) {final _that = this;
switch (_that) {
case OrdersFetchRequested() when fetchRequested != null:
return fetchRequested();case OrdersSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case OrdersFilterChanged() when filterChanged != null:
return filterChanged(_that.filter);case OrdersFiltersCleared() when filtersCleared != null:
return filtersCleared();case OrdersTrackRequested() when trackRequested != null:
return trackRequested(_that.orderNumber,_that.contact);case OrdersTrackReset() when trackReset != null:
return trackReset();case _:
  return null;

}
}

}

/// @nodoc


class OrdersFetchRequested implements OrdersEvent {
  const OrdersFetchRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersFetchRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrdersEvent.fetchRequested()';
}


}




/// @nodoc


class OrdersSearchQueryChanged implements OrdersEvent {
  const OrdersSearchQueryChanged(this.query);
  

 final  String query;

/// Create a copy of OrdersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersSearchQueryChangedCopyWith<OrdersSearchQueryChanged> get copyWith => _$OrdersSearchQueryChangedCopyWithImpl<OrdersSearchQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersSearchQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'OrdersEvent.searchQueryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class $OrdersSearchQueryChangedCopyWith<$Res> implements $OrdersEventCopyWith<$Res> {
  factory $OrdersSearchQueryChangedCopyWith(OrdersSearchQueryChanged value, $Res Function(OrdersSearchQueryChanged) _then) = _$OrdersSearchQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$OrdersSearchQueryChangedCopyWithImpl<$Res>
    implements $OrdersSearchQueryChangedCopyWith<$Res> {
  _$OrdersSearchQueryChangedCopyWithImpl(this._self, this._then);

  final OrdersSearchQueryChanged _self;
  final $Res Function(OrdersSearchQueryChanged) _then;

/// Create a copy of OrdersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(OrdersSearchQueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class OrdersFilterChanged implements OrdersEvent {
  const OrdersFilterChanged(this.filter);
  

 final  OrderStatusFilter filter;

/// Create a copy of OrdersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersFilterChangedCopyWith<OrdersFilterChanged> get copyWith => _$OrdersFilterChangedCopyWithImpl<OrdersFilterChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersFilterChanged&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter);
}

@override
String toString() {
    return 'OrdersEvent.filterChanged(filter: $filter)';
}


}

/// @nodoc
abstract mixin class $OrdersFilterChangedCopyWith<$Res> implements $OrdersEventCopyWith<$Res> {
  factory $OrdersFilterChangedCopyWith(OrdersFilterChanged value, $Res Function(OrdersFilterChanged) _then) = _$OrdersFilterChangedCopyWithImpl;
@useResult
$Res call({
 OrderStatusFilter filter
});




}
/// @nodoc
class _$OrdersFilterChangedCopyWithImpl<$Res>
    implements $OrdersFilterChangedCopyWith<$Res> {
  _$OrdersFilterChangedCopyWithImpl(this._self, this._then);

  final OrdersFilterChanged _self;
  final $Res Function(OrdersFilterChanged) _then;

/// Create a copy of OrdersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,}) {
  return _then(OrdersFilterChanged(
null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as OrderStatusFilter,
  ));
}


}

/// @nodoc


class OrdersFiltersCleared implements OrdersEvent {
  const OrdersFiltersCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersFiltersCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrdersEvent.filtersCleared()';
}


}




/// @nodoc


class OrdersTrackRequested implements OrdersEvent {
  const OrdersTrackRequested({required this.orderNumber, this.contact});
  

 final  String orderNumber;
 final  String? contact;

/// Create a copy of OrdersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersTrackRequestedCopyWith<OrdersTrackRequested> get copyWith => _$OrdersTrackRequestedCopyWithImpl<OrdersTrackRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersTrackRequested&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.contact, contact) || other.contact == contact));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderNumber,contact);
}

@override
String toString() {
    return 'OrdersEvent.trackRequested(orderNumber: $orderNumber, contact: $contact)';
}


}

/// @nodoc
abstract mixin class $OrdersTrackRequestedCopyWith<$Res> implements $OrdersEventCopyWith<$Res> {
  factory $OrdersTrackRequestedCopyWith(OrdersTrackRequested value, $Res Function(OrdersTrackRequested) _then) = _$OrdersTrackRequestedCopyWithImpl;
@useResult
$Res call({
 String orderNumber, String? contact
});




}
/// @nodoc
class _$OrdersTrackRequestedCopyWithImpl<$Res>
    implements $OrdersTrackRequestedCopyWith<$Res> {
  _$OrdersTrackRequestedCopyWithImpl(this._self, this._then);

  final OrdersTrackRequested _self;
  final $Res Function(OrdersTrackRequested) _then;

/// Create a copy of OrdersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? orderNumber = null,Object? contact = freezed,}) {
  return _then(OrdersTrackRequested(
orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class OrdersTrackReset implements OrdersEvent {
  const OrdersTrackReset();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersTrackReset);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrdersEvent.trackReset()';
}


}




// dart format on

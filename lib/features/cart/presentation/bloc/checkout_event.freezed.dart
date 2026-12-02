// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkout_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CheckoutEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CheckoutEvent()';
}


}

/// @nodoc
class $CheckoutEventCopyWith<$Res>  {
$CheckoutEventCopyWith(CheckoutEvent _, $Res Function(CheckoutEvent) __);
}


/// Adds pattern-matching-related methods to [CheckoutEvent].
extension CheckoutEventPatterns on CheckoutEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CheckoutInitialized value)?  initialized,TResult Function( CheckoutGovernorateSelected value)?  governorateSelected,TResult Function( CheckoutCouponApplied value)?  couponApplied,TResult Function( CheckoutCouponRemoved value)?  couponRemoved,TResult Function( CheckoutPaymentMethodSelected value)?  paymentMethodSelected,TResult Function( CheckoutSubmitted value)?  submitted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CheckoutInitialized() when initialized != null:
return initialized(_that);case CheckoutGovernorateSelected() when governorateSelected != null:
return governorateSelected(_that);case CheckoutCouponApplied() when couponApplied != null:
return couponApplied(_that);case CheckoutCouponRemoved() when couponRemoved != null:
return couponRemoved(_that);case CheckoutPaymentMethodSelected() when paymentMethodSelected != null:
return paymentMethodSelected(_that);case CheckoutSubmitted() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CheckoutInitialized value)  initialized,required TResult Function( CheckoutGovernorateSelected value)  governorateSelected,required TResult Function( CheckoutCouponApplied value)  couponApplied,required TResult Function( CheckoutCouponRemoved value)  couponRemoved,required TResult Function( CheckoutPaymentMethodSelected value)  paymentMethodSelected,required TResult Function( CheckoutSubmitted value)  submitted,}){
final _that = this;
switch (_that) {
case CheckoutInitialized():
return initialized(_that);case CheckoutGovernorateSelected():
return governorateSelected(_that);case CheckoutCouponApplied():
return couponApplied(_that);case CheckoutCouponRemoved():
return couponRemoved(_that);case CheckoutPaymentMethodSelected():
return paymentMethodSelected(_that);case CheckoutSubmitted():
return submitted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CheckoutInitialized value)?  initialized,TResult? Function( CheckoutGovernorateSelected value)?  governorateSelected,TResult? Function( CheckoutCouponApplied value)?  couponApplied,TResult? Function( CheckoutCouponRemoved value)?  couponRemoved,TResult? Function( CheckoutPaymentMethodSelected value)?  paymentMethodSelected,TResult? Function( CheckoutSubmitted value)?  submitted,}){
final _that = this;
switch (_that) {
case CheckoutInitialized() when initialized != null:
return initialized(_that);case CheckoutGovernorateSelected() when governorateSelected != null:
return governorateSelected(_that);case CheckoutCouponApplied() when couponApplied != null:
return couponApplied(_that);case CheckoutCouponRemoved() when couponRemoved != null:
return couponRemoved(_that);case CheckoutPaymentMethodSelected() when paymentMethodSelected != null:
return paymentMethodSelected(_that);case CheckoutSubmitted() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int? governorateId)?  initialized,TResult Function( int? governorateId)?  governorateSelected,TResult Function( String code,  List<Map<String, dynamic>>? guestItems,  double? subtotal)?  couponApplied,TResult Function()?  couponRemoved,TResult Function( String methodCode)?  paymentMethodSelected,TResult Function( String userAddress,  String userName,  String userPhone,  String paymentMethod,  int? governorateId,  String? couponCode,  List<Map<String, dynamic>>? items,  String? email,  bool? marketingOptIn)?  submitted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CheckoutInitialized() when initialized != null:
return initialized(_that.governorateId);case CheckoutGovernorateSelected() when governorateSelected != null:
return governorateSelected(_that.governorateId);case CheckoutCouponApplied() when couponApplied != null:
return couponApplied(_that.code,_that.guestItems,_that.subtotal);case CheckoutCouponRemoved() when couponRemoved != null:
return couponRemoved();case CheckoutPaymentMethodSelected() when paymentMethodSelected != null:
return paymentMethodSelected(_that.methodCode);case CheckoutSubmitted() when submitted != null:
return submitted(_that.userAddress,_that.userName,_that.userPhone,_that.paymentMethod,_that.governorateId,_that.couponCode,_that.items,_that.email,_that.marketingOptIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int? governorateId)  initialized,required TResult Function( int? governorateId)  governorateSelected,required TResult Function( String code,  List<Map<String, dynamic>>? guestItems,  double? subtotal)  couponApplied,required TResult Function()  couponRemoved,required TResult Function( String methodCode)  paymentMethodSelected,required TResult Function( String userAddress,  String userName,  String userPhone,  String paymentMethod,  int? governorateId,  String? couponCode,  List<Map<String, dynamic>>? items,  String? email,  bool? marketingOptIn)  submitted,}) {final _that = this;
switch (_that) {
case CheckoutInitialized():
return initialized(_that.governorateId);case CheckoutGovernorateSelected():
return governorateSelected(_that.governorateId);case CheckoutCouponApplied():
return couponApplied(_that.code,_that.guestItems,_that.subtotal);case CheckoutCouponRemoved():
return couponRemoved();case CheckoutPaymentMethodSelected():
return paymentMethodSelected(_that.methodCode);case CheckoutSubmitted():
return submitted(_that.userAddress,_that.userName,_that.userPhone,_that.paymentMethod,_that.governorateId,_that.couponCode,_that.items,_that.email,_that.marketingOptIn);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int? governorateId)?  initialized,TResult? Function( int? governorateId)?  governorateSelected,TResult? Function( String code,  List<Map<String, dynamic>>? guestItems,  double? subtotal)?  couponApplied,TResult? Function()?  couponRemoved,TResult? Function( String methodCode)?  paymentMethodSelected,TResult? Function( String userAddress,  String userName,  String userPhone,  String paymentMethod,  int? governorateId,  String? couponCode,  List<Map<String, dynamic>>? items,  String? email,  bool? marketingOptIn)?  submitted,}) {final _that = this;
switch (_that) {
case CheckoutInitialized() when initialized != null:
return initialized(_that.governorateId);case CheckoutGovernorateSelected() when governorateSelected != null:
return governorateSelected(_that.governorateId);case CheckoutCouponApplied() when couponApplied != null:
return couponApplied(_that.code,_that.guestItems,_that.subtotal);case CheckoutCouponRemoved() when couponRemoved != null:
return couponRemoved();case CheckoutPaymentMethodSelected() when paymentMethodSelected != null:
return paymentMethodSelected(_that.methodCode);case CheckoutSubmitted() when submitted != null:
return submitted(_that.userAddress,_that.userName,_that.userPhone,_that.paymentMethod,_that.governorateId,_that.couponCode,_that.items,_that.email,_that.marketingOptIn);case _:
  return null;

}
}

}

/// @nodoc


class CheckoutInitialized implements CheckoutEvent {
  const CheckoutInitialized({this.governorateId});
  

 final  int? governorateId;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutInitializedCopyWith<CheckoutInitialized> get copyWith => _$CheckoutInitializedCopyWithImpl<CheckoutInitialized>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutInitialized&&(identical(other.governorateId, governorateId) || other.governorateId == governorateId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,governorateId);
}

@override
String toString() {
    return 'CheckoutEvent.initialized(governorateId: $governorateId)';
}


}

/// @nodoc
abstract mixin class $CheckoutInitializedCopyWith<$Res> implements $CheckoutEventCopyWith<$Res> {
  factory $CheckoutInitializedCopyWith(CheckoutInitialized value, $Res Function(CheckoutInitialized) _then) = _$CheckoutInitializedCopyWithImpl;
@useResult
$Res call({
 int? governorateId
});




}
/// @nodoc
class _$CheckoutInitializedCopyWithImpl<$Res>
    implements $CheckoutInitializedCopyWith<$Res> {
  _$CheckoutInitializedCopyWithImpl(this._self, this._then);

  final CheckoutInitialized _self;
  final $Res Function(CheckoutInitialized) _then;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? governorateId = freezed,}) {
  return _then(CheckoutInitialized(
governorateId: freezed == governorateId ? _self.governorateId : governorateId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class CheckoutGovernorateSelected implements CheckoutEvent {
  const CheckoutGovernorateSelected({this.governorateId});
  

 final  int? governorateId;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutGovernorateSelectedCopyWith<CheckoutGovernorateSelected> get copyWith => _$CheckoutGovernorateSelectedCopyWithImpl<CheckoutGovernorateSelected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutGovernorateSelected&&(identical(other.governorateId, governorateId) || other.governorateId == governorateId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,governorateId);
}

@override
String toString() {
    return 'CheckoutEvent.governorateSelected(governorateId: $governorateId)';
}


}

/// @nodoc
abstract mixin class $CheckoutGovernorateSelectedCopyWith<$Res> implements $CheckoutEventCopyWith<$Res> {
  factory $CheckoutGovernorateSelectedCopyWith(CheckoutGovernorateSelected value, $Res Function(CheckoutGovernorateSelected) _then) = _$CheckoutGovernorateSelectedCopyWithImpl;
@useResult
$Res call({
 int? governorateId
});




}
/// @nodoc
class _$CheckoutGovernorateSelectedCopyWithImpl<$Res>
    implements $CheckoutGovernorateSelectedCopyWith<$Res> {
  _$CheckoutGovernorateSelectedCopyWithImpl(this._self, this._then);

  final CheckoutGovernorateSelected _self;
  final $Res Function(CheckoutGovernorateSelected) _then;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? governorateId = freezed,}) {
  return _then(CheckoutGovernorateSelected(
governorateId: freezed == governorateId ? _self.governorateId : governorateId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class CheckoutCouponApplied implements CheckoutEvent {
  const CheckoutCouponApplied({required this.code,  List<Map<String, dynamic>>? guestItems, this.subtotal}): _guestItems = guestItems;
  

 final  String code;
 final  List<Map<String, dynamic>>? _guestItems;
 List<Map<String, dynamic>>? get guestItems {
  final value = _guestItems;
  if (value == null) return null;
  if (_guestItems is EqualUnmodifiableListView) return _guestItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  double? subtotal;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutCouponAppliedCopyWith<CheckoutCouponApplied> get copyWith => _$CheckoutCouponAppliedCopyWithImpl<CheckoutCouponApplied>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutCouponApplied&&(identical(other.code, code) || other.code == code)&&const DeepCollectionEquality().equals(other.guestItems, _guestItems)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,const DeepCollectionEquality().hash(_guestItems),subtotal);
}

@override
String toString() {
    return 'CheckoutEvent.couponApplied(code: $code, guestItems: $guestItems, subtotal: $subtotal)';
}


}

/// @nodoc
abstract mixin class $CheckoutCouponAppliedCopyWith<$Res> implements $CheckoutEventCopyWith<$Res> {
  factory $CheckoutCouponAppliedCopyWith(CheckoutCouponApplied value, $Res Function(CheckoutCouponApplied) _then) = _$CheckoutCouponAppliedCopyWithImpl;
@useResult
$Res call({
 String code, List<Map<String, dynamic>>? guestItems, double? subtotal
});




}
/// @nodoc
class _$CheckoutCouponAppliedCopyWithImpl<$Res>
    implements $CheckoutCouponAppliedCopyWith<$Res> {
  _$CheckoutCouponAppliedCopyWithImpl(this._self, this._then);

  final CheckoutCouponApplied _self;
  final $Res Function(CheckoutCouponApplied) _then;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? guestItems = freezed,Object? subtotal = freezed,}) {
  return _then(CheckoutCouponApplied(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,guestItems: freezed == guestItems ? _self._guestItems : guestItems // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,subtotal: freezed == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc


class CheckoutCouponRemoved implements CheckoutEvent {
  const CheckoutCouponRemoved();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutCouponRemoved);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CheckoutEvent.couponRemoved()';
}


}




/// @nodoc


class CheckoutPaymentMethodSelected implements CheckoutEvent {
  const CheckoutPaymentMethodSelected(this.methodCode);
  

 final  String methodCode;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutPaymentMethodSelectedCopyWith<CheckoutPaymentMethodSelected> get copyWith => _$CheckoutPaymentMethodSelectedCopyWithImpl<CheckoutPaymentMethodSelected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutPaymentMethodSelected&&(identical(other.methodCode, methodCode) || other.methodCode == methodCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,methodCode);
}

@override
String toString() {
    return 'CheckoutEvent.paymentMethodSelected(methodCode: $methodCode)';
}


}

/// @nodoc
abstract mixin class $CheckoutPaymentMethodSelectedCopyWith<$Res> implements $CheckoutEventCopyWith<$Res> {
  factory $CheckoutPaymentMethodSelectedCopyWith(CheckoutPaymentMethodSelected value, $Res Function(CheckoutPaymentMethodSelected) _then) = _$CheckoutPaymentMethodSelectedCopyWithImpl;
@useResult
$Res call({
 String methodCode
});




}
/// @nodoc
class _$CheckoutPaymentMethodSelectedCopyWithImpl<$Res>
    implements $CheckoutPaymentMethodSelectedCopyWith<$Res> {
  _$CheckoutPaymentMethodSelectedCopyWithImpl(this._self, this._then);

  final CheckoutPaymentMethodSelected _self;
  final $Res Function(CheckoutPaymentMethodSelected) _then;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? methodCode = null,}) {
  return _then(CheckoutPaymentMethodSelected(
null == methodCode ? _self.methodCode : methodCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CheckoutSubmitted implements CheckoutEvent {
  const CheckoutSubmitted({required this.userAddress, required this.userName, required this.userPhone, required this.paymentMethod, this.governorateId, this.couponCode,  List<Map<String, dynamic>>? items, this.email, this.marketingOptIn}): _items = items;
  

 final  String userAddress;
 final  String userName;
 final  String userPhone;
 final  String paymentMethod;
 final  int? governorateId;
 final  String? couponCode;
 final  List<Map<String, dynamic>>? _items;
 List<Map<String, dynamic>>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  String? email;
 final  bool? marketingOptIn;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutSubmittedCopyWith<CheckoutSubmitted> get copyWith => _$CheckoutSubmittedCopyWithImpl<CheckoutSubmitted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutSubmitted&&(identical(other.userAddress, userAddress) || other.userAddress == userAddress)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.userPhone, userPhone) || other.userPhone == userPhone)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.governorateId, governorateId) || other.governorateId == governorateId)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.email, email) || other.email == email)&&(identical(other.marketingOptIn, marketingOptIn) || other.marketingOptIn == marketingOptIn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userAddress,userName,userPhone,paymentMethod,governorateId,couponCode,const DeepCollectionEquality().hash(_items),email,marketingOptIn);
}

@override
String toString() {
    return 'CheckoutEvent.submitted(userAddress: $userAddress, userName: $userName, userPhone: $userPhone, paymentMethod: $paymentMethod, governorateId: $governorateId, couponCode: $couponCode, items: $items, email: $email, marketingOptIn: $marketingOptIn)';
}


}

/// @nodoc
abstract mixin class $CheckoutSubmittedCopyWith<$Res> implements $CheckoutEventCopyWith<$Res> {
  factory $CheckoutSubmittedCopyWith(CheckoutSubmitted value, $Res Function(CheckoutSubmitted) _then) = _$CheckoutSubmittedCopyWithImpl;
@useResult
$Res call({
 String userAddress, String userName, String userPhone, String paymentMethod, int? governorateId, String? couponCode, List<Map<String, dynamic>>? items, String? email, bool? marketingOptIn
});




}
/// @nodoc
class _$CheckoutSubmittedCopyWithImpl<$Res>
    implements $CheckoutSubmittedCopyWith<$Res> {
  _$CheckoutSubmittedCopyWithImpl(this._self, this._then);

  final CheckoutSubmitted _self;
  final $Res Function(CheckoutSubmitted) _then;

/// Create a copy of CheckoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userAddress = null,Object? userName = null,Object? userPhone = null,Object? paymentMethod = null,Object? governorateId = freezed,Object? couponCode = freezed,Object? items = freezed,Object? email = freezed,Object? marketingOptIn = freezed,}) {
  return _then(CheckoutSubmitted(
userAddress: null == userAddress ? _self.userAddress : userAddress // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,userPhone: null == userPhone ? _self.userPhone : userPhone // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String,governorateId: freezed == governorateId ? _self.governorateId : governorateId // ignore: cast_nullable_to_non_nullable
as int?,couponCode: freezed == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String?,items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,marketingOptIn: freezed == marketingOptIn ? _self.marketingOptIn : marketingOptIn // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on

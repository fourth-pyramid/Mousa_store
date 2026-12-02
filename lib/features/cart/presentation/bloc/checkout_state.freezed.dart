// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkout_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CheckoutState {

 RequestStatus get checkoutStatus; RequestStatus get shippingFeeStatus; RequestStatus get couponStatus; RequestStatus get paymentMethodsStatus; List<ShippingRateModel> get shippingRates; List<PaymentMethodModel> get paymentMethods; ShippingRateModel? get selectedShipping; String? get selectedPaymentMethod; CouponApplyResult? get appliedCoupon; String? get couponErrorMessage; double get taxRate; double get taxAmount; CheckoutResponseModel? get checkoutResult; PayOrderResponseModel? get payOrderResult; String? get message; String? get errorMessage;
/// Create a copy of CheckoutState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutStateCopyWith<CheckoutState> get copyWith => _$CheckoutStateCopyWithImpl<CheckoutState>(this as CheckoutState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckoutState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutState&&(identical(other.checkoutStatus, _this.checkoutStatus) || other.checkoutStatus == _this.checkoutStatus)&&(identical(other.shippingFeeStatus, _this.shippingFeeStatus) || other.shippingFeeStatus == _this.shippingFeeStatus)&&(identical(other.couponStatus, _this.couponStatus) || other.couponStatus == _this.couponStatus)&&(identical(other.paymentMethodsStatus, _this.paymentMethodsStatus) || other.paymentMethodsStatus == _this.paymentMethodsStatus)&&const DeepCollectionEquality().equals(other.shippingRates, _this.shippingRates)&&const DeepCollectionEquality().equals(other.paymentMethods, _this.paymentMethods)&&(identical(other.selectedShipping, _this.selectedShipping) || other.selectedShipping == _this.selectedShipping)&&(identical(other.selectedPaymentMethod, _this.selectedPaymentMethod) || other.selectedPaymentMethod == _this.selectedPaymentMethod)&&(identical(other.appliedCoupon, _this.appliedCoupon) || other.appliedCoupon == _this.appliedCoupon)&&(identical(other.couponErrorMessage, _this.couponErrorMessage) || other.couponErrorMessage == _this.couponErrorMessage)&&(identical(other.taxRate, _this.taxRate) || other.taxRate == _this.taxRate)&&(identical(other.taxAmount, _this.taxAmount) || other.taxAmount == _this.taxAmount)&&(identical(other.checkoutResult, _this.checkoutResult) || other.checkoutResult == _this.checkoutResult)&&(identical(other.payOrderResult, _this.payOrderResult) || other.payOrderResult == _this.payOrderResult)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as CheckoutState;
  return Object.hash(runtimeType,_this.checkoutStatus,_this.shippingFeeStatus,_this.couponStatus,_this.paymentMethodsStatus,const DeepCollectionEquality().hash(_this.shippingRates),const DeepCollectionEquality().hash(_this.paymentMethods),_this.selectedShipping,_this.selectedPaymentMethod,_this.appliedCoupon,_this.couponErrorMessage,_this.taxRate,_this.taxAmount,_this.checkoutResult,_this.payOrderResult,_this.message,_this.errorMessage);
}

@override
String toString() {
  final _this = this as CheckoutState;
  return 'CheckoutState(checkoutStatus: ${_this.checkoutStatus}, shippingFeeStatus: ${_this.shippingFeeStatus}, couponStatus: ${_this.couponStatus}, paymentMethodsStatus: ${_this.paymentMethodsStatus}, shippingRates: ${_this.shippingRates}, paymentMethods: ${_this.paymentMethods}, selectedShipping: ${_this.selectedShipping}, selectedPaymentMethod: ${_this.selectedPaymentMethod}, appliedCoupon: ${_this.appliedCoupon}, couponErrorMessage: ${_this.couponErrorMessage}, taxRate: ${_this.taxRate}, taxAmount: ${_this.taxAmount}, checkoutResult: ${_this.checkoutResult}, payOrderResult: ${_this.payOrderResult}, message: ${_this.message}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $CheckoutStateCopyWith<$Res>  {
  factory $CheckoutStateCopyWith(CheckoutState value, $Res Function(CheckoutState) _then) = _$CheckoutStateCopyWithImpl;
@useResult
$Res call({
 RequestStatus checkoutStatus, RequestStatus shippingFeeStatus, RequestStatus couponStatus, RequestStatus paymentMethodsStatus, List<ShippingRateModel> shippingRates, List<PaymentMethodModel> paymentMethods, ShippingRateModel? selectedShipping, String? selectedPaymentMethod, CouponApplyResult? appliedCoupon, String? couponErrorMessage, double taxRate, double taxAmount, CheckoutResponseModel? checkoutResult, PayOrderResponseModel? payOrderResult, String? message, String? errorMessage
});




}
/// @nodoc
class _$CheckoutStateCopyWithImpl<$Res>
    implements $CheckoutStateCopyWith<$Res> {
  _$CheckoutStateCopyWithImpl(this._self, this._then);

  final CheckoutState _self;
  final $Res Function(CheckoutState) _then;

/// Create a copy of CheckoutState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? checkoutStatus = null,Object? shippingFeeStatus = null,Object? couponStatus = null,Object? paymentMethodsStatus = null,Object? shippingRates = null,Object? paymentMethods = null,Object? selectedShipping = freezed,Object? selectedPaymentMethod = freezed,Object? appliedCoupon = freezed,Object? couponErrorMessage = freezed,Object? taxRate = null,Object? taxAmount = null,Object? checkoutResult = freezed,Object? payOrderResult = freezed,Object? message = freezed,Object? errorMessage = freezed,}) {
  return _then(CheckoutState(
checkoutStatus: null == checkoutStatus ? _self.checkoutStatus : checkoutStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,shippingFeeStatus: null == shippingFeeStatus ? _self.shippingFeeStatus : shippingFeeStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,couponStatus: null == couponStatus ? _self.couponStatus : couponStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,paymentMethodsStatus: null == paymentMethodsStatus ? _self.paymentMethodsStatus : paymentMethodsStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,shippingRates: null == shippingRates ? _self.shippingRates : shippingRates // ignore: cast_nullable_to_non_nullable
as List<ShippingRateModel>,paymentMethods: null == paymentMethods ? _self.paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethodModel>,selectedShipping: freezed == selectedShipping ? _self.selectedShipping : selectedShipping // ignore: cast_nullable_to_non_nullable
as ShippingRateModel?,selectedPaymentMethod: freezed == selectedPaymentMethod ? _self.selectedPaymentMethod : selectedPaymentMethod // ignore: cast_nullable_to_non_nullable
as String?,appliedCoupon: freezed == appliedCoupon ? _self.appliedCoupon : appliedCoupon // ignore: cast_nullable_to_non_nullable
as CouponApplyResult?,couponErrorMessage: freezed == couponErrorMessage ? _self.couponErrorMessage : couponErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,taxRate: null == taxRate ? _self.taxRate : taxRate // ignore: cast_nullable_to_non_nullable
as double,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as double,checkoutResult: freezed == checkoutResult ? _self.checkoutResult : checkoutResult // ignore: cast_nullable_to_non_nullable
as CheckoutResponseModel?,payOrderResult: freezed == payOrderResult ? _self.payOrderResult : payOrderResult // ignore: cast_nullable_to_non_nullable
as PayOrderResponseModel?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutState].
extension CheckoutStatePatterns on CheckoutState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutState value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutState value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestStatus checkoutStatus,  RequestStatus shippingFeeStatus,  RequestStatus couponStatus,  RequestStatus paymentMethodsStatus,  List<ShippingRateModel> shippingRates,  List<PaymentMethodModel> paymentMethods,  ShippingRateModel? selectedShipping,  String? selectedPaymentMethod,  CouponApplyResult? appliedCoupon,  String? couponErrorMessage,  double taxRate,  double taxAmount,  CheckoutResponseModel? checkoutResult,  PayOrderResponseModel? payOrderResult,  String? message,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutState() when $default != null:
return $default(_that.checkoutStatus,_that.shippingFeeStatus,_that.couponStatus,_that.paymentMethodsStatus,_that.shippingRates,_that.paymentMethods,_that.selectedShipping,_that.selectedPaymentMethod,_that.appliedCoupon,_that.couponErrorMessage,_that.taxRate,_that.taxAmount,_that.checkoutResult,_that.payOrderResult,_that.message,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestStatus checkoutStatus,  RequestStatus shippingFeeStatus,  RequestStatus couponStatus,  RequestStatus paymentMethodsStatus,  List<ShippingRateModel> shippingRates,  List<PaymentMethodModel> paymentMethods,  ShippingRateModel? selectedShipping,  String? selectedPaymentMethod,  CouponApplyResult? appliedCoupon,  String? couponErrorMessage,  double taxRate,  double taxAmount,  CheckoutResponseModel? checkoutResult,  PayOrderResponseModel? payOrderResult,  String? message,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _CheckoutState():
return $default(_that.checkoutStatus,_that.shippingFeeStatus,_that.couponStatus,_that.paymentMethodsStatus,_that.shippingRates,_that.paymentMethods,_that.selectedShipping,_that.selectedPaymentMethod,_that.appliedCoupon,_that.couponErrorMessage,_that.taxRate,_that.taxAmount,_that.checkoutResult,_that.payOrderResult,_that.message,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestStatus checkoutStatus,  RequestStatus shippingFeeStatus,  RequestStatus couponStatus,  RequestStatus paymentMethodsStatus,  List<ShippingRateModel> shippingRates,  List<PaymentMethodModel> paymentMethods,  ShippingRateModel? selectedShipping,  String? selectedPaymentMethod,  CouponApplyResult? appliedCoupon,  String? couponErrorMessage,  double taxRate,  double taxAmount,  CheckoutResponseModel? checkoutResult,  PayOrderResponseModel? payOrderResult,  String? message,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutState() when $default != null:
return $default(_that.checkoutStatus,_that.shippingFeeStatus,_that.couponStatus,_that.paymentMethodsStatus,_that.shippingRates,_that.paymentMethods,_that.selectedShipping,_that.selectedPaymentMethod,_that.appliedCoupon,_that.couponErrorMessage,_that.taxRate,_that.taxAmount,_that.checkoutResult,_that.payOrderResult,_that.message,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _CheckoutState implements CheckoutState {
  const _CheckoutState({this.checkoutStatus = RequestStatus.initial, this.shippingFeeStatus = RequestStatus.initial, this.couponStatus = RequestStatus.initial, this.paymentMethodsStatus = RequestStatus.initial,  List<ShippingRateModel> shippingRates = const [],  List<PaymentMethodModel> paymentMethods = const [], this.selectedShipping, this.selectedPaymentMethod, this.appliedCoupon, this.couponErrorMessage, this.taxRate = 0.0, this.taxAmount = 0.0, this.checkoutResult, this.payOrderResult, this.message, this.errorMessage}): _shippingRates = shippingRates,_paymentMethods = paymentMethods;
  

@override@JsonKey() final  RequestStatus checkoutStatus;
@override@JsonKey() final  RequestStatus shippingFeeStatus;
@override@JsonKey() final  RequestStatus couponStatus;
@override@JsonKey() final  RequestStatus paymentMethodsStatus;
 final  List<ShippingRateModel> _shippingRates;
@override@JsonKey() List<ShippingRateModel> get shippingRates {
  if (_shippingRates is EqualUnmodifiableListView) return _shippingRates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shippingRates);
}

 final  List<PaymentMethodModel> _paymentMethods;
@override@JsonKey() List<PaymentMethodModel> get paymentMethods {
  if (_paymentMethods is EqualUnmodifiableListView) return _paymentMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paymentMethods);
}

@override final  ShippingRateModel? selectedShipping;
@override final  String? selectedPaymentMethod;
@override final  CouponApplyResult? appliedCoupon;
@override final  String? couponErrorMessage;
@override@JsonKey() final  double taxRate;
@override@JsonKey() final  double taxAmount;
@override final  CheckoutResponseModel? checkoutResult;
@override final  PayOrderResponseModel? payOrderResult;
@override final  String? message;
@override final  String? errorMessage;

/// Create a copy of CheckoutState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutStateCopyWith<_CheckoutState> get copyWith => __$CheckoutStateCopyWithImpl<_CheckoutState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutState&&(identical(other.checkoutStatus, checkoutStatus) || other.checkoutStatus == checkoutStatus)&&(identical(other.shippingFeeStatus, shippingFeeStatus) || other.shippingFeeStatus == shippingFeeStatus)&&(identical(other.couponStatus, couponStatus) || other.couponStatus == couponStatus)&&(identical(other.paymentMethodsStatus, paymentMethodsStatus) || other.paymentMethodsStatus == paymentMethodsStatus)&&const DeepCollectionEquality().equals(other.shippingRates, _shippingRates)&&const DeepCollectionEquality().equals(other.paymentMethods, _paymentMethods)&&(identical(other.selectedShipping, selectedShipping) || other.selectedShipping == selectedShipping)&&(identical(other.selectedPaymentMethod, selectedPaymentMethod) || other.selectedPaymentMethod == selectedPaymentMethod)&&(identical(other.appliedCoupon, appliedCoupon) || other.appliedCoupon == appliedCoupon)&&(identical(other.couponErrorMessage, couponErrorMessage) || other.couponErrorMessage == couponErrorMessage)&&(identical(other.taxRate, taxRate) || other.taxRate == taxRate)&&(identical(other.taxAmount, taxAmount) || other.taxAmount == taxAmount)&&(identical(other.checkoutResult, checkoutResult) || other.checkoutResult == checkoutResult)&&(identical(other.payOrderResult, payOrderResult) || other.payOrderResult == payOrderResult)&&(identical(other.message, message) || other.message == message)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,checkoutStatus,shippingFeeStatus,couponStatus,paymentMethodsStatus,const DeepCollectionEquality().hash(_shippingRates),const DeepCollectionEquality().hash(_paymentMethods),selectedShipping,selectedPaymentMethod,appliedCoupon,couponErrorMessage,taxRate,taxAmount,checkoutResult,payOrderResult,message,errorMessage);
}

@override
String toString() {
    return 'CheckoutState(checkoutStatus: $checkoutStatus, shippingFeeStatus: $shippingFeeStatus, couponStatus: $couponStatus, paymentMethodsStatus: $paymentMethodsStatus, shippingRates: $shippingRates, paymentMethods: $paymentMethods, selectedShipping: $selectedShipping, selectedPaymentMethod: $selectedPaymentMethod, appliedCoupon: $appliedCoupon, couponErrorMessage: $couponErrorMessage, taxRate: $taxRate, taxAmount: $taxAmount, checkoutResult: $checkoutResult, payOrderResult: $payOrderResult, message: $message, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$CheckoutStateCopyWith<$Res> implements $CheckoutStateCopyWith<$Res> {
  factory _$CheckoutStateCopyWith(_CheckoutState value, $Res Function(_CheckoutState) _then) = __$CheckoutStateCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus checkoutStatus, RequestStatus shippingFeeStatus, RequestStatus couponStatus, RequestStatus paymentMethodsStatus, List<ShippingRateModel> shippingRates, List<PaymentMethodModel> paymentMethods, ShippingRateModel? selectedShipping, String? selectedPaymentMethod, CouponApplyResult? appliedCoupon, String? couponErrorMessage, double taxRate, double taxAmount, CheckoutResponseModel? checkoutResult, PayOrderResponseModel? payOrderResult, String? message, String? errorMessage
});




}
/// @nodoc
class __$CheckoutStateCopyWithImpl<$Res>
    implements _$CheckoutStateCopyWith<$Res> {
  __$CheckoutStateCopyWithImpl(this._self, this._then);

  final _CheckoutState _self;
  final $Res Function(_CheckoutState) _then;

/// Create a copy of CheckoutState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? checkoutStatus = null,Object? shippingFeeStatus = null,Object? couponStatus = null,Object? paymentMethodsStatus = null,Object? shippingRates = null,Object? paymentMethods = null,Object? selectedShipping = freezed,Object? selectedPaymentMethod = freezed,Object? appliedCoupon = freezed,Object? couponErrorMessage = freezed,Object? taxRate = null,Object? taxAmount = null,Object? checkoutResult = freezed,Object? payOrderResult = freezed,Object? message = freezed,Object? errorMessage = freezed,}) {
  return _then(_CheckoutState(
checkoutStatus: null == checkoutStatus ? _self.checkoutStatus : checkoutStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,shippingFeeStatus: null == shippingFeeStatus ? _self.shippingFeeStatus : shippingFeeStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,couponStatus: null == couponStatus ? _self.couponStatus : couponStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,paymentMethodsStatus: null == paymentMethodsStatus ? _self.paymentMethodsStatus : paymentMethodsStatus // ignore: cast_nullable_to_non_nullable
as RequestStatus,shippingRates: null == shippingRates ? _self._shippingRates : shippingRates // ignore: cast_nullable_to_non_nullable
as List<ShippingRateModel>,paymentMethods: null == paymentMethods ? _self._paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethodModel>,selectedShipping: freezed == selectedShipping ? _self.selectedShipping : selectedShipping // ignore: cast_nullable_to_non_nullable
as ShippingRateModel?,selectedPaymentMethod: freezed == selectedPaymentMethod ? _self.selectedPaymentMethod : selectedPaymentMethod // ignore: cast_nullable_to_non_nullable
as String?,appliedCoupon: freezed == appliedCoupon ? _self.appliedCoupon : appliedCoupon // ignore: cast_nullable_to_non_nullable
as CouponApplyResult?,couponErrorMessage: freezed == couponErrorMessage ? _self.couponErrorMessage : couponErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,taxRate: null == taxRate ? _self.taxRate : taxRate // ignore: cast_nullable_to_non_nullable
as double,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as double,checkoutResult: freezed == checkoutResult ? _self.checkoutResult : checkoutResult // ignore: cast_nullable_to_non_nullable
as CheckoutResponseModel?,payOrderResult: freezed == payOrderResult ? _self.payOrderResult : payOrderResult // ignore: cast_nullable_to_non_nullable
as PayOrderResponseModel?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

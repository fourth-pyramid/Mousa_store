import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';

part 'checkout_state.freezed.dart';

@freezed
abstract class CheckoutState with _$CheckoutState {
  const factory CheckoutState({
    @Default(RequestStatus.initial) RequestStatus checkoutStatus,
    @Default(RequestStatus.initial) RequestStatus shippingFeeStatus,
    @Default(RequestStatus.initial) RequestStatus couponStatus,
    @Default(RequestStatus.initial) RequestStatus paymentMethodsStatus,
    @Default([]) List<ShippingRateModel> shippingRates,
    @Default([]) List<PaymentMethodModel> paymentMethods,
    ShippingRateModel? selectedShipping,
    String? selectedPaymentMethod,
    CouponApplyResult? appliedCoupon,
    String? couponErrorMessage,
    @Default(0.0) double taxRate,
    @Default(0.0) double taxAmount,
    CheckoutResponseModel? checkoutResult,
    PayOrderResponseModel? payOrderResult,
    String? message,
    String? errorMessage,
  }) = _CheckoutState;
}

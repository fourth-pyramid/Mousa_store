import 'package:freezed_annotation/freezed_annotation.dart';

part 'checkout_event.freezed.dart';

@freezed
sealed class CheckoutEvent with _$CheckoutEvent {
  const factory CheckoutEvent.initialized({int? governorateId}) =
      CheckoutInitialized;

  const factory CheckoutEvent.governorateSelected({int? governorateId}) =
      CheckoutGovernorateSelected;

  const factory CheckoutEvent.couponApplied({
    required String code,
    List<Map<String, dynamic>>? guestItems,
    double? subtotal,
  }) = CheckoutCouponApplied;

  const factory CheckoutEvent.couponRemoved() = CheckoutCouponRemoved;

  const factory CheckoutEvent.paymentMethodSelected(String methodCode) =
      CheckoutPaymentMethodSelected;

  const factory CheckoutEvent.submitted({
    required String userAddress,
    required String userName,
    required String userPhone,
    required String paymentMethod,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  }) = CheckoutSubmitted;
}

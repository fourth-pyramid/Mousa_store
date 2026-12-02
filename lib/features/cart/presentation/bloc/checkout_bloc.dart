import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';
import 'package:mousa_store/features/cart/domain/usecases/cart_use_cases.dart';
import 'package:mousa_store/features/cart/domain/usecases/checkout_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_event.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_state.dart';

export 'checkout_event.dart';
export 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc({
    required this.checkoutUseCase,
    required this.getShippingFeeUseCase,
    required this.applyCouponUseCase,
    required this.getPaymentMethodsUseCase,
    required this.payOrderUseCase,
    this.getCartUseCase,
  }) : super(const CheckoutState()) {
    on<CheckoutInitialized>(_onInitialized);
    on<CheckoutGovernorateSelected>(_onGovernorateSelected);
    on<CheckoutCouponApplied>(_onCouponApplied);
    on<CheckoutCouponRemoved>(_onCouponRemoved);
    on<CheckoutPaymentMethodSelected>(_onPaymentMethodSelected);
    on<CheckoutSubmitted>(_onCheckoutSubmitted);
  }

  final CheckoutUseCase checkoutUseCase;
  final GetShippingFeeUseCase getShippingFeeUseCase;
  final ApplyCouponUseCase applyCouponUseCase;
  final GetPaymentMethodsUseCase getPaymentMethodsUseCase;
  final PayOrderUseCase payOrderUseCase;
  final GetCartUseCase? getCartUseCase;

  Future<void> _onInitialized(
    CheckoutInitialized event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(
      state.copyWith(
        shippingFeeStatus: RequestStatus.loading,
        paymentMethodsStatus: RequestStatus.loading,
      ),
    );

    try {
      final results = await Future.wait<dynamic>([
        getShippingFeeUseCase(),
        getPaymentMethodsUseCase(),
      ]);
      final rates = results[0] as List<ShippingRateModel>;
      final methods = results[1] as List<PaymentMethodModel>;

      final selectedShipping = _findShipping(rates, event.governorateId);
      final selectedMethod = methods.isNotEmpty ? methods.first.code : 'cash';

      emit(
        state.copyWith(
          shippingFeeStatus: RequestStatus.success,
          paymentMethodsStatus: RequestStatus.success,
          shippingRates: rates,
          selectedShipping: selectedShipping,
          paymentMethods: methods,
          selectedPaymentMethod: selectedMethod,
          taxAmount: selectedShipping?.tax ?? state.taxAmount,
        ),
      );

      if (event.governorateId != null) {
        await _refreshCartTax(event.governorateId!, selectedShipping, emit);
      }
    } on Object catch (e) {
      emit(
        state.copyWith(
          shippingFeeStatus: RequestStatus.failure,
          paymentMethodsStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onGovernorateSelected(
    CheckoutGovernorateSelected event,
    Emitter<CheckoutState> emit,
  ) async {
    var rates = state.shippingRates;
    if (rates.isEmpty) {
      emit(state.copyWith(shippingFeeStatus: RequestStatus.loading));
      try {
        rates = await getShippingFeeUseCase();
      } on Object catch (e) {
        emit(
          state.copyWith(
            shippingFeeStatus: RequestStatus.failure,
            errorMessage: e.toString(),
          ),
        );
        return;
      }
    }

    final selectedShipping = _findShipping(rates, event.governorateId);
    emit(
      state.copyWith(
        shippingFeeStatus: RequestStatus.success,
        shippingRates: rates,
        selectedShipping: selectedShipping,
        taxAmount: selectedShipping?.tax ?? 0.0,
      ),
    );

    if (event.governorateId != null) {
      await _refreshCartTax(event.governorateId!, selectedShipping, emit);
    }
  }

  Future<void> _refreshCartTax(
    int governorateId,
    ShippingRateModel? selectedShipping,
    Emitter<CheckoutState> emit,
  ) async {
    if (CacheHelper.getToken() == null || getCartUseCase == null) return;
    try {
      final cartRes = await getCartUseCase!(governorateId: governorateId);
      final taxRate = cartRes.taxRate ?? cartRes.cart?.taxRate ?? 0.0;
      final taxAmount =
          cartRes.taxAmount ??
          cartRes.cart?.taxAmount ??
          selectedShipping?.tax ??
          0.0;
      emit(state.copyWith(taxRate: taxRate, taxAmount: taxAmount));
    } on Object catch (_) {
      // Keep shipping rate tax fallback if cart tax lookup fails
    }
  }

  ShippingRateModel? _findShipping(
    List<ShippingRateModel> rates,
    int? governorateId,
  ) {
    if (governorateId == null || rates.isEmpty) return null;
    for (final rate in rates) {
      if (rate.governorateId == governorateId) return rate;
    }
    return null;
  }

  Future<void> _onCouponApplied(
    CheckoutCouponApplied event,
    Emitter<CheckoutState> emit,
  ) async {
    final code = event.code.trim();
    if (code.isEmpty) return;

    emit(
      state.copyWith(
        couponStatus: RequestStatus.loading,
        couponErrorMessage: null,
      ),
    );
    try {
      final isLoggedIn = CacheHelper.getToken() != null;
      final result = await applyCouponUseCase(
        code: code,
        items: isLoggedIn ? null : event.guestItems,
        subtotal: isLoggedIn ? null : event.subtotal,
      );
      emit(
        state.copyWith(
          couponStatus: RequestStatus.success,
          appliedCoupon: result,
          couponErrorMessage: null,
        ),
      );
    } on CustomDioError catch (e) {
      emit(
        state.copyWith(
          couponStatus: RequestStatus.failure,
          appliedCoupon: null,
          couponErrorMessage: e.message,
        ),
      );
    } on Object catch (e) {
      emit(
        state.copyWith(
          couponStatus: RequestStatus.failure,
          appliedCoupon: null,
          couponErrorMessage: e.toString().replaceAll('Exception: ', ''),
        ),
      );
    }
  }

  void _onCouponRemoved(
    CheckoutCouponRemoved event,
    Emitter<CheckoutState> emit,
  ) {
    emit(
      state.copyWith(
        couponStatus: RequestStatus.initial,
        appliedCoupon: null,
        couponErrorMessage: null,
      ),
    );
  }

  void _onPaymentMethodSelected(
    CheckoutPaymentMethodSelected event,
    Emitter<CheckoutState> emit,
  ) {
    emit(state.copyWith(selectedPaymentMethod: event.methodCode));
  }

  Future<void> _onCheckoutSubmitted(
    CheckoutSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(
      state.copyWith(checkoutStatus: RequestStatus.loading, errorMessage: null),
    );
    try {
      final checkoutRes = await checkoutUseCase(
        userAddress: event.userAddress,
        userName: event.userName,
        userPhone: event.userPhone,
        governorateId: event.governorateId,
        couponCode: event.couponCode ?? state.appliedCoupon?.code,
        items: event.items,
        email: event.email,
        marketingOptIn: event.marketingOptIn,
      );

      PayOrderResponseModel? payRes;
      if (checkoutRes.orderId > 0) {
        payRes = await payOrderUseCase(
          orderId: checkoutRes.orderId,
          method: event.paymentMethod,
        );
      }

      emit(
        state.copyWith(
          checkoutStatus: RequestStatus.success,
          checkoutResult: checkoutRes,
          payOrderResult: payRes,
          message: checkoutRes.message,
        ),
      );
    } on CustomDioError catch (e) {
      emit(
        state.copyWith(
          checkoutStatus: RequestStatus.failure,
          errorMessage: e.message,
        ),
      );
    } on Object catch (e) {
      emit(
        state.copyWith(
          checkoutStatus: RequestStatus.failure,
          errorMessage: e.toString().replaceAll('Exception: ', ''),
        ),
      );
    }
  }
}

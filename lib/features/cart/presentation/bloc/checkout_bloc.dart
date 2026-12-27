import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/event_transformers.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';
import 'package:mousa_store/features/cart/domain/usecases/cart_use_cases.dart';
import 'package:mousa_store/features/cart/domain/usecases/checkout_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_event.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_state.dart';

export 'checkout_event.dart';
export 'checkout_state.dart';

final class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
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
    on<CheckoutSubmitted>(_onCheckoutSubmitted, transformer: droppable());
  }

  final CheckoutUseCase checkoutUseCase;
  final GetShippingFeeUseCase getShippingFeeUseCase;
  final ApplyCouponUseCase applyCouponUseCase;
  final GetPaymentMethodsUseCase getPaymentMethodsUseCase;
  final PayOrderUseCase payOrderUseCase;
  final GetCartUseCase? getCartUseCase;
  CancelToken? _readCancelToken;

  Future<void> _onInitialized(
    CheckoutInitialized event,
    Emitter<CheckoutState> emit,
  ) async {
    _readCancelToken?.cancel('Cancelled by a newer checkout initialization');
    final cancelToken = CancelToken();
    _readCancelToken = cancelToken;

    emit(
      state.copyWith(
        shippingFeeStatus: RequestStatus.loading,
        paymentMethodsStatus: RequestStatus.loading,
      ),
    );

    final (ratesRes, methodsRes) = await (
      getShippingFeeUseCase(cancelToken: cancelToken),
      getPaymentMethodsUseCase(cancelToken: cancelToken),
    ).wait;
    if (cancelToken.isCancelled || isClosed) return;

    final ratesFailure = ratesRes.fold((f) => f, (_) => null);
    final methodsFailure = methodsRes.fold((f) => f, (_) => null);
    if (ratesFailure != null || methodsFailure != null) {
      emit(
        state.copyWith(
          shippingFeeStatus: RequestStatus.failure,
          paymentMethodsStatus: RequestStatus.failure,
          errorMessage:
              (ratesFailure ?? methodsFailure)!.errorMessage,
        ),
      );
      return;
    }

    final rates = ratesRes.getOrElse((_) => const []);
    final methods = methodsRes.getOrElse((_) => const []);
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
      await _refreshCartTax(
        event.governorateId!,
        selectedShipping,
        emit,
        cancelToken: cancelToken,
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
      final ratesRes = await getShippingFeeUseCase(
        cancelToken: _readCancelToken,
      );
      if (isClosed) return;
      final failed = ratesRes.fold((failure) {
        emit(
          state.copyWith(
            shippingFeeStatus: RequestStatus.failure,
            errorMessage: failure.errorMessage,
          ),
        );
        return true;
      }, (loaded) {
        rates = loaded;
        return false;
      });
      if (failed) return;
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
      await _refreshCartTax(
        event.governorateId!,
        selectedShipping,
        emit,
        cancelToken: _readCancelToken,
      );
    }
  }

  Future<void> _refreshCartTax(
    int governorateId,
    ShippingRateModel? selectedShipping,
    Emitter<CheckoutState> emit, {
    CancelToken? cancelToken,
  }) async {
    if (getCartUseCase == null) return;
    final cartEither = await getCartUseCase!(
      governorateId: governorateId,
      cancelToken: cancelToken,
    );
    if (isClosed) return;
    cartEither.fold((_) {}, (cartRes) {
      final taxRate = cartRes.taxRate ?? cartRes.cart?.taxRate ?? 0.0;
      final taxAmount =
          cartRes.taxAmount ??
          cartRes.cart?.taxAmount ??
          selectedShipping?.tax ??
          0.0;
      emit(state.copyWith(taxRate: taxRate, taxAmount: taxAmount));
    });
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
    final result = await applyCouponUseCase(code: code);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          couponStatus: RequestStatus.failure,
          appliedCoupon: null,
          couponErrorMessage: failure.errorMessage,
        ),
      ),
      (coupon) => emit(
        state.copyWith(
          couponStatus: RequestStatus.success,
          appliedCoupon: coupon,
          couponErrorMessage: null,
        ),
      ),
    );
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
    final checkoutEither = await checkoutUseCase(
      userAddress: event.userAddress,
      userName: event.userName,
      userPhone: event.userPhone,
      governorateId: event.governorateId,
      couponCode: event.couponCode ?? state.appliedCoupon?.code,
      items: event.items,
      email: event.email,
      marketingOptIn: event.marketingOptIn,
    );
    if (isClosed) return;

    await checkoutEither.fold(
      (failure) async {
        emit(
          state.copyWith(
            checkoutStatus: RequestStatus.failure,
            errorMessage: failure.errorMessage,
          ),
        );
      },
      (checkoutRes) async {
        PayOrderResponseModel? payRes;
        if (checkoutRes.orderId > 0) {
          final payEither = await payOrderUseCase(
            orderId: checkoutRes.orderId,
            method: event.paymentMethod,
          );
          if (isClosed) return;
          final payFailed = payEither.fold((failure) {
            emit(
              state.copyWith(
                checkoutStatus: RequestStatus.failure,
                errorMessage: failure.errorMessage,
              ),
            );
            return true;
          }, (r) {
            payRes = r;
            return false;
          });
          if (payFailed) return;
        }

        emit(
          state.copyWith(
            checkoutStatus: RequestStatus.success,
            checkoutResult: checkoutRes,
            payOrderResult: payRes,
            message: checkoutRes.message,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _readCancelToken?.cancel('CheckoutBloc closed');
    return super.close();
  }
}

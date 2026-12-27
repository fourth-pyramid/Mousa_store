import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';
import 'package:mousa_store/features/cart/domain/usecases/cart_use_cases.dart';
import 'package:mousa_store/features/cart/domain/usecases/checkout_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';

class MockGetCartUseCase extends Mock implements GetCartUseCase {}

class MockCheckoutUseCase extends Mock implements CheckoutUseCase {}

class MockGetShippingFeeUseCase extends Mock implements GetShippingFeeUseCase {}

class MockApplyCouponUseCase extends Mock implements ApplyCouponUseCase {}

class MockGetPaymentMethodsUseCase extends Mock
    implements GetPaymentMethodsUseCase {}

class MockPayOrderUseCase extends Mock implements PayOrderUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockCheckoutUseCase mockCheckoutUseCase;
  late MockGetShippingFeeUseCase mockGetShippingFeeUseCase;
  late MockApplyCouponUseCase mockApplyCouponUseCase;
  late MockGetPaymentMethodsUseCase mockGetPaymentMethodsUseCase;
  late MockPayOrderUseCase mockPayOrderUseCase;

  setUp(() {
    mockCheckoutUseCase = MockCheckoutUseCase();
    mockGetShippingFeeUseCase = MockGetShippingFeeUseCase();
    mockApplyCouponUseCase = MockApplyCouponUseCase();
    mockGetPaymentMethodsUseCase = MockGetPaymentMethodsUseCase();
    mockPayOrderUseCase = MockPayOrderUseCase();
  });

  CheckoutBloc createBloc() => CheckoutBloc(
    checkoutUseCase: mockCheckoutUseCase,
    getShippingFeeUseCase: mockGetShippingFeeUseCase,
    applyCouponUseCase: mockApplyCouponUseCase,
    getPaymentMethodsUseCase: mockGetPaymentMethodsUseCase,
    payOrderUseCase: mockPayOrderUseCase,
  );

  group('CheckoutBloc Tests', () {
    test('initial state is default CheckoutState', () async {
      final bloc = createBloc();
      expect(bloc.state.checkoutStatus, equals(RequestStatus.initial));
      await bloc.close();
    });

    blocTest<CheckoutBloc, CheckoutState>(
      'checkout emits [loading, success] with order & payment result',
      build: () {
        when(
          () => mockCheckoutUseCase(
            userAddress: 'Cairo, Egypt',
            userName: 'Mousa',
            userPhone: '+201000000000',
            governorateId: 1,
            couponCode: any(named: 'couponCode'),
            items: any(named: 'items'),
            email: any(named: 'email'),
            marketingOptIn: any(named: 'marketingOptIn'),
          ),
        ).thenAnswer(
          (_) async => const Right(
            CheckoutResponseModel(
              success: true,
              message: 'Order placed successfully',
              orderId: 99,
              orderNumber: 'ORD-99',
            ),
          ),
        );
        when(
          () => mockPayOrderUseCase(orderId: 99, method: 'cash'),
        ).thenAnswer(
          (_) async => const Right(
            PayOrderResponseModel(referenceCode: 'REF-99', provider: 'cash'),
          ),
        );
        return createBloc();
      },
      act: (bloc) => bloc.add(
        const CheckoutSubmitted(
          userAddress: 'Cairo, Egypt',
          userName: 'Mousa',
          userPhone: '+201000000000',
          paymentMethod: 'cash',
          governorateId: 1,
        ),
      ),
      expect: () => [
        const CheckoutState(checkoutStatus: RequestStatus.loading),
        predicate<CheckoutState>(
          (s) =>
              s.checkoutStatus == RequestStatus.success &&
              s.message == 'Order placed successfully' &&
              s.payOrderResult?.referenceCode == 'REF-99',
        ),
      ],
    );

    blocTest<CheckoutBloc, CheckoutState>(
      'governorateSelected emits [loading, success] with selected shipping rate',
      build: () {
        when(
          () => mockGetShippingFeeUseCase(
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Right([
            ShippingRateModel(
              governorateId: 1,
              shipping: 50,
              estimatedDays: '2',
              tax: 10,
            ),
          ]),
        );
        return createBloc();
      },
      act: (bloc) =>
          bloc.add(const CheckoutGovernorateSelected(governorateId: 1)),
      expect: () => [
        const CheckoutState(shippingFeeStatus: RequestStatus.loading),
        predicate<CheckoutState>(
          (s) =>
              s.shippingFeeStatus == RequestStatus.success &&
              s.selectedShipping?.shipping == 50 &&
              s.taxAmount == 10,
        ),
      ],
    );

    blocTest<CheckoutBloc, CheckoutState>(
      'governorateSelected refreshes cart tax even for guests',
      build: () {
        final mockGetCartUseCase = MockGetCartUseCase();
        when(
          () => mockGetShippingFeeUseCase(
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Right([
            ShippingRateModel(
              governorateId: 2,
              shipping: 60,
              estimatedDays: '2-5',
              tax: 10,
            ),
          ]),
        );
        when(
          () => mockGetCartUseCase(
            governorateId: 2,
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Right(
            CartResponse(success: true, taxRate: 14, taxAmount: 28),
          ),
        );
        return CheckoutBloc(
          checkoutUseCase: mockCheckoutUseCase,
          getShippingFeeUseCase: mockGetShippingFeeUseCase,
          applyCouponUseCase: mockApplyCouponUseCase,
          getPaymentMethodsUseCase: mockGetPaymentMethodsUseCase,
          payOrderUseCase: mockPayOrderUseCase,
          getCartUseCase: mockGetCartUseCase,
        );
      },
      act: (bloc) =>
          bloc.add(const CheckoutGovernorateSelected(governorateId: 2)),
      expect: () => [
        const CheckoutState(shippingFeeStatus: RequestStatus.loading),
        predicate<CheckoutState>(
          (s) =>
              s.shippingFeeStatus == RequestStatus.success &&
              s.selectedShipping?.shipping == 60 &&
              s.taxAmount == 10,
        ),
        predicate<CheckoutState>(
          (s) => s.taxRate == 14 && s.taxAmount == 28,
        ),
      ],
    );
  });
}

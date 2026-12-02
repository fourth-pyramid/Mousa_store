import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';
import 'package:mousa_store/features/cart/domain/usecases/checkout_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';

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
          (_) async => const CheckoutResponseModel(
            success: true,
            message: 'Order placed successfully',
            orderId: 99,
            orderNumber: 'ORD-99',
          ),
        );
        when(
          () => mockPayOrderUseCase(orderId: 99, method: 'cash'),
        ).thenAnswer(
          (_) async => const PayOrderResponseModel(
            referenceCode: 'REF-99',
            provider: 'cash',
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
        when(() => mockGetShippingFeeUseCase()).thenAnswer(
          (_) async => const [
            ShippingRateModel(
              governorateId: 1,
              shipping: 50,
              estimatedDays: '2',
              tax: 10,
            ),
          ],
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
  });
}

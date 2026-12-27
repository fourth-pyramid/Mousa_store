import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/domain/usecases/cart_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';

class MockGetCartUseCase extends Mock implements GetCartUseCase {}

class MockAddToCartUseCase extends Mock implements AddToCartUseCase {}

class MockUpdateCartItemUseCase extends Mock implements UpdateCartItemUseCase {}

class MockRemoveFromCartUseCase extends Mock implements RemoveFromCartUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockGetCartUseCase mockGetCartUseCase;
  late MockAddToCartUseCase mockAddToCartUseCase;
  late MockUpdateCartItemUseCase mockUpdateCartItemUseCase;
  late MockRemoveFromCartUseCase mockRemoveFromCartUseCase;

  setUp(() {
    mockGetCartUseCase = MockGetCartUseCase();
    mockAddToCartUseCase = MockAddToCartUseCase();
    mockUpdateCartItemUseCase = MockUpdateCartItemUseCase();
    mockRemoveFromCartUseCase = MockRemoveFromCartUseCase();
  });

  const sampleCartItem = CartItem(
    id: 1,
    name: 'Sports Shoes',
    desc: 'Comfortable running shoes',
    price: '100.0',
    imagePath: 'https://example.com/shoe.png',
    imagesPath: [],
    quantity: 2,
    lineTotal: 200.0,
  );

  const sampleCart = Cart(
    id: 10,
    userId: 5,
    total: 200.0,
    items: [sampleCartItem],
  );

  CartBloc createBloc() => CartBloc(
    getCartUseCase: mockGetCartUseCase,
    addToCartUseCase: mockAddToCartUseCase,
    updateCartItemUseCase: mockUpdateCartItemUseCase,
    removeFromCartUseCase: mockRemoveFromCartUseCase,
  );

  group('CartBloc Tests', () {
    test('initial state is default CartState', () async {
      final bloc = createBloc();
      expect(bloc.state.status, equals(RequestStatus.initial));
      expect(bloc.state.cart, isNull);
      await bloc.close();
    });

    blocTest<CartBloc, CartState>(
      'emits [loading, success] when getCart succeeds with cart data',
      build: () {
        when(
          () => mockGetCartUseCase(
            governorateId: any(named: 'governorateId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async =>
              const Right(CartResponse(success: true, cart: sampleCart)),
        );
        return createBloc();
      },
      act: (bloc) => bloc.add(const CartFetchRequested()),
      expect: () => [
        const CartState(status: RequestStatus.loading),
        const CartState(status: RequestStatus.success, cart: sampleCart),
      ],
    );

    blocTest<CartBloc, CartState>(
      'emits [loading, failure] when getCart returns Failure',
      build: () {
        when(
          () => mockGetCartUseCase(
            governorateId: any(named: 'governorateId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Left(Failure.network('Network error')),
        );
        return createBloc();
      },
      act: (bloc) => bloc.add(const CartFetchRequested()),
      expect: () => [
        const CartState(status: RequestStatus.loading),
        predicate<CartState>(
          (state) =>
              state.status == RequestStatus.failure &&
              (state.errorMessage?.contains('Network error') ?? false),
        ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'emits [actionLoading, atomicCartAndActionSuccess] when addToCart succeeds',
      build: () {
        when(
          () => mockAddToCartUseCase(
            propertyId: any(named: 'propertyId'),
            quantity: any(named: 'quantity'),
          ),
        ).thenAnswer(
          (_) async =>
              const Right(CartResponse(success: true, cart: sampleCart)),
        );
        when(
          () => mockGetCartUseCase(
            governorateId: any(named: 'governorateId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async =>
              const Right(CartResponse(success: true, cart: sampleCart)),
        );
        return createBloc();
      },
      act: (bloc) => bloc.add(const CartItemAdded(propertyId: 1, quantity: 2)),
      expect: () => [
        const CartState(actionStatus: RequestStatus.loading),
        const CartState(
          actionStatus: RequestStatus.success,
          status: RequestStatus.success,
          successType: CartSuccessType.added,
          cart: sampleCart,
        ),
      ],
    );

    test(
      'CartState cartCount sums quantities and resolves product/property membership',
      () {
        const item = CartItem(
          id: 124,
          productId: 100,
          propertyId: 124,
          name: 'Bottle',
          desc: '750ml',
          price: '550',
          imagePath: '',
          imagesPath: [],
          quantity: 2,
        );
        const state = CartState(
          cart: Cart(id: 12, userId: 0, total: 1100, items: [item]),
        );

        expect(state.cartCount, equals(2));
        expect(state.containsProduct(100), isTrue);
        expect(state.quantityForProduct(100), equals(2));
        expect(state.containsProperty(124), isTrue);
        expect(state.quantityForProperty(124), equals(2));
        expect(state.containsProduct(999), isFalse);
      },
    );

    test('CartResponse.fromJson parses live guest cart payload', () {
      final response = CartResponse.fromJson({
        'success': true,
        'tax_rate': 0,
        'tax_amount': 0,
        'cart': {
          'id': 12,
          'user_id': null,
          'total': 412.5,
          'subtotal': 412.5,
          'tax_rate': 0,
          'tax_amount': 0,
          'items': [
            {
              'id': 124,
              'product_id': 100,
              'name': 'نيو بالانس زجاجة مياه',
              'desc': 'desc',
              'stock': 80,
              'quantity': 1,
              'line_total': 412.5,
              'price': '550',
              'image_path': 'https://example.com/img.jpg',
              'attributes': {'اللون': 'أبيض'},
              'offers': [
                {'id': 42, 'disscount_price': 25},
              ],
            },
          ],
        },
      });

      expect(response.success, isTrue);
      expect(response.cart?.items.length, equals(1));
      final item = response.cart!.items.first;
      expect(item.productId, equals(100));
      expect(item.propertyId, equals(124));
      expect(item.quantity, equals(1));
    });
  });
}

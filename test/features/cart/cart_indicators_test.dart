import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/core/widgets/cart_icon_button.dart';
import 'package:mousa_store/core/widgets/quick_add_to_cart_button.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/domain/usecases/cart_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

class _MockGetCartUseCase extends Mock implements GetCartUseCase {}

class _MockAddToCartUseCase extends Mock implements AddToCartUseCase {}

class _MockUpdateCartItemUseCase extends Mock
    implements UpdateCartItemUseCase {}

class _MockRemoveFromCartUseCase extends Mock
    implements RemoveFromCartUseCase {}

void main() {
  late CartBloc cartBloc;
  late _MockGetCartUseCase mockGetCart;

  setUp(() async {
    await getIt.reset();
    mockGetCart = _MockGetCartUseCase();
    cartBloc = CartBloc(
      getCartUseCase: mockGetCart,
      addToCartUseCase: _MockAddToCartUseCase(),
      updateCartItemUseCase: _MockUpdateCartItemUseCase(),
      removeFromCartUseCase: _MockRemoveFromCartUseCase(),
    );
    getIt.registerSingleton<CartBloc>(cartBloc);
  });

  tearDown(() async {
    await cartBloc.close();
    await getIt.reset();
  });

  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('ar'),
    theme: AppThemeFactory().lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets(
    'QuickAddToCartButton shows in-cart quantity badge when product is in cart',
    (tester) async {
      when(
        () => mockGetCart(
          governorateId: any(named: 'governorateId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const Right(
          CartResponse(
            success: true,
            cart: Cart(
              id: 1,
              userId: 0,
              total: 550,
              items: [
                CartItem(
                  id: 124,
                  productId: 100,
                  propertyId: 124,
                  name: 'Bottle',
                  desc: 'desc',
                  price: '550',
                  imagePath: '',
                  imagesPath: [],
                  quantity: 2,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpWidget(wrap(const QuickAddToCartButton(productId: 100)));
      expect(find.text('2'), findsNothing);
      expect(find.byIcon(Icons.add_shopping_cart_rounded), findsOneWidget);

      await tester.runAsync(() async {
        cartBloc.add(const CartFetchRequested());
        await cartBloc.stream.firstWhere(
          (s) => s.status == RequestStatus.success,
        );
      });
      await tester.pump();

      expect(find.text('2'), findsOneWidget);
      expect(find.byIcon(Icons.shopping_bag_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'CartIconButton displays live total quantity badge from CartBloc',
    (tester) async {
      when(
        () => mockGetCart(
          governorateId: any(named: 'governorateId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const Right(
          CartResponse(
            success: true,
            cart: Cart(
              id: 1,
              userId: 0,
              total: 1000,
              items: [
                CartItem(
                  id: 10,
                  productId: 1,
                  propertyId: 10,
                  name: 'Item 1',
                  desc: '',
                  price: '200',
                  imagePath: '',
                  imagesPath: [],
                  quantity: 3,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpWidget(wrap(const CartIconButton()));
      expect(find.text('3'), findsNothing);

      await tester.runAsync(() async {
        cartBloc.add(const CartFetchRequested());
        await cartBloc.stream.firstWhere(
          (s) => s.status == RequestStatus.success,
        );
      });
      await tester.pump();

      expect(find.text('3'), findsOneWidget);
      expect(find.byIcon(Icons.shopping_bag_rounded), findsOneWidget);
    },
  );
}

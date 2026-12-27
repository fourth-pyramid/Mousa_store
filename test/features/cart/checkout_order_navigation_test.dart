import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_router.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/cart/presentation/pages/payment_page.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

Widget _buildRouterApp(GoRouter router) => MaterialApp.router(
  routerConfig: router,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
);

GoRouter _createCheckoutTestRouter(GlobalKey<NavigatorState> key) =>
    createAppRouter(
      navigatorKey: key,
      isFirstOpen: false,
      shellBuilder: (context, state, shell) => Scaffold(body: shell),
      branchBuilders: {
        AppRoutes.home: (_, _) => const Scaffold(body: Text('Home Tab')),
        AppRoutes.favorites: (_, _) =>
            const Scaffold(body: Text('Favorites Tab')),
        AppRoutes.orders: (_, _) => const Scaffold(body: Text('Orders Tab')),
        AppRoutes.profile: (_, _) => const Scaffold(body: Text('Profile Tab')),
      },
      pageBuilders: {
        AppRoutes.checkout: (context, _) => Scaffold(
          body: ElevatedButton(
            onPressed: () {
              context.go(
                AppRoutes.orderConfirmation,
                extra: const OrderConfirmationArgs(
                  orderId: 77,
                  orderNumber: 'ORD-77',
                ),
              );
            },
            child: const Text('Confirm Order'),
          ),
        ),
        'orderDetails': (_, state) => Scaffold(
          appBar: AppBar(title: Text('Order #${state.pathParameters['id']}')),
          body: Text('Tracking Order ${state.pathParameters['id']}'),
        ),
        AppRoutes.auth: (context, state) {
          final args = state.extra as AuthArgs?;
          return Scaffold(
            body: ElevatedButton(
              onPressed: () => context.pop(args?.returnOnSuccess ?? false),
              child: const Text('Complete Login'),
            ),
          );
        },
        AppRoutes.addressForm: (context, _) => Scaffold(
          body: ElevatedButton(
            onPressed: () => context.pop(true),
            child: const Text('Save Address'),
          ),
        ),
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Checkout & OrderConfirmationView GoRouter Navigation', () {
    testWidgets(
      'Back from OrderConfirmationView returns to Home instead of closing app or returning to checkout',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = _createCheckoutTestRouter(key);

        await tester.pumpWidget(_buildRouterApp(router));
        await tester.pumpAndSettle();

        unawaited(router.push(AppRoutes.checkout));
        await tester.pumpAndSettle();
        expect(find.text('Confirm Order'), findsOneWidget);

        await tester.tap(find.text('Confirm Order'));
        await tester.pumpAndSettle();

        expect(find.byType(OrderConfirmationView), findsOneWidget);
        expect(find.text('#ORD-77'), findsOneWidget);
        expect(router.canPop(), isTrue);

        // Press system / AppBar back
        router.pop();
        await tester.pumpAndSettle();

        expect(find.text('Home Tab'), findsOneWidget);
        expect(find.text('Confirm Order'), findsNothing);
      },
    );

    testWidgets(
      'Track Order from OrderConfirmationView opens OrderDetails and Back returns to Home',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = _createCheckoutTestRouter(key);

        await tester.pumpWidget(_buildRouterApp(router));
        await tester.pumpAndSettle();

        router.go(
          AppRoutes.orderConfirmation,
          extra: const OrderConfirmationArgs(
            orderId: 77,
            orderNumber: 'ORD-77',
          ),
        );
        await tester.pumpAndSettle();

        final trackBtn = find.byType(CustomButton);
        await tester.ensureVisible(trackBtn);
        await tester.tap(trackBtn);
        await tester.pumpAndSettle();

        expect(find.text('Tracking Order 77'), findsOneWidget);
        expect(router.canPop(), isTrue);

        router.pop();
        await tester.pumpAndSettle();

        expect(find.text('Home Tab'), findsOneWidget);
      },
    );

    testWidgets(
      'Continue Shopping from OrderConfirmationView returns to Home',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = _createCheckoutTestRouter(key);

        await tester.pumpWidget(_buildRouterApp(router));
        await tester.pumpAndSettle();

        router.go(
          AppRoutes.orderConfirmation,
          extra: const OrderConfirmationArgs(
            orderId: 77,
            orderNumber: 'ORD-77',
          ),
        );
        await tester.pumpAndSettle();

        final continueBtn = find.byType(OutlinedButton);
        await tester.ensureVisible(continueBtn);
        await tester.tap(continueBtn);
        await tester.pumpAndSettle();

        expect(find.text('Home Tab'), findsOneWidget);
      },
    );

    testWidgets(
      'push<bool> preserves return values for Auth(returnOnSuccess) and AddressForm',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = _createCheckoutTestRouter(key);

        await tester.pumpWidget(_buildRouterApp(router));
        await tester.pumpAndSettle();

        final authFuture = router.push<bool>(
          AppRoutes.auth,
          extra: const AuthArgs(returnOnSuccess: true),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Complete Login'));
        await tester.pumpAndSettle();
        expect(await authFuture, isTrue);

        final addressFuture = router.push<bool>(AppRoutes.addressForm);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save Address'));
        await tester.pumpAndSettle();
        expect(await addressFuture, isTrue);
      },
    );
  });
}

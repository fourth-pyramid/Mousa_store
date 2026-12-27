import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_router.dart';
import 'package:mousa_store/core/routing/app_routes.dart';

GoRouter _buildTestRouter({
  required GlobalKey<NavigatorState> navigatorKey,
  bool isFirstOpen = false,
}) => createAppRouter(
  navigatorKey: navigatorKey,
  isFirstOpen: isFirstOpen,
  shellBuilder: (context, state, shell) => Scaffold(
    body: shell,
    bottomNavigationBar: Text('Shell tab ${shell.currentIndex}'),
  ),
  branchBuilders: {
    AppRoutes.home: (_, _) => const Scaffold(body: Text('Home Tab')),
    AppRoutes.favorites: (_, _) => const Scaffold(body: Text('Favorites Tab')),
    AppRoutes.orders: (_, _) => const Scaffold(body: Text('Orders Tab')),
    AppRoutes.profile: (_, _) => const Scaffold(body: Text('Profile Tab')),
  },
  pageBuilders: {
    AppRoutes.onboarding: (_, _) =>
        const Scaffold(body: Text('Onboarding Screen')),
    AppRoutes.auth: (_, state) {
      final args = state.extra as AuthArgs?;
      return Scaffold(
        body: Column(
          children: [
            Text('Auth return=${args?.returnOnSuccess ?? false}'),
            ElevatedButton(
              onPressed: () =>
                  navigatorKey.currentContext?.pop(true),
              child: const Text('Finish Auth'),
            ),
          ],
        ),
      );
    },
    AppRoutes.checkout: (_, _) => const Scaffold(body: Text('Checkout Screen')),
    AppRoutes.orderConfirmation: (_, state) {
      final args = state.extra as OrderConfirmationArgs?;
      return Scaffold(
        body: Text('Confirmation #${args?.orderNumber ?? ''}'),
      );
    },
    'orderDetails': (_, state) =>
        Scaffold(body: Text('Order ${state.pathParameters['id']}')),
    'product': (_, state) =>
        Scaffold(body: Text('Product ${state.pathParameters['id']}')),
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppRouter', () {
    testWidgets('starts on /onboarding when isFirstOpen is true', (
      tester,
    ) async {
      final key = GlobalKey<NavigatorState>();
      final router = _buildTestRouter(navigatorKey: key, isFirstOpen: true);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.text('Onboarding Screen'), findsOneWidget);
    });

    testWidgets('starts on /home when isFirstOpen is false', (tester) async {
      final key = GlobalKey<NavigatorState>();
      final router = _buildTestRouter(navigatorKey: key);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.text('Home Tab'), findsOneWidget);
    });

    testWidgets(
      'order confirmation via go() removes checkout and Back returns to /home',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = _buildTestRouter(navigatorKey: key);

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();

        unawaited(router.push(AppRoutes.checkout));
        await tester.pumpAndSettle();
        expect(find.text('Checkout Screen'), findsOneWidget);

        router.go(
          AppRoutes.orderConfirmation,
          extra: const OrderConfirmationArgs(
            orderId: 42,
            orderNumber: 'ORD-42',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Confirmation #ORD-42'), findsOneWidget);
        expect(router.canPop(), isTrue);

        // Back from OrderConfirmationView must return to /home, NOT checkout!
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Home Tab'), findsOneWidget);
        expect(find.text('Checkout Screen'), findsNothing);
      },
    );

    testWidgets(
      'track order via go(orderDetailsPath) replaces confirmation and Back returns to /home',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = _buildTestRouter(navigatorKey: key);

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();

        router.go(
          AppRoutes.orderConfirmation,
          extra: const OrderConfirmationArgs(orderId: 99, orderNumber: '99'),
        );
        await tester.pumpAndSettle();
        expect(find.text('Confirmation #99'), findsOneWidget);

        router.go(AppRoutes.orderDetailsPath(99));
        await tester.pumpAndSettle();
        expect(find.text('Order 99'), findsOneWidget);
        expect(router.canPop(), isTrue);

        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Home Tab'), findsOneWidget);
      },
    );

    testWidgets('redirects legacy /product/:id and sanitizes invalid IDs to /home', (
      tester,
    ) async {
      final key = GlobalKey<NavigatorState>();
      final router = _buildTestRouter(navigatorKey: key);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      router.go('/product/123');
      await tester.pumpAndSettle();
      expect(find.text('Product 123'), findsOneWidget);
      expect(router.canPop(), isTrue);

      router.go('/product/abc');
      await tester.pumpAndSettle();
      expect(find.text('Home Tab'), findsOneWidget);

      router.go('/unknown-route-xyz');
      await tester.pumpAndSettle();
      expect(find.text('Home Tab'), findsOneWidget);

      router.go('mousastore://product/456');
      await tester.pumpAndSettle();
      expect(find.text('Product 456'), findsOneWidget);
      expect(router.canPop(), isTrue);
    });
  });
}

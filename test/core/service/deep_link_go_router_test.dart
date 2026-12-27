import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_router.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/deep_link_service.dart';
import 'package:mousa_store/features/notification/data/datasources/push_notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(DeepLinkService.instance.dispose);

  group('DeepLinkService & PushNotificationService with GoRouter', () {
    testWidgets(
      'custom scheme and https product deep links open product with /home beneath',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = createAppRouter(
          navigatorKey: key,
          isFirstOpen: false,
          shellBuilder: (context, state, shell) => Scaffold(body: shell),
          branchBuilders: {
            AppRoutes.home: (_, _) => const Scaffold(body: Text('Home Tab')),
            AppRoutes.favorites: (_, _) =>
                const Scaffold(body: Text('Favorites Tab')),
            AppRoutes.orders: (_, _) =>
                const Scaffold(body: Text('Orders Tab')),
            AppRoutes.profile: (_, _) =>
                const Scaffold(body: Text('Profile Tab')),
          },
          pageBuilders: {
            'product': (_, state) =>
                Scaffold(body: Text('Product #${state.pathParameters['id']}')),
            'orderDetails': (_, state) =>
                Scaffold(body: Text('Order #${state.pathParameters['id']}')),
          },
        );

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();

        DeepLinkService.instance.initialize(router);
        await DeepLinkService.instance.handleDeepLink(
          Uri.parse('mousastore://product/55'),
        );
        await tester.pumpAndSettle();
        expect(find.text('Product #55'), findsOneWidget);
        expect(router.canPop(), isTrue);

        // Back returns to /home
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Home Tab'), findsOneWidget);

        // HTTPS link for a different product
        await DeepLinkService.instance.handleDeepLink(
          Uri.parse('https://mousa-store.fourthpyramidagcy.com/product/88'),
        );
        await tester.pumpAndSettle();
        expect(find.text('Product #88'), findsOneWidget);
        expect(router.canPop(), isTrue);

        // Trailing slash and query params
        await DeepLinkService.instance.handleDeepLink(
          Uri.parse(
            'https://mousa-store.fourthpyramidagcy.com/product/99/?utm_source=whatsapp',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Product #99'), findsOneWidget);
        expect(router.canPop(), isTrue);

        // Wrong host should be ignored
        await DeepLinkService.instance.handleDeepLink(
          Uri.parse('https://example.com/product/123'),
        );
        await tester.pumpAndSettle();
        expect(find.text('Product #99'), findsOneWidget);

        // Non-numeric product id should be ignored
        await DeepLinkService.instance.handleDeepLink(
          Uri.parse('https://mousa-store.fourthpyramidagcy.com/product/abc'),
        );
        await tester.pumpAndSettle();
        expect(find.text('Product #99'), findsOneWidget);
      },
    );

    testWidgets(
      'PushNotificationService routes order and product taps keeping /home underneath',
      (tester) async {
        final key = GlobalKey<NavigatorState>();
        final router = createAppRouter(
          navigatorKey: key,
          isFirstOpen: false,
          shellBuilder: (context, state, shell) => Scaffold(body: shell),
          branchBuilders: {
            AppRoutes.home: (_, _) => const Scaffold(body: Text('Home Tab')),
            AppRoutes.favorites: (_, _) =>
                const Scaffold(body: Text('Favorites Tab')),
            AppRoutes.orders: (_, _) =>
                const Scaffold(body: Text('Orders Tab')),
            AppRoutes.profile: (_, _) =>
                const Scaffold(body: Text('Profile Tab')),
          },
          pageBuilders: {
            'product': (_, state) =>
                Scaffold(body: Text('Product #${state.pathParameters['id']}')),
            'orderDetails': (_, state) =>
                Scaffold(body: Text('Order #${state.pathParameters['id']}')),
          },
        );

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();

        PushNotificationService.attachRouter(router);
        PushNotificationService.markNavigatorReady();

        await PushNotificationService.handleNotificationTap({
          'type': 'order_status',
          'order_id': '321',
        });
        await tester.pumpAndSettle();
        expect(find.text('Order #321'), findsOneWidget);
        expect(router.canPop(), isTrue);

        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Home Tab'), findsOneWidget);
      },
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_card.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_status_filter_bar.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

Widget _wrap({
  required Widget child,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
}) {
  final factory = AppThemeFactory();
  return MaterialApp(
    locale: locale,
    theme: factory.lightTheme,
    darkTheme: factory.darkTheme,
    themeMode: themeMode,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('OrderCard widget tests', () {
    testWidgets('renders order number, status pill, progress, and copy button', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          child: OrderCard(
            orderNumber: '#ORD-12345',
            orderDate: '2026-12-24 • 12:00',
            statusLabel: 'Processing',
            statusColor: const Color(0xFF2563EB),
            statusIcon: Icons.inventory_2_rounded,
            stepKey: OrderStepKey.processing,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('#ORD-12345'), findsOneWidget);
      expect(find.text('Processing'), findsOneWidget);
      expect(find.text('2026-12-24 • 12:00'), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);

      await tester.tap(find.text('#ORD-12345'));
      expect(tapped, isTrue);
    });

    testWidgets('renders cleanly in dark mode and Arabic RTL', (tester) async {
      await tester.pumpWidget(
        _wrap(
          locale: const Locale('ar'),
          themeMode: ThemeMode.dark,
          child: const OrderCard(
            orderNumber: 'ORD-999',
            orderDate: '2026-12-25 • 14:30',
            statusLabel: 'مكتمل',
            statusColor: Color(0xFF16A34A),
            statusIcon: Icons.check_circle_outline_rounded,
            stepKey: OrderStepKey.completed,
          ),
        ),
      );

      expect(find.text('#ORD-999'), findsOneWidget);
      expect(find.text('مكتمل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('hides copy button and disables tap when skeleton', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          child: OrderCard(
            orderNumber: 'ORD-000',
            orderDate: '2026-12-24',
            statusLabel: 'Processing',
            statusColor: const Color(0xFF999999),
            statusIcon: Icons.inventory_2_rounded,
            stepKey: OrderStepKey.processing,
            isSkeleton: true,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.byIcon(Icons.copy_rounded), findsNothing);
      await tester.tap(find.text('#ORD-000'));
      expect(tapped, isFalse);
    });
  });

  group('OrderStatusFilterBar widget tests', () {
    testWidgets('displays counts and notifies selected filter', (tester) async {
      OrderStatusFilter? selected;
      await tester.pumpWidget(
        _wrap(
          child: OrderStatusFilterBar(
            selectedFilter: OrderStatusFilter.all,
            totalCount: 5,
            activeCount: 2,
            completedCount: 2,
            cancelledCount: 1,
            onFilterSelected: (f) => selected = f,
          ),
        ),
      );

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      await tester.tap(find.byKey(const Key('orders_filter_active')));
      expect(selected, equals(OrderStatusFilter.active));
    });
  });
}

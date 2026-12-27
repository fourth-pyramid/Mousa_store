import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/service/internet_connection_service.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/presentation/pages/order_details_page.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_status_stepper.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

OrderDetailsData _sampleOrder({
  required String status,
  String? paymentStatus,
  String? paymentMethod,
  double discountAmount = 0,
  String? couponCode,
}) => OrderDetailsData(
  order: OrderDetail(
    orderNumber: 'ORD-20261224132846-DPQJ',
    userName: 'mahmoud magdy',
    userPhone: '+201555798495',
    userAddress: 'الغربية - masbero - 6 october - ma7la',
    status: status,
    totalPrice: '1745',
    createdAt: DateTime(2026, 12, 24),
    shipping: '65',
    discountAmount: discountAmount,
    paymentStatus: paymentStatus,
    paymentMethod: paymentMethod,
    couponCode: couponCode,
  ),
  product: <OrderProduct>[
    OrderProduct(
      productName: 'أديداس شنطة جيم دفل بجيب منفصل للأحذية',
      quantity: 4,
      price: '420.00',
      total: 1680,
      image: '',
      attributes: const <String, dynamic>{
        'اللون': 'أسود',
        'المقاس': 'متوسط (40 لتر)',
      },
    ),
  ],
);

Widget _wrap({
  required Widget child,
  required ThemeData theme,
  Locale locale = const Locale('ar'),
  TextScaler textScaler = TextScaler.noScaling,
}) => MaterialApp(
  theme: theme,
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, widget) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: textScaler),
    child: widget!,
  ),
  home: child,
);

class _MockInternetConnectionService extends Mock
    implements InternetConnectionService {}

void main() {
  group('OrderStatusStepper.resolveSteps', () {
    test('pending marks pending as current and remaining steps as upcoming', () {
      final steps = OrderStatusStepper.resolveSteps(status: 'pending');
      expect(steps.map((s) => s.key), <OrderStepKey>[
        OrderStepKey.pending,
        OrderStepKey.paid,
        OrderStepKey.processing,
        OrderStepKey.completed,
      ]);
      expect(steps[0].visualState, OrderStepVisualState.current);
      expect(steps[0].isCurrent, isTrue);
      expect(steps[1].visualState, OrderStepVisualState.upcoming);
      expect(steps[2].visualState, OrderStepVisualState.upcoming);
      expect(steps[3].visualState, OrderStepVisualState.upcoming);
    });

    test('paid marks pending completed and paid current', () {
      final steps = OrderStatusStepper.resolveSteps(status: 'paid');
      expect(steps[0].visualState, OrderStepVisualState.completed);
      expect(steps[0].isCurrent, isFalse);
      expect(steps[1].visualState, OrderStepVisualState.current);
      expect(steps[1].isCurrent, isTrue);
      expect(steps[2].visualState, OrderStepVisualState.upcoming);
      expect(steps[3].visualState, OrderStepVisualState.upcoming);
    });

    test('processing marks pending and paid completed and processing current', () {
      final steps = OrderStatusStepper.resolveSteps(status: 'processing');
      expect(steps[0].visualState, OrderStepVisualState.completed);
      expect(steps[1].visualState, OrderStepVisualState.completed);
      expect(steps[2].visualState, OrderStepVisualState.current);
      expect(steps[2].isCurrent, isTrue);
      expect(steps[3].visualState, OrderStepVisualState.upcoming);
    });

    test('completed marks all four steps completed with last current', () {
      final steps = OrderStatusStepper.resolveSteps(status: 'completed');
      expect(
        steps.every((s) => s.visualState == OrderStepVisualState.completed),
        isTrue,
      );
      expect(steps[3].isCurrent, isTrue);
    });

    test('cancelled unpaid shows muted pending then cancelled', () {
      final steps = OrderStatusStepper.resolveSteps(status: 'cancelled');
      expect(steps.map((s) => s.key), <OrderStepKey>[
        OrderStepKey.pending,
        OrderStepKey.cancelled,
      ]);
      expect(steps[0].visualState, OrderStepVisualState.completed);
      expect(steps[0].isMutedCompleted, isTrue);
      expect(steps[1].visualState, OrderStepVisualState.cancelled);
      expect(steps[1].isCurrent, isTrue);
    });

    test('cancelled paid shows muted pending, muted paid, then cancelled', () {
      final steps = OrderStatusStepper.resolveSteps(
        status: 'cancelled',
        paymentStatus: 'paid',
      );
      expect(steps.map((s) => s.key), <OrderStepKey>[
        OrderStepKey.pending,
        OrderStepKey.paid,
        OrderStepKey.cancelled,
      ]);
      expect(steps[0].isMutedCompleted, isTrue);
      expect(steps[1].isMutedCompleted, isTrue);
      expect(steps[2].visualState, OrderStepVisualState.cancelled);
    });
  });

  group('OrderStatusStepper widget', () {
    testWidgets('renders Arabic RTL stepper for all normal statuses', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().darkTheme,
          child: const Scaffold(
            body: SingleChildScrollView(
              child: OrderStatusStepper(status: 'paid'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('order_step_pending')), findsOneWidget);
      expect(find.byKey(const Key('order_step_paid')), findsOneWidget);
      expect(find.byKey(const Key('order_step_processing')), findsOneWidget);
      expect(find.byKey(const Key('order_step_completed')), findsOneWidget);

      final pendingTop = tester
          .getTopLeft(find.byKey(const Key('order_step_pending')))
          .dy;
      final paidTop = tester
          .getTopLeft(find.byKey(const Key('order_step_paid')))
          .dy;
      final processingTop = tester
          .getTopLeft(find.byKey(const Key('order_step_processing')))
          .dy;
      final completedTop = tester
          .getTopLeft(find.byKey(const Key('order_step_completed')))
          .dy;
      expect(paidTop, pendingTop);
      expect(processingTop, pendingTop);
      expect(completedTop, pendingTop);

      final pendingDx = tester
          .getCenter(find.byKey(const Key('order_step_pending')))
          .dx;
      final paidDx = tester
          .getCenter(find.byKey(const Key('order_step_paid')))
          .dx;
      expect(pendingDx, greaterThan(paidDx));
    });

    testWidgets('renders English LTR stepper for cancelled status', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().lightTheme,
          locale: const Locale('en'),
          child: const Scaffold(
            body: SingleChildScrollView(
              child: OrderStatusStepper(
                status: 'cancelled',
                paymentStatus: 'paid',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('order_step_pending')), findsOneWidget);
      expect(find.byKey(const Key('order_step_paid')), findsOneWidget);
      expect(find.byKey(const Key('order_step_cancelled')), findsOneWidget);
      expect(find.byKey(const Key('order_step_processing')), findsNothing);
    });
  });

  group('OrderDetailsView', () {
    late _MockInternetConnectionService mockInternet;

    setUp(() async {
      mockInternet = _MockInternetConnectionService();
      when(
        () => mockInternet.connectivityRestoredStream,
      ).thenAnswer((_) => const Stream<void>.empty());
      if (getIt.isRegistered<InternetConnectionService>()) {
        await getIt.unregister<InternetConnectionService>();
      }
      getIt.registerSingleton<InternetConnectionService>(mockInternet);
    });

    tearDown(() async {
      if (getIt.isRegistered<InternetConnectionService>()) {
        await getIt.unregister<InternetConnectionService>();
      }
    });

    testWidgets('renders cleanly in Arabic RTL dark mode at 375x812', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().darkTheme,
          child: OrderDetailsView(
            initialOrderDetails: _sampleOrder(status: 'paid'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(OrderStatusStepper), findsOneWidget);

      final copySize = tester.getSize(
        find.byKey(const Key('copy_order_number_button')),
      );
      expect(copySize.width, greaterThanOrEqualTo(48));
      expect(copySize.height, greaterThanOrEqualTo(48));
    });

    testWidgets('renders cleanly in English LTR light mode at 375x812', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().lightTheme,
          locale: const Locale('en'),
          child: OrderDetailsView(
            initialOrderDetails: _sampleOrder(
              status: 'processing',
              paymentStatus: 'paid',
              paymentMethod: 'Card',
              discountAmount: 50,
              couponCode: 'SAVE50',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('order_step_pending')), findsOneWidget);
      expect(find.byKey(const Key('order_step_paid')), findsOneWidget);
      expect(find.byKey(const Key('order_step_processing')), findsOneWidget);
      expect(find.byKey(const Key('order_step_completed')), findsOneWidget);
      expect(find.text('SAVE50'), findsOneWidget);
      expect(find.text('Card'), findsOneWidget);
    });

    testWidgets('renders cleanly with 1.3x text scale at 375x812', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().darkTheme,
          textScaler: const TextScaler.linear(1.3),
          child: OrderDetailsView(
            initialOrderDetails: _sampleOrder(status: 'pending'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

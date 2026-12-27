import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/data/models/order_model.dart';
import 'package:mousa_store/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_event.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_state.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';

class MockGetOrdersUseCase extends Mock implements GetOrdersUseCase {}

class MockTrackOrderUseCase extends Mock implements TrackOrderUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockGetOrdersUseCase mockGetOrdersUseCase;

  setUp(() {
    mockGetOrdersUseCase = MockGetOrdersUseCase();
  });

  final completedOrder = OrderModel(
    id: 100,
    orderNumber: 'ORD-100',
    status: 'completed',
    createdAt: DateTime.parse('2026-08-18'),
  );
  final processingOrder = OrderModel(
    id: 101,
    orderNumber: 'ORD-101',
    status: 'processing',
    createdAt: DateTime.parse('2026-08-20'),
  );
  final cancelledOrder = OrderModel(
    id: 102,
    orderNumber: 'ORD-102',
    status: 'cancelled',
    createdAt: DateTime.parse('2026-08-19'),
  );

  group('OrdersBloc Tests', () {
    test('initial state is default OrdersState', () async {
      final bloc = OrdersBloc(getOrdersUseCase: mockGetOrdersUseCase);
      expect(bloc.state.status, equals(OrdersStatus.initial));
      await bloc.close();
    });

    blocTest<OrdersBloc, OrdersState>(
      'OrdersFetchRequested sorts newest-first and computes filter counts',
      build: () {
        when(
          () => mockGetOrdersUseCase(cancelToken: any(named: 'cancelToken')),
        ).thenAnswer(
          (_) async => Right([completedOrder, processingOrder, cancelledOrder]),
        );
        return OrdersBloc(getOrdersUseCase: mockGetOrdersUseCase);
      },
      act: (bloc) => bloc.add(const OrdersFetchRequested()),
      expect: () => [
        const OrdersState(status: OrdersStatus.loading),
        OrdersState(
          status: OrdersStatus.success,
          orders: [processingOrder, cancelledOrder, completedOrder],
          totalOrdersCount: 3,
          activeOrdersCount: 1,
          completedOrdersCount: 1,
          cancelledOrdersCount: 1,
        ),
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'OrdersSearchQueryChanged filters cached orders by orderNumber (ignoring leading #)',
      build: () {
        when(
          () => mockGetOrdersUseCase(cancelToken: any(named: 'cancelToken')),
        ).thenAnswer((_) async => Right([completedOrder]));
        return OrdersBloc(getOrdersUseCase: mockGetOrdersUseCase);
      },
      act: (bloc) async {
        bloc.add(const OrdersFetchRequested());
        await Future<void>.delayed(Duration.zero);
        bloc
          ..add(const OrdersSearchQueryChanged('#NON_EXISTENT'))
          ..add(const OrdersSearchQueryChanged('#100'));
      },
      expect: () => [
        const OrdersState(status: OrdersStatus.loading),
        OrdersState(
          status: OrdersStatus.success,
          orders: [completedOrder],
          totalOrdersCount: 1,
          completedOrdersCount: 1,
        ),
        const OrdersState(
          status: OrdersStatus.success,
          searchQuery: '#NON_EXISTENT',
          totalOrdersCount: 1,
          completedOrdersCount: 1,
        ),
        OrdersState(
          status: OrdersStatus.success,
          orders: [completedOrder],
          searchQuery: '#100',
          totalOrdersCount: 1,
          completedOrdersCount: 1,
        ),
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'OrdersFilterChanged and OrdersFiltersCleared combine cleanly with search',
      build: () {
        when(
          () => mockGetOrdersUseCase(cancelToken: any(named: 'cancelToken')),
        ).thenAnswer(
          (_) async => Right([completedOrder, processingOrder, cancelledOrder]),
        );
        return OrdersBloc(getOrdersUseCase: mockGetOrdersUseCase);
      },
      act: (bloc) async {
        bloc.add(const OrdersFetchRequested());
        await Future<void>.delayed(Duration.zero);
        bloc
          ..add(const OrdersFilterChanged(OrderStatusFilter.active))
          ..add(const OrdersSearchQueryChanged('102'))
          ..add(const OrdersFiltersCleared());
      },
      expect: () => [
        const OrdersState(status: OrdersStatus.loading),
        OrdersState(
          status: OrdersStatus.success,
          orders: [processingOrder, cancelledOrder, completedOrder],
          totalOrdersCount: 3,
          activeOrdersCount: 1,
          completedOrdersCount: 1,
          cancelledOrdersCount: 1,
        ),
        OrdersState(
          status: OrdersStatus.success,
          orders: [processingOrder],
          selectedFilter: OrderStatusFilter.active,
          totalOrdersCount: 3,
          activeOrdersCount: 1,
          completedOrdersCount: 1,
          cancelledOrdersCount: 1,
        ),
        const OrdersState(
          status: OrdersStatus.success,
          searchQuery: '102',
          selectedFilter: OrderStatusFilter.active,
          totalOrdersCount: 3,
          activeOrdersCount: 1,
          completedOrdersCount: 1,
          cancelledOrdersCount: 1,
        ),
        OrdersState(
          status: OrdersStatus.success,
          orders: [processingOrder, cancelledOrder, completedOrder],
          totalOrdersCount: 3,
          activeOrdersCount: 1,
          completedOrdersCount: 1,
          cancelledOrdersCount: 1,
        ),
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'OrdersTrackRequested emits trackRequiresContact when ValidationFailure is returned',
      build: () {
        final mockTrack = MockTrackOrderUseCase();
        when(
          () => mockTrack(orderNumber: '#ORD-55', contact: ''),
        ).thenAnswer(
          (_) async => const Left(Failure.validation('Contact required')),
        );
        return OrdersBloc(
          getOrdersUseCase: mockGetOrdersUseCase,
          trackOrderUseCase: mockTrack,
        );
      },
      act: (bloc) => bloc.add(
        const OrdersTrackRequested(orderNumber: '#ORD-55', contact: ''),
      ),
      expect: () => [
        const OrdersState(trackStatus: OrdersStatus.loading),
        predicate<OrdersState>(
          (s) =>
              s.trackStatus == OrdersStatus.failure &&
              s.trackRequiresContact == true,
        ),
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'OrdersTrackRequested emits success with tracked order details',
      build: () {
        final mockTrack = MockTrackOrderUseCase();
        final details = OrderDetailsData(
          order: OrderDetail(
            orderNumber: 'ORD-55',
            userName: 'Ali',
            userPhone: '+201000000000',
            userAddress: 'Cairo',
            status: 'shipped',
            totalPrice: '500',
            createdAt: DateTime.parse('2026-08-18'),
            shipping: '50',
          ),
          product: const [],
        );
        when(
          () => mockTrack(orderNumber: 'ORD-55', contact: '01000000000'),
        ).thenAnswer((_) async => Right(details));
        return OrdersBloc(
          getOrdersUseCase: mockGetOrdersUseCase,
          trackOrderUseCase: mockTrack,
        );
      },
      act: (bloc) => bloc.add(
        const OrdersTrackRequested(
          orderNumber: 'ORD-55',
          contact: '01000000000',
        ),
      ),
      expect: () => [
        const OrdersState(trackStatus: OrdersStatus.loading),
        predicate<OrdersState>(
          (s) =>
              s.trackStatus == OrdersStatus.success &&
              s.trackedOrder?.order.orderNumber == 'ORD-55',
        ),
      ],
    );

    test('OrderStatusHelper translates all 11 statuses in AR and EN', () {
      const statuses = [
        'pending',
        'paid',
        'unpaid',
        'confirmed',
        'processing',
        'shipped',
        'delivered',
        'completed',
        'cancelled',
        'failed',
        'refunded',
      ];
      for (final status in statuses) {
        final ar = OrderStatusHelper.label(status, isAr: true);
        final en = OrderStatusHelper.label(status, isAr: false);
        expect(ar, isNot(equals(status)));
        expect(en, isNotEmpty);
      }
    });

    test('OrderStatusHelper matchesFilter and completedStepsCount', () {
      expect(
        OrderStatusHelper.matchesFilter('processing', OrderStatusFilter.active),
        isTrue,
      );
      expect(
        OrderStatusHelper.matchesFilter(
          'processing',
          OrderStatusFilter.completed,
        ),
        isFalse,
      );
      expect(
        OrderStatusHelper.matchesFilter(
          'delivered',
          OrderStatusFilter.completed,
        ),
        isTrue,
      );
      expect(
        OrderStatusHelper.matchesFilter(
          'refunded',
          OrderStatusFilter.cancelled,
        ),
        isTrue,
      );
      expect(OrderStatusHelper.completedStepsCount('pending'), equals(1));
      expect(OrderStatusHelper.completedStepsCount('paid'), equals(2));
      expect(OrderStatusHelper.completedStepsCount('shipped'), equals(3));
      expect(OrderStatusHelper.completedStepsCount('completed'), equals(4));
      expect(OrderStatusHelper.completedStepsCount('cancelled'), equals(0));
    });
  });
}

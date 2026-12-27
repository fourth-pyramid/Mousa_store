import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/presentation/bloc/order_details_bloc.dart';
import 'package:mousa_store/features/orders/presentation/bloc/order_details_state.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_header_card.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_price_card.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_product_card.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_shipping_info_card.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_status_stepper.dart';

class OrderDetailsView extends StatefulWidget {
  const OrderDetailsView({
    this.orderId,
    this.initialOrderDetails,
    super.key,
  });

  final int? orderId;
  final OrderDetailsData? initialOrderDetails;

  @override
  State<OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<OrderDetailsView>
    with AutoRefreshOnReconnect<OrderDetailsView> {
  OrderDetailsBloc? _bloc;

  @override
  void onReconnect() {
    if (mounted && _bloc != null && widget.orderId != null) {
      unawaited(_bloc!.getOrderDetails(widget.orderId!));
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialOrderDetails == null && widget.orderId != null) {
      _bloc = getIt<OrderDetailsBloc>();
      unawaited(_bloc!.getOrderDetails(widget.orderId!));
    }
  }

  @override
  void dispose() {
    if (_bloc != null) {
      unawaited(_bloc!.close());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialOrderDetails != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.order_details_text),
          centerTitle: true,
        ),
        body: _OrderDetailsBody(orderDetails: widget.initialOrderDetails!),
      );
    }

    if (_bloc == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.order_details_text),
          centerTitle: true,
        ),
        body: Center(child: Text(context.l10n.cannot_display_order_details)),
      );
    }

    return BlocProvider.value(
      value: _bloc!,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.order_details_text),
          centerTitle: true,
        ),
        body: BlocBuilder<OrderDetailsBloc, OrderDetailsState>(
          builder: (context, state) {
            if (state.status == OrderDetailsStatus.loading) {
              return AppSkeletonizer(
                child: _OrderDetailsBody(
                  orderDetails: _placeholderOrderDetails,
                  isSkeleton: true,
                ),
              );
            } else if (state.status == OrderDetailsStatus.success &&
                state.orderDetails != null) {
              return _OrderDetailsBody(orderDetails: state.orderDetails!);
            } else if (state.status == OrderDetailsStatus.failure) {
              return Center(child: Text(state.errorMessage ?? ''));
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

final OrderDetailsData _placeholderOrderDetails = OrderDetailsData(
  order: OrderDetail(
    orderNumber: 'ORD-20260000000000-XXXX',
    userName: 'Customer Full Name',
    userPhone: '01000000000',
    userAddress: 'Cairo - Nasr City - Street Name',
    status: 'processing',
    totalPrice: '1050',
    createdAt: DateTime(2026, 12, 24),
    shipping: '50',
    paymentStatus: 'paid',
  ),
  product: <OrderProduct>[
    OrderProduct(
      productName: 'Sample Product Name Here',
      quantity: 2,
      price: '250.00',
      total: 500,
      image: '',
      attributes: const <String, dynamic>{'Color': 'Black', 'Size': 'Large'},
    ),
    OrderProduct(
      productName: 'Second Sample Product Item',
      quantity: 1,
      price: '500.00',
      total: 500,
      image: '',
    ),
  ],
);

class _OrderDetailsBody extends StatelessWidget {
  const _OrderDetailsBody({
    required this.orderDetails,
    this.isSkeleton = false,
  });

  final OrderDetailsData orderDetails;
  final bool isSkeleton;

  @override
  Widget build(BuildContext context) {
    final order = orderDetails.order;
    final products = orderDetails.product;
    final computedSubtotal = products.fold<double>(
      0,
      (sum, product) => sum + product.total,
    );
    final totalQuantity = products.fold<int>(
      0,
      (sum, product) => sum + product.quantity,
    );
    final shipping = double.tryParse(order.shipping) ?? 0.0;
    final cleanOrderNumber = order.orderNumber.replaceFirst(RegExp('^#+'), '');

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OrderHeaderCard(
                        order: order,
                        cleanOrderNumber: cleanOrderNumber,
                        totalQuantity: totalQuantity,
                      ),
                      SizedBox(height: context.spacing.md),
                      OrderStatusStepper(
                        status: order.status,
                        paymentStatus: order.paymentStatus,
                      ),
                      SizedBox(height: context.spacing.md),
                      OrderSectionHeader(
                        icon: Icons.shopping_bag_outlined,
                        title: context.l10n.order_items_text,
                        count: products.length,
                      ),
                      SizedBox(height: context.spacing.sm),
                      for (var i = 0; i < products.length; i++) ...[
                        OrderProductCard(
                          product: products[i],
                          isSkeleton: isSkeleton,
                        ),
                        if (i < products.length - 1) const SizedBox(height: 10),
                      ],
                      SizedBox(height: context.spacing.md),
                      OrderShippingInfoCard(order: order),
                      SizedBox(height: context.spacing.md),
                      OrderPriceCard(
                        subtotal: computedSubtotal,
                        shipping: shipping,
                        discount: order.discountAmount,
                        tax: order.taxAmount,
                        couponCode: order.couponCode,
                        apiTotal: double.tryParse(order.totalPrice),
                        localizations: context.l10n,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

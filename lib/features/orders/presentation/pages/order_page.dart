import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_search_field.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/core/widgets/cart_icon_button.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_event.dart';
import 'package:mousa_store/features/orders/presentation/bloc/orders_state.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_card.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_header_card.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_status_filter_bar.dart';

class OrderView extends StatefulWidget {
  static final _dateFormats = <String, DateFormat>{};
  static DateFormat _dateFormat(String locale) => _dateFormats.putIfAbsent(
    locale,
    () => DateFormat('yyyy-MM-dd • HH:mm', locale),
  );

  const OrderView({super.key});

  @override
  State<OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends State<OrderView>
    with AutoRefreshOnReconnect<OrderView> {
  late final OrdersBloc _bloc;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _orderNumberController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final _trackFormKey = GlobalKey<FormState>();

  bool get _isLoggedIn =>
      getIt.isRegistered<AuthService>() && getIt<AuthService>().isLoggedIn;

  @override
  void onReconnect() {
    if (mounted) {
      unawaited(_bloc.getOrders());
    }
  }

  @override
  void initState() {
    super.initState();
    _bloc = getIt<OrdersBloc>();
    unawaited(_bloc.getOrders());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _orderNumberController.dispose();
    _contactController.dispose();
    unawaited(_bloc.close());
    super.dispose();
  }

  void _submitTrack() {
    if (!(_trackFormKey.currentState?.validate() ?? false)) return;
    _bloc.trackOrder(
      orderNumber: _orderNumberController.text.trim(),
      contact: _contactController.text.trim(),
    );
  }

  void _clearAllFilters() {
    _searchController.clear();
    _bloc.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = _isLoggedIn;
    final l10n = context.l10n;
    final localeStr = Localizations.localeOf(context).toString();

    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<OrdersBloc, OrdersState>(
        listenWhen: (prev, curr) => prev.trackStatus != curr.trackStatus,
        listener: (context, state) {
          if (state.trackStatus == OrdersStatus.success &&
              state.trackedOrder != null) {
            final details = state.trackedOrder!;
            _bloc.add(const OrdersTrackReset());
            unawaited(
              context.push(
                AppRoutes.orderDetailsPath(0),
                extra: details,
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              isLoggedIn ? l10n.orders_text : l10n.track_your_order_text,
            ),
            actions: const [CartIconButton()],
          ),
          body: RefreshIndicator(
            color: context.colors.primary,
            onRefresh: () => _bloc.getOrders(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (!isLoggedIn) ...[
                  SliverToBoxAdapter(
                    child: _ResponsiveOrderSection(
                      padding: EdgeInsets.fromLTRB(
                        context.spacing.md,
                        context.spacing.md,
                        context.spacing.md,
                        context.spacing.xs,
                      ),
                      child: _GuestTrackOrderCard(
                        formKey: _trackFormKey,
                        orderNumberController: _orderNumberController,
                        contactController: _contactController,
                        onSubmit: _submitTrack,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _ResponsiveOrderSection(
                      padding: EdgeInsets.fromLTRB(
                        context.spacing.md,
                        context.spacing.md,
                        context.spacing.md,
                        context.spacing.xs,
                      ),
                      child: BlocSelector<OrdersBloc, OrdersState, int>(
                        selector: (state) => state.totalOrdersCount,
                        builder: (context, totalCount) => OrderSectionHeader(
                          icon: Icons.receipt_long_outlined,
                          title: l10n.orders_from_this_device_text,
                          count: totalCount > 0 ? totalCount : null,
                        ),
                      ),
                    ),
                  ),
                ] else
                  SliverToBoxAdapter(
                    child: _ResponsiveOrderSection(
                      padding: EdgeInsets.fromLTRB(
                        context.spacing.md,
                        context.spacing.md,
                        context.spacing.md,
                        context.spacing.sm,
                      ),
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchController,
                        builder: (context, _, _) => AppSearchField(
                          controller: _searchController,
                          hint: l10n.search_orders_hint_text,
                          onChanged: _bloc.updateSearchQuery,
                          onClear: () => _bloc.updateSearchQuery(''),
                        ),
                      ),
                    ),
                  ),
                BlocSelector<
                  OrdersBloc,
                  OrdersState,
                  ({
                    int total,
                    int active,
                    int completed,
                    int cancelled,
                    OrderStatusFilter selected,
                  })
                >(
                  selector: (state) => (
                    total: state.totalOrdersCount,
                    active: state.activeOrdersCount,
                    completed: state.completedOrdersCount,
                    cancelled: state.cancelledOrdersCount,
                    selected: state.selectedFilter,
                  ),
                  builder: (context, data) {
                    if (data.total == 0) {
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    }
                    return SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: context.spacing.xxs,
                              bottom: context.spacing.sm,
                            ),
                            child: OrderStatusFilterBar(
                              selectedFilter: data.selected,
                              totalCount: data.total,
                              activeCount: data.active,
                              completedCount: data.completed,
                              cancelledCount: data.cancelled,
                              onFilterSelected: _bloc.updateFilter,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                BlocBuilder<OrdersBloc, OrdersState>(
                  buildWhen: (prev, curr) =>
                      prev.status != curr.status ||
                      prev.orders != curr.orders ||
                      prev.errorMessage != curr.errorMessage ||
                      prev.totalOrdersCount != curr.totalOrdersCount ||
                      prev.searchQuery != curr.searchQuery ||
                      prev.selectedFilter != curr.selectedFilter,
                  builder: (context, state) {
                    if (state.status == OrdersStatus.loading) {
                      return AppSkeletonizerSliver(
                        sliver: SliverPadding(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.spacing.md,
                            vertical: context.spacing.xxs,
                          ),
                          sliver: SliverList.separated(
                            itemCount: 4,
                            separatorBuilder: (_, _) =>
                                SizedBox(height: context.spacing.sm),
                            itemBuilder: (context, index) => Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 720),
                                child: OrderCard(
                                  orderNumber: 'ORD-2026000000',
                                  orderDate: '2026-12-24 • 12:00',
                                  statusLabel:
                                      l10n.order_status_processing_text,
                                  statusColor: context.colors.surfaceStrong,
                                  statusIcon: Icons.inventory_2_rounded,
                                  stepKey: OrderStepKey.processing,
                                  isSkeleton: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    if (state.status == OrdersStatus.failure) {
                      return SliverToBoxAdapter(
                        child: _ResponsiveOrderSection(
                          padding: EdgeInsets.all(context.spacing.md),
                          child: AppErrorState(
                            message: state.errorMessage,
                            onRetry: () => unawaited(_bloc.getOrders()),
                          ),
                        ),
                      );
                    }

                    if (state.status == OrdersStatus.success) {
                      if (state.orders.isEmpty) {
                        final hasActiveFilter =
                            state.selectedFilter != OrderStatusFilter.all ||
                            state.searchQuery.trim().isNotEmpty;

                        if (hasActiveFilter && state.totalOrdersCount > 0) {
                          return SliverToBoxAdapter(
                            child: _ResponsiveOrderSection(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.spacing.md,
                                vertical: context.spacing.lg,
                              ),
                              child: AppEmptyState(
                                title: l10n.no_matching_orders_title,
                                description: l10n.no_matching_orders_desc,
                                icon: Icons.search_off_rounded,
                                actionLabel: l10n.clear_all_text,
                                onActionTap: _clearAllFilters,
                              ),
                            ),
                          );
                        }

                        return SliverToBoxAdapter(
                          child: _ResponsiveOrderSection(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.spacing.md,
                              vertical: context.spacing.lg,
                            ),
                            child: AppEmptyState(
                              title: l10n.no_orders_text,
                              description: l10n.orders_empty_desc_text,
                              icon: Icons.receipt_long_outlined,
                              actionLabel: l10n.explore_products_text,
                              onActionTap: () => context.go(AppRoutes.home),
                            ),
                          ),
                        );
                      }

                      final dateFormat = OrderView._dateFormat(localeStr);
                      return SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.spacing.md,
                          vertical: context.spacing.xxs,
                        ),
                        sliver: SliverList.separated(
                          addAutomaticKeepAlives: false,
                          itemCount: state.orders.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(height: context.spacing.sm),
                          itemBuilder: (context, index) {
                            final order = state.orders[index];
                            final stepKey = OrderStatusHelper.resolveStepKey(
                              order.status,
                            );
                            return Center(
                              key: ValueKey(order.id),
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 720),
                                child: OrderCard(
                                  orderNumber: order.orderNumber,
                                  orderDate: dateFormat.format(order.createdAt),
                                  statusLabel: OrderStatusHelper.labelL10n(
                                    order.status,
                                    l10n,
                                  ),
                                  statusColor: OrderStatusHelper.color(
                                    order.status,
                                    context,
                                  ),
                                  statusIcon: OrderStatusHelper.icon(
                                    order.status,
                                  ),
                                  stepKey: stepKey,
                                  onTap: () {
                                    unawaited(
                                      context.push(
                                        AppRoutes.orderDetailsPath(order.id),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }

                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  },
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResponsiveOrderSection extends StatelessWidget {
  const _ResponsiveOrderSection({
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: child,
      ),
    ),
  );
}

class _GuestTrackOrderCard extends StatelessWidget {
  const _GuestTrackOrderCard({
    required this.formKey,
    required this.orderNumberController,
    required this.contactController,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController orderNumberController;
  final TextEditingController contactController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = context.theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: context.radius.mdBorder,
        border: Border.all(color: context.colors.border),
        boxShadow: isDark ? context.shadows.cardDark : context.shadows.subtle,
      ),
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OrderSectionHeader(
                icon: Icons.local_shipping_outlined,
                title: l10n.track_order_any_device_title,
              ),
              SizedBox(height: context.spacing.xxs + 2),
              Text(
                l10n.track_order_any_device_subtitle,
                style: context.typography.bodySmall.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              SizedBox(height: context.spacing.md),
              AppTextField(
                controller: orderNumberController,
                label: l10n.order_number_text,
                hint: '#ORD-12345',
                textDirection: TextDirection.ltr,
                prefixIcon: Icon(
                  Icons.tag_rounded,
                  size: context.sizes.iconMd,
                  color: context.colors.textSecondary,
                ),
                validator: (val) {
                  final cleaned = (val ?? '')
                      .trim()
                      .replaceFirst(RegExp('^#+'), '');
                  if (cleaned.isEmpty) {
                    return l10n.enter_order_number_validation_text;
                  }
                  return null;
                },
              ),
              SizedBox(height: context.spacing.sm),
              AppTextField(
                controller: contactController,
                label: l10n.track_contact_optional_label,
                hint: '010xxxxxxxx / email@example.com',
                textDirection: TextDirection.ltr,
                prefixIcon: Icon(
                  Icons.contact_phone_outlined,
                  size: context.sizes.iconMd,
                  color: context.colors.textSecondary,
                ),
              ),
              BlocBuilder<OrdersBloc, OrdersState>(
                buildWhen: (prev, curr) =>
                    prev.trackStatus != curr.trackStatus ||
                    prev.trackErrorMessage != curr.trackErrorMessage ||
                    prev.trackRequiresContact != curr.trackRequiresContact,
                builder: (context, state) {
                  final isLoading = state.trackStatus == OrdersStatus.loading;
                  final errorText = state.trackRequiresContact
                      ? l10n.track_contact_required_error
                      : state.trackErrorMessage;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.trackStatus == OrdersStatus.failure &&
                          errorText != null &&
                          errorText.isNotEmpty) ...[
                        SizedBox(height: context.spacing.sm),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.error.withValues(alpha: 0.08),
                            borderRadius: context.radius.smBorder,
                            border: Border.all(
                              color:
                                  context.colors.error.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(context.spacing.sm),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ExcludeSemantics(
                                  child: Icon(
                                    Icons.error_outline_rounded,
                                    size: context.sizes.iconMd,
                                    color: context.colors.error,
                                  ),
                                ),
                                SizedBox(width: context.spacing.xs),
                                Expanded(
                                  child: Text(
                                    errorText,
                                    style:
                                        context.typography.bodySmall.copyWith(
                                      color: context.colors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: context.spacing.md),
                      AppButton(
                        text: l10n.track_order_text,
                        variant: AppButtonVariant.accent,
                        isLoading: isLoading,
                        onPressed: isLoading ? null : onSubmit,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

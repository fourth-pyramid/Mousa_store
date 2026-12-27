import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/cart/presentation/widgets/cart_information.dart';
import 'package:mousa_store/features/cart/presentation/widgets/cart_items_list.dart';
import 'package:skeletonizer/skeletonizer.dart';

typedef ProductsCart = CartPage;

class CartPage extends StatefulWidget {
  const CartPage({super.key, this.gnToHome});
  final VoidCallback? gnToHome;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage>
    with AutoRefreshOnReconnect<CartPage> {
  @override
  void onReconnect() {
    context.read<CartBloc>().add(const CartFetchRequested());
  }

  @override
  void initState() {
    super.initState();
    final cartBloc = context.read<CartBloc>();
    if (!cartBloc.hasFreshCart()) {
      cartBloc.add(const CartFetchRequested());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(context.l10n.shopping_cart_text),
        backgroundColor: context.colors.background,
      ),
      body: BlocBuilder<CartBloc, CartState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            (previous.cart?.items.isEmpty ?? true) !=
                (current.cart?.items.isEmpty ?? true) ||
            previous.errorMessage != current.errorMessage,
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.cart == null) {
            return const _CartLoadingSkeleton();
          }

          if (state.status == RequestStatus.failure && state.cart == null) {
            return AppErrorState(
              message:
                  state.errorMessage ?? context.l10n.error_while_loading_text,
              onRetry: () =>
                  context.read<CartBloc>().add(const CartFetchRequested()),
            );
          }

          final cart = state.cart;

          if (cart == null || cart.items.isEmpty) {
            return AppEmptyState(
              title: context.l10n.empty_cart_text,
              description: context.l10n.start_adding_products_text,
              actionLabel: context.l10n.explore_products_text,
              onActionTap: widget.gnToHome,
              icon: Icons.shopping_bag_outlined,
            );
          }

          return Column(
            children: [
              Expanded(
                child: BlocBuilder<CartBloc, CartState>(
                  buildWhen: (previous, current) =>
                      previous.cart?.items != current.cart?.items,
                  builder: (context, state) =>
                      CartItemsList(items: state.cart?.items ?? const []),
                ),
              ),
              BlocSelector<
                CartBloc,
                CartState,
                ({double total, int count, List<CartItem> items})
              >(
                selector: (state) => (
                  total: state.cart?.total ?? 0,
                  count:
                      state.cart?.items.fold<int>(
                        0,
                        (sum, item) => sum + item.quantity,
                      ) ??
                      0,
                  items: state.cart?.items ?? const [],
                ),
                builder: (context, totals) => CartInformation(
                  totalPrice: totals.total,
                  itemCount: totals.count,
                  items: totals.items,
                  gnToHome: widget.gnToHome,
                ),
              ),
            ],
          );
        },
      ),
    );
}

class _CartLoadingSkeleton extends StatelessWidget {
  const _CartLoadingSkeleton();

  @override
  Widget build(BuildContext context) => AppSkeletonizer(
    child: Column(
      children: [
        Expanded(
          child: CustomScrollView(
            physics: const NeverScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                sliver: SliverList.separated(
                  itemCount: 3,
                  separatorBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: context.colors.divider,
                    ),
                  ),
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone(
                          width: 90,
                          height: 96,
                          borderRadius: context.radius.smBorder,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Product Name Placeholder',
                                style: context.typography.titleSmall,
                                maxLines: 2,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Color: Black, Size: Large',
                                style: context.typography.caption,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '420 EGP',
                                    style: context.typography.price,
                                  ),
                                  Bone(
                                    width: 88,
                                    height: 32,
                                    borderRadius: context.radius.smBorder,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            border: Border(top: BorderSide(color: context.colors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtotal', style: context.typography.body),
                      Text('1260 EGP', style: context.typography.price),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Bone(
                    width: double.infinity,
                    height: 48,
                    borderRadius: context.radius.smBorder,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

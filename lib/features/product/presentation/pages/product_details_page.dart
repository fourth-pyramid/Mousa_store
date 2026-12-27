import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/models/offer.dart' as core_offer;
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/core/widgets/cart_icon_button.dart';
import 'package:mousa_store/core/widgets/favorite_button.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/product/data/models/product.dart'
    as core_product;
import 'package:mousa_store/features/product/data/models/product_details_response.dart';
import 'package:mousa_store/features/product/presentation/bloc/product_bloc.dart';
import 'package:mousa_store/features/product/presentation/bloc/product_details_bloc.dart';
import 'package:mousa_store/features/product/presentation/bloc/review_bloc.dart';
import 'package:mousa_store/features/product/presentation/widgets/add_review_section.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_bottom_action_bar.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_details_sections.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_details_skeleton.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_info_section.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_share_helper.dart';

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            getIt<ProductBloc>()
              ..add(ProductFetchRequested(productId: productId)),
      ),
      BlocProvider(create: (context) => getIt<ReviewBloc>()),
      if (getIt.isRegistered<CartBloc>())
        BlocProvider.value(value: getIt<CartBloc>()),
    ],
    child: const ProductDetailsView(),
  );
}

class ProductDetailsView extends StatefulWidget {
  const ProductDetailsView({super.key});

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView>
    with AutoRefreshOnReconnect<ProductDetailsView> {
  @override
  void initState() {
    super.initState();
    final cartBloc = context.read<CartBloc>();
    if (cartBloc.state.status == RequestStatus.initial) {
      cartBloc.add(const CartFetchRequested(silent: true));
    }
  }

  @override
  void onReconnect() {
    if (mounted) {
      context.read<ProductBloc>().add(const ProductRefreshRequested());
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ProductBloc, ProductState>(
    builder: (context, state) {
      if (state.status == ProductStatus.loading) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(
              context.l10n.product_details_text,
              style: context.typography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: const ProductDetailsLoadingSkeleton(),
          bottomNavigationBar: const ProductBottomBarSkeleton(),
        );
      }

      if (state.status == ProductStatus.failure) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(
              context.l10n.product_details_text,
              style: context.typography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: ProductDetailsErrorPlaceholder(
            errorMessage: state.errorMessage,
          ),
        );
      }

      if (state.status == ProductStatus.success &&
          state.product != null &&
          state.product!.data.id != 0) {
        return BlocProvider(
          key: ValueKey('product_details_${state.product!.data.id}'),
          create: (context) => ProductDetailsBloc(product: state.product!.data),
          child: _ProductDetailsSuccessView(product: state.product!.data),
        );
      }

      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            context.l10n.product_details_text,
            style: context.typography.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: ProductDetailsErrorPlaceholder(
          errorMessage:
              state.errorMessage ?? context.l10n.product_load_failed_text,
        ),
      );
    },
  );
}

class _ProductDetailsSuccessView extends StatefulWidget {
  const _ProductDetailsSuccessView({required this.product});

  final ProductDetail product;

  @override
  State<_ProductDetailsSuccessView> createState() =>
      _ProductDetailsSuccessViewState();
}

class _ProductDetailsSuccessViewState
    extends State<_ProductDetailsSuccessView> {
  final FocusNode _pageFocusNode = FocusNode(
    debugLabel: 'product_details_focus',
  );

  ProductDetail get product => widget.product;

  @override
  void dispose() {
    _pageFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<ProductBloc, ProductState>(
    listenWhen: (previous, current) =>
        previous.product?.data != current.product?.data &&
        current.product?.data != null,
    listener: (context, state) {
      if (state.product != null) {
        context.read<ProductDetailsBloc>().add(
          ProductDetailsEvent.productUpdated(state.product!.data),
        );
      }
    },
    child: Focus(
      focusNode: _pageFocusNode,
      autofocus: true,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            context.l10n.product_details_text,
            style: context.typography.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
              buildWhen: (previous, current) =>
                  previous.selectedVariant != current.selectedVariant ||
                  previous.product != current.product,
              builder: (context, detailsState) {
                final variant = detailsState.selectedVariant;
                final price =
                    double.tryParse(variant?.price ?? product.displayPrice) ??
                    0;
                final activeOffer = variant?.offers?.firstOrNull;
                double? discountedPrice;
                if (activeOffer?.disscountPrice != null &&
                    activeOffer!.disscountPrice > 0) {
                  discountedPrice =
                      price - (price * activeOffer.disscountPrice / 100);
                }

                return Row(
                  children: [
                    const CartIconButton(),
                    IconButton(
                      icon: Icon(
                        Icons.share_outlined,
                        color: context.colors.textPrimary,
                      ),
                      onPressed: () {
                        unawaited(
                          ProductShareHelper.shareProduct(
                            context,
                            product: product,
                            selectedVariant: variant,
                            discountedPrice: discountedPrice,
                            displayPrice:
                                variant?.price ?? product.displayPrice,
                            discountPercentage: activeOffer?.disscountPrice
                                .toInt(),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: FavoriteButton(
                        productId: product.id,
                        size: 24,
                        product: core_product.Product(
                          id: product.id,
                          name: product.name,
                          desc: product.desc,
                          price: variant?.price ?? product.displayPrice,
                          imagePath: variant?.imagePath ?? product.displayImage,
                          imagesPath: product.imagesPath,
                          offers: (variant?.offers ?? [])
                              .map(
                                (o) => core_offer.Offer(
                                  id: o.id,
                                  start: o.start,
                                  end: o.end,
                                  productId: o.productId ?? 0,
                                  createdAt: o.createdAt,
                                  updatedAt: o.updatedAt,
                                  discountPrice: o.disscountPrice,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        body: const _ProductDetailsScrollBody(),
        bottomNavigationBar: const _ProductBottomActionWrapper(),
      ),
    ),
  );
}

class _ProductDetailsScrollBody extends StatelessWidget {
  const _ProductDetailsScrollBody();

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(
        child: RepaintBoundary(
          child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
            buildWhen: (previous, current) =>
                previous.product != current.product ||
                previous.selectedVariant != current.selectedVariant,
            builder: (context, detailsState) => ProductInfoSection(
              product: detailsState.product,
              selectedVariant: detailsState.selectedVariant,
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
          buildWhen: (previous, current) => previous.product != current.product,
          builder: (context, detailsState) =>
              ProductDescriptionSection(product: detailsState.product),
        ),
      ),
      const SliverToBoxAdapter(child: ProductAttributesSection()),
      SliverToBoxAdapter(
        child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
          buildWhen: (previous, current) => previous.product != current.product,
          builder: (context, detailsState) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductReviewsHeader(product: detailsState.product),
              ProductReviewsBlock(product: detailsState.product),
              _AddReviewWrapper(productId: detailsState.product.id),
            ],
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 16)),
    ],
  );
}

class _AddReviewWrapper extends StatelessWidget {
  const _AddReviewWrapper({required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) => BlocListener<ReviewBloc, ReviewState>(
    listener: (context, state) {
      if (state.status == ReviewStatus.success) {
        CustomSnackBar.show(context, context.l10n.review_added_text);
        context.read<ProductBloc>().add(
          const ProductRefreshRequested(showLoading: false),
        );
      } else if (state.status == ReviewStatus.failure) {
        CustomSnackBar.show(context, context.l10n.error_occurred_text);
      }
    },
    child: AddReviewSection(productId: productId),
  );
}

class _ProductBottomActionWrapper extends StatelessWidget {
  const _ProductBottomActionWrapper();

  @override
  Widget build(BuildContext context) => BlocListener<CartBloc, CartState>(
    listener: _handleCartState,
    child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, detailsState) => ProductBottomActionBar(
        product: detailsState.product,
        selectedVariant: detailsState.selectedVariant,
        selectedQuantity: detailsState.selectedQuantity,
        onQuantityChanged: (qty) => context.read<ProductDetailsBloc>().add(
          ProductDetailsEvent.quantityChanged(qty),
        ),
      ),
    ),
  );

  void _handleCartState(BuildContext context, CartState cartState) {
    if (cartState.actionStatus == RequestStatus.success) {
      final message = switch (cartState.successType) {
        CartSuccessType.added ||
        CartSuccessType.updated => context.l10n.product_added_to_cart_text,
        CartSuccessType.removed => context.l10n.product_removed_from_cart_text,
        null => '',
      };
      if (message.isNotEmpty) {
        CustomSnackBar.show(context, message);
      }
    } else if (cartState.actionStatus == RequestStatus.failure) {
      CustomSnackBar.show(
        context,
        cartState.errorMessage ?? context.l10n.error_occurred_text,
      );
    }
  }
}

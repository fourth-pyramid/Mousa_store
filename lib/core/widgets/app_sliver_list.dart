import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_list_card.dart';
import 'package:mousa_store/core/widgets/app_shimmer.dart';
import 'package:mousa_store/core/widgets/quick_add_to_cart_button.dart';
import 'package:mousa_store/features/product/data/models/product_summary.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

class AppSliverList<T> extends StatelessWidget {
  const AppSliverList({
    required this.products,
    required this.isLoading,
    required this.isError,
    required this.extractProductSummary,
    this.theme,
    this.favoriteButtonBuilder,
    this.errorMessage,
    this.maxItems = 10,
    this.padding,
    super.key,
  });

  final ThemeData? theme;
  final List<T> products;
  final bool isLoading;
  final bool isError;
  final String? errorMessage;
  final int maxItems;
  final EdgeInsetsGeometry? padding;
  final ProductSummary Function(T) extractProductSummary;
  final Widget Function(T)? favoriteButtonBuilder;

  double _cardWidth(double maxWidth) {
    if (maxWidth >= 1200) return 200;
    if (maxWidth >= 800) return 180;
    return (maxWidth * 0.40).clamp(140.0, 160.0);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final cardWidth = _cardWidth(constraints.maxWidth);

      if (isLoading) {
        return _SliverListSkeleton(cardWidth: cardWidth);
      }

      if (isError) {
        return Center(
          child: Text(
            errorMessage ?? context.l10n.error_text,
            style: context.typography.body,
          ),
        );
      }

      if (products.isEmpty) {
        return Center(
          child: Text(
            context.l10n.no_products_found_text,
            style: context.typography.body,
          ),
        );
      }

      final itemCount = products.length > maxItems ? maxItems : products.length;
      final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.4);
      final listHeight = cardWidth + 16 + (36 * textScale) + 4 + 34 + 16;

      return SizedBox(
        height: listHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          itemCount: itemCount,
          addAutomaticKeepAlives: false,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final product = extractProductSummary(products[index]);

            return SizedBox(
              width: cardWidth,
              child: _SliverProductCardItem(
                width: cardWidth,
                product: product,
                favoriteButton: favoriteButtonBuilder?.call(products[index]),
              ),
            );
          },
        ),
      );
    },
  );
}

class _SliverProductCardItem extends StatelessWidget {
  const _SliverProductCardItem({
    required this.width,
    required this.product,
    this.favoriteButton,
  });

  final double width;
  final ProductSummary product;
  final Widget? favoriteButton;

  @override
  Widget build(BuildContext context) {
    final price = double.tryParse(product.price) ?? 0;
    var finalPrice = price;
    var oldPrice = '';
    int? discount;

    if (product.offers.isNotEmpty) {
      final offer = product.offers.first;
      discount = offer.discountPrice;
      oldPrice = price.toStringAsFixed(0);
      finalPrice = price - (price * discount / 100);
    }

    return AppListCard(
      width: width,
      title: product.name,
      price: finalPrice.toStringAsFixed(0),
      oldPrice: oldPrice,
      description: product.description,
      image: product.imagePath,
      discount: discount,
      favoriteButton: favoriteButton,
      quickAddButton: QuickAddToCartButton(productId: product.id, size: 30),
      priceLabel: AppLocalizations.of(context)!.egp_text,
      discountLabel: AppLocalizations.of(context)!.discount_text,
      onTap: () {
        unawaited(context.push(AppRoutes.productPath(product.id)));
      },
    );
  }
}

class _SliverListSkeleton extends StatelessWidget {
  const _SliverListSkeleton({required this.cardWidth});

  final double cardWidth;

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 3,
        addAutomaticKeepAlives: false,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, _) => SizedBox(
          width: cardWidth,
          child: Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: context.radius.mdBorder,
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.colors.surfaceStrong,
                      borderRadius: context.radius.smBorder,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 14,
                  width: 100,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceStrong,
                    borderRadius: context.radius.xsBorder,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 12,
                  width: 60,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceStrong,
                    borderRadius: context.radius.xsBorder,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

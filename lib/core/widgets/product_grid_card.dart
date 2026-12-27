import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_grid_card.dart';
import 'package:mousa_store/core/widgets/favorite_button.dart';
import 'package:mousa_store/core/widgets/quick_add_to_cart_button.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

class ProductGridCard extends StatelessWidget {
  const ProductGridCard({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final activeOffer = product.offers?.firstOrNull;
    final price = double.tryParse(product.displayPrice) ?? 0;
    double? discountedPrice;
    int? discountPercentage;

    if (activeOffer != null) {
      discountPercentage = activeOffer.discountPrice.toInt();
      discountedPrice = price - (price * discountPercentage / 100);
    }

    return AppGridCard(
      title: product.name,
      image: product.displayImage,
      price: discountedPrice != null
          ? discountedPrice.toStringAsFixed(0)
          : product.displayPrice,
      oldPrice: discountedPrice != null ? product.displayPrice : null,
      discount: discountPercentage,
      discountLabel: context.l10n.discount_text,
      priceLabel: context.l10n.egp_text,
      favoriteButton: FavoriteButton(productId: product.id, product: product),
      quickAddButton: QuickAddToCartButton(productId: product.id),
      onTap: () {
        unawaited(context.push(AppRoutes.productPath(product.id)));
      },
    );
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';
import 'package:mousa_store/features/product/presentation/bloc/product_details_bloc.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_attribute_section.dart';

class QuickAddVariantBottomSheet extends StatefulWidget {
  const QuickAddVariantBottomSheet({required this.product, super.key});

  final ProductDetail product;

  static Future<void> show(
    BuildContext context, {
    required ProductDetail product,
  }) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProductDetailsBloc(product: product)),
        if (getIt.isRegistered<CartBloc>())
          BlocProvider.value(value: getIt<CartBloc>()),
      ],
      child: QuickAddVariantBottomSheet(product: product),
    ),
  );

  @override
  State<QuickAddVariantBottomSheet> createState() =>
      _QuickAddVariantBottomSheetState();
}

class _QuickAddVariantBottomSheetState
    extends State<QuickAddVariantBottomSheet> {
  bool _isAdding = false;

  Future<void> _addSelectedVariant(ProductDetailsState detailsState) async {
    final variant = detailsState.selectedVariant;
    final propertyId = variant?.id ?? widget.product.id;
    final stock = variant?.stock ?? widget.product.displayStock;

    if (stock <= 0) {
      CustomSnackBar.show(
        context,
        context.l10n.currently_out_of_stock_text,
      );
      return;
    }

    setState(() => _isAdding = true);
    context.read<CartBloc>().add(
      CartItemAdded(
        propertyId: propertyId,
        quantity: detailsState.selectedQuantity.clamp(1, stock),
      ),
    );
    final message = context.l10n.product_added_to_cart_text;
    Navigator.of(context).pop();
    CustomSnackBar.show(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, detailsState) {
        final product = detailsState.product;
        final variant = detailsState.selectedVariant;
        final imageUrl = variant?.imagePath.isNotEmpty ?? false
            ? variant!.imagePath
            : product.displayImage;
        final basePrice =
            double.tryParse(variant?.price ?? product.displayPrice) ?? 0.0;
        final discount = variant?.offers?.firstOrNull?.disscountPrice ?? 0.0;
        final finalPrice = discount > 0
            ? basePrice * (1 - discount / 100)
            : basePrice;
        final stock = variant?.stock ?? product.displayStock;

        final entries = (product.properties?.values.entries.toList() ?? [])
          ..sort((a, b) {
            final aKey = a.key.trim().toLowerCase();
            final bKey = b.key.trim().toLowerCase();
            final isAColor = aKey == 'color' || aKey == 'اللون';
            final isBColor = bKey == 'color' || bKey == 'اللون';
            if (isAColor && !isBColor) return -1;
            if (!isAColor && isBColor) return 1;
            return 0;
          });

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppImage(
                      image: imageUrl,
                      width: 82,
                      height: 82,
                      fit: BoxFit.contain,
                      borderRadius: context.radius.mdBorder,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.typography.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              Text(
                                '${finalPrice.toStringAsFixed(finalPrice.truncateToDouble() == finalPrice ? 0 : 2)} ${context.l10n.egp_text}',
                                style: context.typography.titleMedium.copyWith(
                                  color: context.colors.accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (discount > 0)
                                Text(
                                  '${basePrice.toStringAsFixed(basePrice.truncateToDouble() == basePrice ? 0 : 2)} ${context.l10n.egp_text}',
                                  style: context.typography.bodySmall.copyWith(
                                    color: context.colors.textMuted,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (stock > 0
                                              ? context.colors.success
                                              : context.colors.error)
                                          .withValues(alpha: 0.12),
                                  borderRadius: context.radius.xsBorder,
                                ),
                                child: Text(
                                  stock > 0
                                      ? (isAr
                                            ? 'متوفر: $stock'
                                            : 'In stock: $stock')
                                      : (isAr
                                            ? 'غير متوفر حالياً'
                                            : 'Currently out of stock'),
                                  style: context.typography.caption.copyWith(
                                    color: stock > 0
                                        ? context.colors.success
                                        : context.colors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              BlocSelector<CartBloc, CartState, int>(
                                selector: (s) => s.quantityForProperty(
                                    variant?.id ?? product.id,
                                  ),
                                  builder: (context, variantQty) {
                                    if (variantQty <= 0) {
                                      return const SizedBox.shrink();
                                    }
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.colors.success,
                                        borderRadius: context.radius.xsBorder,
                                      ),
                                      child: Text(
                                        isAr
                                            ? 'في السلة: $variantQty'
                                            : 'In cart: $variantQty',
                                        style: context.typography.caption
                                            .copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: context.typography.body.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ProductAttributeSection(
                          values: entry.value,
                          availableValues: detailsState.getAvailableValues(
                            entry.key,
                          ),
                          selectedValue:
                              detailsState.selectedAttributes[entry.key],
                          onValueSelected: (value) =>
                              context.read<ProductDetailsBloc>().add(
                                ProductDetailsEvent.attributeChanged(
                                  key: entry.key,
                                  value: value,
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.quantity_text,
                      style: context.typography.body.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: context.radius.smBorder,
                        border: Border.all(color: context.colors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_rounded, size: 18),
                            onPressed: detailsState.selectedQuantity > 1
                                ? () => context.read<ProductDetailsBloc>().add(
                                    ProductDetailsEvent.quantityChanged(
                                      detailsState.selectedQuantity - 1,
                                    ),
                                  )
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '${detailsState.selectedQuantity}',
                              style: context.typography.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_rounded, size: 18),
                            onPressed: detailsState.selectedQuantity < stock
                                ? () => context.read<ProductDetailsBloc>().add(
                                    ProductDetailsEvent.quantityChanged(
                                      detailsState.selectedQuantity + 1,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                AppButton(
                  text: context.l10n.add_to_cart_text,
                  isLoading: _isAdding,
                  height: 50,
                  onPressed: (_isAdding || stock <= 0)
                      ? null
                      : () => unawaited(_addSelectedVariant(detailsState)),
                ),
                const SizedBox(height: 8),
                AppButton(
                  text: context.l10n.view_all_details_text,
                  variant: AppButtonVariant.ghost,
                  onPressed: () {
                    final router = GoRouter.of(context);
                    Navigator.of(context).pop();
                    unawaited(router.push(AppRoutes.productPath(product.id)));
                  },
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}

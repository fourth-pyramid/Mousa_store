import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/models/offer.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';

class ProductBottomActionBar extends StatelessWidget {
  const ProductBottomActionBar({
    required this.product,
    required this.selectedQuantity,
    required this.onQuantityChanged,
    this.selectedVariant,
    super.key,
  });

  final ProductDetail product;
  final int selectedQuantity;
  final ValueChanged<int> onQuantityChanged;
  final ProductVariant? selectedVariant;

  @override
  Widget build(BuildContext context) {
    const minQty = 1;
    final maxQty = selectedVariant?.stock ?? product.displayStock;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(
          top: BorderSide(color: context.colors.border.withValues(alpha: 0.6)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              // ── Pill Quantity Stepper ──────────────────────────────
              _PillQuantityStepper(
                quantity: selectedQuantity,
                minQty: minQty,
                maxQty: maxQty,
                onChanged: onQuantityChanged,
              ),

              const SizedBox(width: 12),

              // ── Add To Cart Action Button ──────────────────────────
              Expanded(
                child: _AddToCartButton(
                  product: product,
                  selectedVariant: selectedVariant,
                  effectiveQuantity: selectedQuantity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pill Quantity Stepper ─────────────────────────────────────────────────────

class _PillQuantityStepper extends StatelessWidget {
  const _PillQuantityStepper({
    required this.quantity,
    required this.minQty,
    required this.maxQty,
    required this.onChanged,
  });

  final int quantity;
  final int minQty;
  final int maxQty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final canDecrement = quantity > minQty;
    final canIncrement = quantity < maxQty;

    return Container(
      height: context.sizes.buttonHeight,
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: context.radius.smBorder,
        border: Border.all(color: context.colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrement (−)
          _StepperButton(
            icon: Icons.remove_rounded,
            enabled: canDecrement,
            onTap: canDecrement ? () => onChanged(quantity - 1) : null,
          ),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AnimatedSwitcher(
              duration: context.durations.fast,
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Text(
                '$quantity',
                key: ValueKey(quantity),
                style: context.typography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
            ),
          ),

          // Increment (+)
          _StepperButton(
            icon: Icons.add_rounded,
            enabled: canIncrement,
            onTap: canIncrement ? () => onChanged(quantity + 1) : null,
            isHighlighted: true,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.isHighlighted = false,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: context.durations.fast,
      width: 40,
      height: 40,
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: enabled && isHighlighted
            ? context.colors.accent
            : enabled
            ? context.colors.surfaceStrong
            : context.colors.surfaceStrong.withValues(alpha: 0.5),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 18,
        color: enabled && isHighlighted
            ? Colors.white
            : enabled
            ? context.colors.textPrimary
            : context.colors.textMuted,
      ),
    ),
  );
}

// ── Add To Cart Button ────────────────────────────────────────────────────────

class _AddToCartButton extends StatelessWidget {
  const _AddToCartButton({
    required this.product,
    required this.selectedVariant,
    required this.effectiveQuantity,
  });

  final ProductDetail product;
  final ProductVariant? selectedVariant;
  final int effectiveQuantity;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final isLoading = cartState.actionStatus == RequestStatus.loading;
        final targetPropertyId = selectedVariant?.id ?? product.id;
        final variantQty = cartState.quantityForProperty(targetPropertyId);
        final isInCart = variantQty > 0;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey('cart_btn_$isInCart'),
            child: AppButton(
              isLoading: isLoading,
              height: 52,
              icon: Icon(
                isInCart
                    ? Icons.check_circle_rounded
                    : Icons.shopping_bag_outlined,
                color: isInCart
                    ? context.colors.onSuccess
                    : context.colors.onPrimary,
                size: 20,
              ),
              text: isInCart
                  ? (isAr
                        ? 'في السلة ($variantQty) • عرض السلة'
                        : 'In Cart ($variantQty) • View Cart')
                  : context.l10n.add_to_cart_text,
              backgroundColor: isInCart ? context.colors.success : null,
              textColor: isInCart ? context.colors.onSuccess : null,
              onPressed: isInCart
                  ? () {
                      unawaited(context.push(AppRoutes.cartPage));
                    }
                  : () {
                      final guestItem = CartItem(
                        id: targetPropertyId,
                        productId: product.id,
                        propertyId: targetPropertyId,
                        name: product.name,
                        desc: product.desc,
                        price: selectedVariant?.price ?? product.displayPrice,
                        imagePath:
                            selectedVariant?.imagePath ?? product.displayImage,
                        imagesPath:
                            selectedVariant?.imagesPath ?? product.imagesPath,
                        quantity: effectiveQuantity,
                        stock: selectedVariant?.stock ?? product.displayStock,
                        itemAttributes: selectedVariant?.attributes,
                        offers: (selectedVariant?.offers ?? const [])
                            .map(
                              (o) => Offer(
                                id: o.id,
                                productId: o.productId ?? product.id,
                                start: o.start,
                                end: o.end,
                                createdAt: o.createdAt,
                                updatedAt: o.updatedAt,
                                discountPrice: o.disscountPrice,
                              ),
                            )
                            .toList(),
                      );
                      unawaited(
                        context.read<CartBloc>().addToCart(
                          propertyId: targetPropertyId,
                          quantity: effectiveQuantity,
                          guestItem: guestItem,
                        ),
                      );
                    },
            ),
          ),
        );
      },
    );
  }
}

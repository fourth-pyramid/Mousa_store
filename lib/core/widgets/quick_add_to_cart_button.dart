import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/features/cart/domain/usecases/cart_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/product/domain/usecases/product_use_cases.dart';
import 'package:mousa_store/features/product/presentation/widgets/quick_add_variant_bottom_sheet.dart';

/// Per-card quick add-to-cart button with isolated loading state and
/// a live in-cart quantity indicator driven by [CartBloc].
class QuickAddToCartButton extends StatefulWidget {
  const QuickAddToCartButton({
    required this.productId,
    this.size = 34,
    super.key,
  });

  final int productId;
  final double size;

  @override
  State<QuickAddToCartButton> createState() => _QuickAddToCartButtonState();
}

class _QuickAddToCartButtonState extends State<QuickAddToCartButton> {
  bool _isLoading = false;
  int? _optimisticQty;

  Future<void> _onPressed() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    final detailsEither = await getIt<GetProductUseCase>()(
      productId: widget.productId,
    );
    if (!mounted) return;

    final details = detailsEither.fold((failure) {
      setState(() => _isLoading = false);
      CustomSnackBar.show(context, failure.errorMessage);
      return null;
    }, (r) => r);
    if (details == null) return;

    final availableVariants = (details.data.variants ?? const [])
        .where((v) => v.stock > 0)
        .toList();

    if (availableVariants.isEmpty) {
      setState(() => _isLoading = false);
      CustomSnackBar.show(context, context.l10n.currently_out_of_stock_text);
      return;
    }

    if (availableVariants.length == 1) {
      final addEither = await getIt<AddToCartUseCase>()(
        propertyId: availableVariants.first.id,
        quantity: 1,
      );
      if (!mounted) return;
      addEither.fold(
        (failure) {
          setState(() => _isLoading = false);
          CustomSnackBar.show(context, failure.errorMessage);
        },
        (_) {
          int? nextOptimisticQty;
          if (getIt.isRegistered<CartBloc>()) {
            final cartBloc = getIt<CartBloc>();
            final currentQty = cartBloc.state.quantityForProduct(
              widget.productId,
            );
            nextOptimisticQty = currentQty + 1;
            cartBloc.add(const CartFetchRequested(silent: true));
          }
          setState(() {
            _isLoading = false;
            _optimisticQty = nextOptimisticQty;
          });
          CustomSnackBar.show(
            context,
            context.l10n.product_added_to_cart_text,
          );
        },
      );
      return;
    }

    setState(() => _isLoading = false);
    await QuickAddVariantBottomSheet.show(context, product: details.data);
  }

  Widget _buildButton(BuildContext context, int inCartQty) {
    final pendingQty = _optimisticQty;
    if (pendingQty != null && inCartQty >= pendingQty) {
      _optimisticQty = null;
    }
    final displayQty = (pendingQty != null && inCartQty < pendingQty)
        ? pendingQty
        : inCartQty;
    final isHighlighted = displayQty > 0;
    final bgColor = isHighlighted
        ? context.colors.success.withValues(alpha: 0.14)
        : context.colors.primary.withValues(alpha: 0.10);
    final fgColor = isHighlighted
        ? context.colors.success
        : context.colors.primary;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Material(
              color: bgColor,
              shape: CircleBorder(
                side: isHighlighted
                    ? BorderSide(
                        color: context.colors.success.withValues(alpha: 0.45),
                      )
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => unawaited(_onPressed()),
                child: Center(
                  child: _isLoading
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: fgColor,
                          ),
                        )
                      : Icon(
                          displayQty > 0
                              ? Icons.shopping_bag_rounded
                              : Icons.add_shopping_cart_rounded,
                          size: 18,
                          color: fgColor,
                        ),
                ),
              ),
            ),
          ),
          if (displayQty > 0)
            PositionedDirectional(
              top: -4,
              end: -4,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 15,
                    minHeight: 15,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.success,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.colors.surface,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    displayQty > 9 ? '9+' : '$displayQty',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<CartBloc>()) {
      return _buildButton(context, 0);
    }

    return BlocSelector<CartBloc, CartState, int>(
      bloc: getIt<CartBloc>(),
      selector: (state) => state.quantityForProduct(widget.productId),
      builder: _buildButton,
    );
  }
}

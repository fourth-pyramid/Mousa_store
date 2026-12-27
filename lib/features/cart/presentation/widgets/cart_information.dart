import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';

class CartInformation extends StatelessWidget {
  const CartInformation({
    required this.totalPrice,
    required this.itemCount,
    this.items = const [],
    super.key,
    this.gnToHome,
  });

  final VoidCallback? gnToHome;
  final double totalPrice;
  final int itemCount;
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                context.spacing.md,
                context.spacing.sm,
                context.spacing.md,
                context.spacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l10n.order_value_text} ($itemCount ${l10n.products_plural_text})',
                          style: context.typography.titleSmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: context.spacing.xs),
                      Text(
                        '${totalPrice.toStringAsFixed(2)} ${l10n.currency_text}',
                        style: context.typography.price.copyWith(
                          color: context.colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.spacing.xxs),
                  Text(
                    l10n.delivery_charges_notice_text,
                    style: context.typography.caption.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.spacing.sm),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: AppButton(
                          text: l10n.continue_shopping_text,
                          variant: AppButtonVariant.outline,
                          onPressed: gnToHome ?? () => context.pop(),
                        ),
                      ),
                      SizedBox(width: context.spacing.xs),
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          text: l10n.checkout_text,
                          variant: AppButtonVariant.accent,
                          onPressed: () {
                            unawaited(
                              context.push(
                                AppRoutes.checkout,
                                extra: CheckoutArgs(
                                  totalPrice: totalPrice.toStringAsFixed(2),
                                  items: items,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

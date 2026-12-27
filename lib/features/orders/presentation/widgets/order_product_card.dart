import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

class OrderProductCard extends StatelessWidget {
  const OrderProductCard({
    required this.product,
    this.isSkeleton = false,
    super.key,
  });

  final OrderProduct product;
  final bool isSkeleton;

  String _fmt(double v) => v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasAttributes =
        product.attributes != null && product.attributes!.isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: context.radius.mdBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isSkeleton)
              Bone(
                width: 80,
                height: 96,
                borderRadius: context.radius.smBorder,
              )
            else
              AppImage(
                image: product.image,
                width: 80,
                height: 96,
                borderRadius: context.radius.smBorder,
              ),
            SizedBox(width: context.spacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    style: context.typography.titleSmall.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (hasAttributes) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: product.attributes!.entries
                          .map(
                            (entry) => DecoratedBox(
                              decoration: BoxDecoration(
                                color: context.colors.surfaceStrong,
                                border: Border.all(
                                  color: context.colors.border,
                                ),
                                borderRadius: context.radius.xsBorder,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                child: Text(
                                  '${entry.key}: ${entry.value ?? ''}',
                                  style: context.typography.caption.copyWith(
                                    color: context.colors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: context.colors.surfaceStrong,
                                borderRadius: context.radius.xsBorder,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                child: Text(
                                  '× ${product.quantity}',
                                  style: context.typography.caption.copyWith(
                                    color: context.colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              '${product.price} ${l10n.currency_text}',
                              style: context.typography.bodySmall.copyWith(
                                color: context.colors.textSecondary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_fmt(product.total)} ${l10n.currency_text}',
                        style: context.typography.price.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

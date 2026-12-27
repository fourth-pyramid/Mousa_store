import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';
import 'package:mousa_store/core/widgets/app_badge.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/app_price.dart';

class AppListCard extends StatelessWidget {
  const AppListCard({
    required this.title,
    required this.image,
    required this.onTap,
    this.price,
    this.oldPrice,
    this.discount,
    this.priceLabel,
    this.discountLabel,
    this.favoriteButton,
    this.quickAddButton,
    this.description,
    this.imageFit = BoxFit.cover,
    this.width = 150,
    super.key,
  });

  final String title;
  final String image;
  final VoidCallback onTap;
  final String? price;
  final String? oldPrice;
  final int? discount;
  final String? priceLabel;
  final String? discountLabel;
  final Widget? favoriteButton;
  final Widget? quickAddButton;
  final String? description;
  final BoxFit imageFit;
  final double width;

  @override
  Widget build(BuildContext context) {
    final numPrice = price != null ? num.tryParse(price!) : null;
    final numOldPrice = oldPrice != null ? num.tryParse(oldPrice!) : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.background,
          borderRadius: context.radius.cardBorder,
          boxShadow: isDark ? AppShadows.cardDark : AppShadows.subtle,
        ),
        child: ClipRRect(
          borderRadius: context.radius.cardBorder,
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Area
                AspectRatio(
                  aspectRatio: 1.0,
                  child: ColoredBox(
                    color: context.colors.surface,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AppImage(
                            image: image,
                            width: width,
                            height: width,
                            fit: imageFit,
                            errorWidget: (_, _, _) => Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 28,
                                color: context.colors.textMuted,
                              ),
                            ),
                          ),
                        ),
                        if (favoriteButton != null)
                          PositionedDirectional(
                            top: 8,
                            end: 8,
                            child: favoriteButton!,
                          ),
                        if (discount != null && discount! > 0)
                          PositionedDirectional(
                            top: 8,
                            start: 8,
                            child: AppBadge(
                              label: '-$discount%',
                              variant: AppBadgeVariant.accent,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Details Area
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.bodySmall.copyWith(
                          color: context.colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      if (numPrice != null || quickAddButton != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (numPrice != null)
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: AppPrice(
                                    price: numPrice,
                                    originalPrice: numOldPrice,
                                    currency: priceLabel ?? 'EGP',
                                  ),
                                ),
                              )
                            else
                              const Spacer(),
                            if (quickAddButton != null) ...[
                              const SizedBox(width: 6),
                              quickAddButton!,
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

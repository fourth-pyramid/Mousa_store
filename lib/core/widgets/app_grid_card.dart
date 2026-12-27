import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';
import 'package:mousa_store/core/widgets/app_badge.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/app_price.dart';

class AppGridCard extends StatelessWidget {
  const AppGridCard({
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

  @override
  Widget build(BuildContext context) {
    final numPrice = price != null ? num.tryParse(price!) : null;
    final numOldPrice = oldPrice != null ? num.tryParse(oldPrice!) : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final approxCacheWidth = (MediaQuery.sizeOf(context).width / 2 * dpr)
        .round();

    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isDark ? context.colors.surface : context.colors.background,
          borderRadius: context.radius.cardBorder,
          border: Border.all(
            color: context.colors.border.withValues(alpha: isDark ? 0.6 : 0.4),
          ),
          boxShadow: isDark ? AppShadows.none : AppShadows.subtle,
        ),
        child: ClipRRect(
          borderRadius: context.radius.cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Area
              Expanded(
                child: ColoredBox(
                  color: context.colors.surface,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AppImage(
                          image: image,
                          fit: imageFit,
                          cacheWidth: approxCacheWidth,
                          errorWidget: (_, _, _) => Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 36,
                              color: context.colors.textMuted,
                            ),
                          ),
                        ),
                      ),
                      // Bottom gradient scrim for readability
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 36,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.08),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Favorite button top-end
                      if (favoriteButton != null)
                        PositionedDirectional(
                          top: 8,
                          end: 8,
                          child: favoriteButton!,
                        ),
                      // Discount badge top-start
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (description != null) ...[
                      Text(
                        description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.overline.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.body.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w500,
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
    );
  }
}

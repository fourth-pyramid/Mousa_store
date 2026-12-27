import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/features/brands/domain/entities/brand.dart';
import 'package:mousa_store/features/category_items/domain/entities/item_fetch_type.dart';

class BrandCard extends StatelessWidget {
  const BrandCard({required this.brand, this.cacheWidth, super.key});

  final Brand brand;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: brand.name,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: context.radius.mdBorder,
          border: Border.all(color: context.colors.border),
          boxShadow: isDark ? context.shadows.cardDark : context.shadows.subtle,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: context.radius.mdBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              unawaited(
                context.push(
                  AppRoutes.categoryItems,
                  extra: CategoryItemsArgs(
                    fetchType: ItemFetchType.brand,
                    brandName: brand.name,
                    brandId: brand.id,
                  ),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: SizedBox(
                    width: double.infinity,
                    child: AppImage(
                      image: brand.imagePath,
                      cacheWidth: cacheWidth,
                      placeholder: (_, _) =>
                          ColoredBox(color: context.colors.surfaceStrong),
                      errorWidget: (_, _, _) => ColoredBox(
                        color: context.colors.surfaceStrong,
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.business_rounded,
                            size: 36,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(context.spacing.xs),
                  child: Text(
                    brand.name,
                    style: context.typography.labelLarge.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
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

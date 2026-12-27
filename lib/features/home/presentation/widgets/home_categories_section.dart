import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/app_section_header.dart';
import 'package:mousa_store/core/widgets/app_shimmer.dart';
import 'package:mousa_store/features/categories/domain/entities/category.dart';
import 'package:mousa_store/features/category_items/domain/entities/item_fetch_type.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_bloc.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_state.dart';

class HomeCategoriesSection extends StatelessWidget {
  const HomeCategoriesSection({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeBloc, HomeState>(
    buildWhen: (previous, current) =>
        previous.categoriesStatus != current.categoriesStatus ||
        previous.categories != current.categories,
    builder: (context, state) {
      if (state.categories.isEmpty &&
          state.categoriesStatus != RequestStatus.loading) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }

      final crossAxisExtent = (MediaQuery.sizeOf(context).width - 12).clamp(
        0.0,
        double.infinity,
      );
      final crossAxisCount = (crossAxisExtent / 160).floor().clamp(2, 4);
      final dpr = MediaQuery.devicePixelRatioOf(context);
      final cellWidth =
          (crossAxisExtent - (crossAxisCount - 1) * 6) / crossAxisCount;
      final cellHeight = cellWidth / 1.15;
      final cacheWidth = (cellWidth * dpr).round();
      final cacheHeight = (cellHeight * dpr).round();

      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                AppSectionHeader(title: context.l10n.shop_by_category_text),
                const SizedBox(height: 12),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            sliver: state.categoriesStatus == RequestStatus.loading
                ? SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.15,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => const _CategorySkeletonTile(),
                      childCount: 4,
                      addAutomaticKeepAlives: false,
                    ),
                  )
                : SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                      childAspectRatio: 1.15,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _HomeCategoryCard(
                        category: state.categories[index],
                        cacheWidth: cacheWidth,
                        cacheHeight: cacheHeight,
                      ),
                      childCount: state.categories.length,
                      addAutomaticKeepAlives: false,
                    ),
                  ),
          ),
        ],
      );
    },
  );
}

class _CategorySkeletonTile extends StatelessWidget {
  const _CategorySkeletonTile();

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}

class _HomeCategoryCard extends StatelessWidget {
  const _HomeCategoryCard({
    required this.category,
    required this.cacheWidth,
    required this.cacheHeight,
  });

  final Category category;
  final int cacheWidth;
  final int cacheHeight;

  void _onTap(BuildContext context) {
    unawaited(
      context.push(
        AppRoutes.categoryItems,
        extra: CategoryItemsArgs(
          fetchType: ItemFetchType.category,
          categoryName: category.name,
          categoryId: category.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: category.name,
      child: GestureDetector(
        onTap: () => _onTap(context),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: context.radius.lgBorder,
            boxShadow: isDark
                ? context.shadows.cardDark
                : context.shadows.subtle,
          ),
      child: ClipRRect(
        borderRadius: context.radius.lgBorder,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(
              image: category.imagePath ?? '',
              cacheWidth: cacheWidth,
              cacheHeight: cacheHeight,
              placeholder: (_, _) =>
                  ColoredBox(color: context.colors.surfaceStrong),
              errorWidget: (_, _, _) => ColoredBox(
                color: context.colors.surfaceStrong,
                child: Icon(
                  Icons.category_rounded,
                  size: 40,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.88),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 3,
                color: context.colors.accent.withValues(alpha: 0.85),
              ),
            ),
            PositionedDirectional(
              bottom: 10,
              start: 10,
              end: 10,
              child: Text(
                category.name,
                style: context.typography.h3.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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

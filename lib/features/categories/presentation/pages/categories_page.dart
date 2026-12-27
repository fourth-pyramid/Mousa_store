import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/categories/presentation/bloc/category_bloc.dart';
import 'package:mousa_store/features/categories/presentation/widgets/category_list_item.dart';
import 'package:mousa_store/features/category_items/domain/entities/item_fetch_type.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView>
    with AutoRefreshOnReconnect<CategoriesView> {
  @override
  void onReconnect() {
    if (mounted) {
      context.read<CategoryBloc>().add(const CategoryRefreshRequested());
    }
  }

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const CategoryFetchStarted());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.sections_text),
      backgroundColor: context.colors.background,
    ),
    body: SafeArea(
      child: BlocBuilder<CategoryBloc, CategoryState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.categories != current.categories ||
            previous.errorMessage != current.errorMessage,
        builder: (context, state) {
          if (state.status == CategoryStatus.loading &&
              state.categories.isEmpty) {
            return const _CategoriesLoadingSkeleton();
          }

          if (state.status == CategoryStatus.failure &&
              state.categories.isEmpty) {
            return AppErrorState(
              message:
                  state.errorMessage ?? context.l10n.error_while_loading_text,
              onRetry: () => context.read<CategoryBloc>().add(
                const CategoryFetchStarted(),
              ),
            );
          }

          if (state.categories.isEmpty) {
            return AppEmptyState(
              title: context.l10n.no_data_text,
              icon: Icons.category_outlined,
              actionLabel: context.l10n.try_again_text,
              onActionTap: () => context.read<CategoryBloc>().add(
                const CategoryRefreshRequested(),
              ),
            );
          }

          return RefreshIndicator(
            color: context.colors.primary,
            onRefresh: () async {
              context.read<CategoryBloc>().add(
                const CategoryRefreshRequested(),
              );
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.only(top: 12, bottom: 24),
                  sliver: SliverList.builder(
                    itemCount: state.categories.length,
                    addAutomaticKeepAlives: false,
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      return Center(
                        key: ValueKey(category.id),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppBreakpoints.maxContentWidth,
                          ),
                          child: CategoryListItem(
                            image: category.imagePath ?? '',
                            title: category.name,
                            onTap: () {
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
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _CategoriesLoadingSkeleton extends StatelessWidget {
  const _CategoriesLoadingSkeleton();

  @override
  Widget build(BuildContext context) => AppSkeletonizer(
    child: CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          sliver: SliverFixedExtentList.builder(
            itemExtent: 92,
            itemCount: 7,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ClipRRect(
                borderRadius: context.radius.lgBorder,
                child: SizedBox(
                  height: 80,
                  child: ColoredBox(
                    color: context.colors.surface,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'CATEGORY NAME',
                                  style: context.typography.h3,
                                  maxLines: 1,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.l10n.explore_text,
                                  style: context.typography.caption,
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Expanded(
                          flex: 4,
                          child: Bone(
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

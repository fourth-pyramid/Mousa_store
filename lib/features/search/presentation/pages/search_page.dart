import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_search_field.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/app_sliver_grid.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/core/widgets/cart_icon_button.dart';
import 'package:mousa_store/core/widgets/custom_loading_indicator.dart';
import 'package:mousa_store/core/widgets/product_grid_card.dart';
import 'package:mousa_store/features/product/data/models/product.dart';
import 'package:mousa_store/features/search/presentation/bloc/search_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView>
    with AutoRefreshOnReconnect<SearchView> {
  @override
  void onReconnect() {
    if (_searchController.text.isNotEmpty) {
      context.read<SearchBloc>().add(
        SearchQueryChanged(_searchController.text),
      );
    }
  }

  Timer? _debounceTimer;
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final bloc = context.read<SearchBloc>();
      final state = bloc.state;
      if (!state.hasReachedMax &&
          !state.isLoadingMore &&
          state.status == SearchStatus.success) {
        bloc.add(const SearchMoreRequested());
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    return _scrollController.position.extentAfter <= 400;
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      context.read<SearchBloc>().add(SearchQueryChanged(query));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 16,
      title: AppSearchField(
        controller: _searchController,
        autofocus: true,
        onChanged: _onSearchChanged,
        onSubmitted: (query) {
          _debounceTimer?.cancel();
          context.read<SearchBloc>().add(SearchQueryChanged(query));
        },
        onClear: () {
          _debounceTimer?.cancel();
          context.read<SearchBloc>().add(const SearchCleared());
        },
        hint: context.l10n.search_text,
      ),
      actions: const [CartIconButton()],
    ),
    body: SafeArea(
      child: BlocBuilder<SearchBloc, SearchState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.products != current.products ||
            previous.isLoadingMore != current.isLoadingMore ||
            previous.errorMessage != current.errorMessage,
        builder: (context, searchState) {
          if (searchState.status == SearchStatus.loading) {
            return const _SearchLoadingSkeleton();
          }

          if (searchState.status == SearchStatus.success) {
            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  sliver: AppSliverGrid<Product>(
                    items: searchState.products,
                    isLoading: false,
                    itemBuilder: (context, product, index) => ProductGridCard(
                      key: ValueKey(product.id),
                      product: product,
                    ),
                  ),
                ),
                if (searchState.isLoadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: CustomLoadingIndicator(),
                    ),
                  ),
              ],
            );
          }

          if (searchState.status == SearchStatus.empty) {
            return AppEmptyState(
              title: context.l10n.no_results_found_text,
              description: context.l10n.try_searching_different_keywords_text,
              icon: Icons.search_off_rounded,
              actionLabel: context.l10n.clear_all_text,
              onActionTap: () {
                _debounceTimer?.cancel();
                _searchController.clear();
                context.read<SearchBloc>().add(const SearchCleared());
              },
            );
          }

          if (searchState.status == SearchStatus.failure) {
            return AppErrorState(
              message:
                  searchState.errorMessage ?? context.l10n.search_failed_text,
              onRetry: () {
                if (_searchController.text.isNotEmpty) {
                  context.read<SearchBloc>().add(
                    SearchQueryChanged(_searchController.text),
                  );
                }
              },
            );
          }

          return AppEmptyState(
            title: context.l10n.search_products_title_text,
            description: context.l10n.search_products_desc_text,
            icon: Icons.search_rounded,
          );
        },
      ),
    ),
  );
}

class _SearchLoadingSkeleton extends StatelessWidget {
  const _SearchLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final effectiveAspectRatio = 0.70 / textScale.clamp(1.0, 1.45);
    final columns = AppScreenUtils.adaptiveGridColumns(
      MediaQuery.sizeOf(context).width,
    );

    return AppSkeletonizer(
      child: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: context.radius.mdBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Bone(
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: context.radius.smBorder,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Brand', style: context.typography.caption),
                        const SizedBox(height: 4),
                        Text(
                          'Product title placeholder line',
                          style: context.typography.bodySmall,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '420 EGP',
                                style: context.typography.price,
                              ),
                            ),
                            const Bone.circle(size: 32),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                childCount: 6,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: effectiveAspectRatio,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

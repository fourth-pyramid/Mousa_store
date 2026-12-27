import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_sliver_grid.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/core/widgets/product_grid_card.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({super.key});

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView>
    with AutoRefreshOnReconnect<FavoritesView> {
  @override
  void onReconnect() {
    if (CacheHelper.getToken() != null) {
      getIt<FavoriteBloc>().add(const FavoritesFetchRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLoggedIn = CacheHelper.getToken() != null;

    if (!isLoggedIn) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.favorite_text),
          backgroundColor: context.colors.background,
        ),
        body: SafeArea(
          child: AppEmptyState(
            title: l10n.favorite_text,
            description: l10n.favorites_login_prompt_text,
            icon: Icons.favorite_border_rounded,
            actionLabel: l10n.login_button,
            onActionTap: () {
              unawaited(context.push(AppRoutes.auth));
            },
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorite_text),
        backgroundColor: context.colors.background,
      ),
      body: SafeArea(
        child: BlocProvider.value(
          value: getIt<FavoriteBloc>(),
          child: BlocBuilder<FavoriteBloc, FavoriteState>(
            buildWhen: (previous, current) =>
                previous.status != current.status ||
                previous.favoriteProducts != current.favoriteProducts ||
                previous.errorMessage != current.errorMessage,
            builder: (context, state) {
              final products = state.favoriteProducts;
              final isLoading = state.status == FavoriteStatus.loading;
              final isError = state.status == FavoriteStatus.failure;

              if (isError && products.isEmpty) {
                return AppErrorState(
                  message: state.errorMessage ?? l10n.error_while_loading_text,
                  onRetry: () => context.read<FavoriteBloc>().add(
                    const FavoritesFetchRequested(),
                  ),
                );
              }

              if (products.isEmpty && !isLoading) {
                return AppEmptyState(
                  title: l10n.no_favorite_products_text,
                  description: l10n.products_favorites_empty_text,
                  icon: Icons.favorite_border_rounded,
                  actionLabel: l10n.explore_products_text,
                  onActionTap: () => context.go(AppRoutes.home),
                );
              }

              return RefreshIndicator(
                color: context.colors.primary,
                onRefresh: () async {
                  context.read<FavoriteBloc>().add(
                    const FavoritesFetchRequested(),
                  );
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 100),
                      sliver: AppSliverGrid<Product>(
                        items: products,
                        isLoading: isLoading,
                        isError: isError,
                        errorMessage: state.errorMessage,
                        itemBuilder: (context, product, index) =>
                            ProductGridCard(
                              key: ValueKey(product.id),
                              product: product,
                            ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

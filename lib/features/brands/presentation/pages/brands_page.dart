import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/brands/presentation/bloc/brand_bloc.dart';
import 'package:mousa_store/features/brands/presentation/widgets/brand_card.dart';
import 'package:skeletonizer/skeletonizer.dart';

class BrandsView extends StatefulWidget {
  const BrandsView({super.key});

  @override
  State<BrandsView> createState() => _BrandsViewState();
}

class _BrandsViewState extends State<BrandsView>
    with AutoRefreshOnReconnect<BrandsView> {
  @override
  void onReconnect() {
    if (mounted) {
      context.read<BrandBloc>().add(const BrandRefreshRequested());
    }
  }

  @override
  void initState() {
    super.initState();
    context.read<BrandBloc>().add(const BrandFetchStarted());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.all_brands_text),
      backgroundColor: context.colors.background,
    ),
    body: SafeArea(
      child: BlocBuilder<BrandBloc, BrandState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.brands != current.brands ||
            previous.errorMessage != current.errorMessage,
        builder: (context, state) {
          if (state.status == BrandStatus.loading && state.brands.isEmpty) {
            return const _BrandsLoadingSkeleton();
          }

          if (state.status == BrandStatus.failure && state.brands.isEmpty) {
            return AppErrorState(
              message:
                  state.errorMessage ?? context.l10n.error_while_loading_text,
              onRetry: () =>
                  context.read<BrandBloc>().add(const BrandFetchStarted()),
            );
          }

          if (state.brands.isEmpty) {
            return AppEmptyState(
              title: context.l10n.no_data_text,
              icon: Icons.storefront_outlined,
              actionLabel: context.l10n.try_again_text,
              onActionTap: () =>
                  context.read<BrandBloc>().add(const BrandRefreshRequested()),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final effectiveWidth = constraints.maxWidth >
                      AppBreakpoints.maxContentWidth
                  ? AppBreakpoints.maxContentWidth
                  : constraints.maxWidth;
              final crossAxisCount = AppScreenUtils.adaptiveGridColumns(
                effectiveWidth,
              );
              final dpr = MediaQuery.devicePixelRatioOf(context);
              final cellWidth =
                  (effectiveWidth - 32 - (crossAxisCount - 1) * 12) /
                  crossAxisCount;
              final imageCacheWidth = (cellWidth * dpr).round();

              return RefreshIndicator(
                color: context.colors.primary,
                onRefresh: () async {
                  context.read<BrandBloc>().add(const BrandRefreshRequested());
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final brand = state.brands[index];
                            return BrandCard(
                              key: ValueKey(brand.id),
                              brand: brand,
                              cacheWidth: imageCacheWidth,
                            );
                          },
                          childCount: state.brands.length,
                          addAutomaticKeepAlives: false,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    ),
  );
}

class _BrandsLoadingSkeleton extends StatelessWidget {
  const _BrandsLoadingSkeleton();

  @override
  Widget build(BuildContext context) => AppSkeletonizer(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = (constraints.maxWidth / 160).floor().clamp(2, 4);
        return CustomScrollView(
          physics: const NeverScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: context.colors.border.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Bone(
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          child: Text(
                            'Brand Name',
                            style: context.typography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  childCount: 6,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

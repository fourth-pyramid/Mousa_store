import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_carousel_slider.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/core/widgets/cart_icon_button.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_bloc.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_event.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_state.dart';
import 'package:mousa_store/features/home/presentation/widgets/home_all_products_section.dart';
import 'package:mousa_store/features/home/presentation/widgets/home_banner_slider_section.dart';
import 'package:mousa_store/features/home/presentation/widgets/home_brands_section.dart';
import 'package:mousa_store/features/home/presentation/widgets/home_categories_section.dart';
import 'package:mousa_store/features/home/presentation/widgets/home_offers_section.dart';
import 'package:mousa_store/features/home/presentation/widgets/home_recently_added_section.dart';
import 'package:mousa_store/features/home/presentation/widgets/home_services_banner_section.dart';
import 'package:mousa_store/features/search/presentation/widgets/search_text_field.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with AutoRefreshOnReconnect<HomeView> {
  @override
  void onReconnect() {
    if (mounted) {
      _initData();
    }
  }

  late final ScrollController _scrollController;
  final _showBackToTopButton = ValueNotifier<bool>(false);
  final _carouselController = AppCarouselController();
  bool _bannerPaused = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          (context.read<HomeBloc>().state.allProductsStatus ==
                  RequestStatus.initial ||
              context.read<HomeBloc>().contentKey !=
                  CacheHelper.catalogCacheKey)) {
        _initData();
      } else if (mounted) {
        final _ = context.read<HomeBloc>()
        ..add(const HomeBannersRequested())
        ..add(const HomeBrandsRequested())
        ..add(const HomeCategoriesRequested());
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _showBackToTopButton.dispose();
    super.dispose();
  }

  void _initData() {
    context.read<HomeBloc>().add(const HomeAllDataRequested());
  }

  void _onScroll() {
    _showBackToTopButton.value = _scrollController.offset > 500;
    final shouldPauseBanner = _scrollController.offset > 240;
    if (shouldPauseBanner != _bannerPaused) {
      _bannerPaused = shouldPauseBanner;
      if (shouldPauseBanner) {
        _carouselController.stopAutoPlay();
      } else {
        _carouselController.startAutoPlay();
      }
    }
    if (_isBottom) {
      final homeBloc = context.read<HomeBloc>();
      final state = homeBloc.state;
      if (!state.hasReachedMax &&
          state.allProductsStatus != RequestStatus.loading &&
          state.allProductsPaginationStatus != RequestStatus.loading) {
        homeBloc.add(const HomeLoadMoreProductsRequested());
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    return _scrollController.position.extentAfter <= 400;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 16,
      title: const SearchTextField(),
      actions: const [CartIconButton()],
      backgroundColor: context.colors.background,
      elevation: 0,
    ),
    body: SafeArea(
      child: RefreshIndicator(
        color: context.colors.primary,
        onRefresh: () async =>
            context.read<HomeBloc>().add(const HomeAllDataRequested()),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: RepaintBoundary(
                child: HomeBannerSliderSection(
                  carouselController: _carouselController,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: RepaintBoundary(child: HomeBrandsSection()),
            ),
            const SliverToBoxAdapter(
              child: RepaintBoundary(child: HomeOffersSection()),
            ),
            const HomeCategoriesSection(),
            const SliverToBoxAdapter(
              child: RepaintBoundary(child: HomeRecentlyAddedSection()),
            ),
            const SliverToBoxAdapter(
              child: RepaintBoundary(child: HomeServicesBannerSection()),
            ),
            const HomeAllProductsSection(),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    ),
    floatingActionButton: ValueListenableBuilder<bool>(
      valueListenable: _showBackToTopButton,
      builder: (context, visible, child) => visible
          ? Padding(
              padding: const EdgeInsets.only(bottom: 75),
              child: FloatingActionButton(
                tooltip: context.l10n.home_tab,
                onPressed: () {
                  unawaited(
                    _scrollController.animateTo(
                      0,
                      duration: context.durations.pageTransition,
                      curve: Curves.easeInOut,
                    ),
                  );
                },
                child: const Icon(Icons.arrow_upward, size: 20),
              ),
            )
          : const SizedBox.shrink(),
    ),
    floatingActionButtonLocation: FloatingActionButtonLocation.miniEndFloat,
  );
}

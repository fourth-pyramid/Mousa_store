import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_carousel_slider.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/app_page_indicator.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_bloc.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_state.dart';

class HomeBannerSliderSection extends StatefulWidget {
  const HomeBannerSliderSection({this.carouselController, super.key});

  final AppCarouselController? carouselController;

  @override
  State<HomeBannerSliderSection> createState() =>
      _HomeBannerSliderSectionState();
}

class _HomeBannerSliderSectionState extends State<HomeBannerSliderSection> {
  final _currentIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeBloc, HomeState>(
    buildWhen: (previous, current) =>
        previous.bannerStatus != current.bannerStatus ||
        previous.banners != current.banners,
    builder: (context, state) {
      if (state.bannerStatus == RequestStatus.loading) {
        return Padding(
          padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
          child: Container(
            height: 196,
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: context.radius.lgBorder,
            ),
          ),
        );
      }

      if (state.bannerStatus == RequestStatus.failure) {
        return const SizedBox.shrink();
      }

      if (state.bannerStatus == RequestStatus.success &&
          state.banners.isNotEmpty) {
        final isDark = context.theme.brightness == Brightness.dark;
        final banners = state.banners;
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final bannerCacheWidth =
            (MediaQuery.sizeOf(context).width * 0.88 * dpr).round();
        final bannerCacheHeight = (196 * dpr).round();
        return Column(
          children: [
            const SizedBox(height: 12),
            AppCarouselSlider.items(
              controller: widget.carouselController,
              height: 196,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: 0.88,
              onPageChanged: (index) {
                _currentIndex.value = index;
              },
              items: banners
                  .map(
                    (banner) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: context.radius.lgBorder,
                        boxShadow: isDark
                            ? context.shadows.cardDark
                            : context.shadows.card,
                      ),
                      child: ClipRRect(
                        borderRadius: context.radius.lgBorder,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AppImage(
                              image: banner.imagePath,
                              cacheWidth: bannerCacheWidth,
                              cacheHeight: bannerCacheHeight,
                              placeholder: (_, _) =>
                                  ColoredBox(color: context.colors.surface),
                              errorWidget: (_, _, _) => ColoredBox(
                                color: context.colors.surfaceStrong,
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 48,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ),
                            // Multi-stop scrim for text readability
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.15),
                                    Colors.black.withValues(alpha: 0.82),
                                  ],
                                  stops: const [0.0, 0.45, 1.0],
                                ),
                              ),
                            ),
                            // Accent start bar for brand identity
                            PositionedDirectional(
                              start: 0,
                              top: 0,
                              bottom: 0,
                              child: Container(
                                width: 4,
                                color: context.colors.accent,
                              ),
                            ),
                            // Text content
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    banner.title,
                                    style: context.typography.h2.copyWith(
                                      color: Colors.white,
                                      letterSpacing: -0.2,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (banner.desc.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      banner.desc,
                                      style: context.typography.bodySmall
                                          .copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.85,
                                            ),
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<int>(
              valueListenable: _currentIndex,
              builder: (context, index, child) => AppExpandingDotsIndicator(
                activeIndex: index.clamp(0, banners.length - 1),
                count: banners.length,
                effect: ExpandingDotsConfig(
                  dotHeight: 5,
                  dotWidth: 5,
                  spacing: 4,
                  activeDotColor: context.colors.accent,
                  dotColor: context.colors.accent.withValues(alpha: 0.25),
                ),
              ),
            ),
          ],
        );
      }

      return const SizedBox.shrink();
    },
  );
}

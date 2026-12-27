import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';
import 'package:mousa_store/core/widgets/app_carousel_slider.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_image_viewer.dart';

class ProductImageCarousel extends StatefulWidget {
  const ProductImageCarousel({
    required this.images,
    this.activeImageUrl,
    this.discountPercentage,
    super.key,
  });

  final List<String> images;
  final String? activeImageUrl;
  final int? discountPercentage;

  @override
  State<ProductImageCarousel> createState() => _ProductImageCarouselState();
}

class _ProductImageCarouselState extends State<ProductImageCarousel> {
  final ValueNotifier<int> _currentImageIndexNotifier = ValueNotifier<int>(0);
  final AppCarouselController _carouselController = AppCarouselController();
  int _programmaticScrollToken = 0;
  bool _isProgrammaticScroll = false;

  void _animateToImage(int targetIndex) {
    if (targetIndex < 0 || targetIndex >= widget.images.length) return;
    if (targetIndex == _currentImageIndexNotifier.value &&
        !_isProgrammaticScroll) {
      return;
    }

    _currentImageIndexNotifier.value = targetIndex;
    final token = ++_programmaticScrollToken;
    _isProgrammaticScroll = true;

    unawaited(
      _carouselController
          .animateToPage(targetIndex)
          .whenComplete(() {
            if (mounted && _programmaticScrollToken == token) {
              _isProgrammaticScroll = false;
            }
          }),
    );
  }

  @override
  void didUpdateWidget(covariant ProductImageCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.images.isEmpty) {
      _currentImageIndexNotifier.value = 0;
      return;
    }
    if (_currentImageIndexNotifier.value >= widget.images.length) {
      _currentImageIndexNotifier.value = 0;
    }

    final nextUrl = widget.activeImageUrl?.trim();
    if (nextUrl != null &&
        nextUrl.isNotEmpty &&
        nextUrl != oldWidget.activeImageUrl?.trim()) {
      final targetIndex = widget.images.indexOf(nextUrl);
      if (targetIndex >= 0 && targetIndex != _currentImageIndexNotifier.value) {
        _animateToImage(targetIndex);
      }
    }
  }

  @override
  void dispose() {
    _currentImageIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Container(
        height: 300,
        color: context.colors.surfaceStrong,
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 48,
            color: context.colors.textMuted,
          ),
        ),
      );
    }

    final textDirection = Directionality.of(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final mainCacheHeight = (300 * dpr).round();
    final thumbCacheSize = (58 * dpr).round();

    return Column(
      children: [
        // ── Edge-to-Edge Hero ──────────────────────────────────────
        SizedBox(
          height: 300,
          child: Stack(
            children: [
              // Carousel
              AppCarouselSlider(
                controller: _carouselController,
                height: 300,
                viewportFraction: 1,
                enableInfiniteScroll: widget.images.length > 1,
                itemCount: widget.images.length,
                onPageChanged: (index) {
                  if (_isProgrammaticScroll) return;
                  if (_currentImageIndexNotifier.value != index) {
                    _currentImageIndexNotifier.value = index;
                  }
                },
                itemBuilder: (context, index, realIndex) {
                  final imageUrl = widget.images[index];

                  return _CarouselImageItem(
                    key: ValueKey('carousel_img_${index}_$imageUrl'),
                    imageUrl: imageUrl,
                    heroTag: 'product_image_${imageUrl}_$index',
                    cacheHeight: mainCacheHeight,
                    onTap: () {
                      unawaited(
                        ProductImageViewer.open(
                          context,
                          images: widget.images,
                          initialIndex: index,
                        ),
                      );
                    },
                  );
                },
              ),

              // Bottom gradient fade
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 80,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.18),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Discount Badge ───────────────────────────────────
              if (widget.discountPercentage != null &&
                  widget.discountPercentage! > 0)
                Positioned.directional(
                  textDirection: textDirection,
                  top: 14,
                  start: 14,
                  child: _DiscountBadge(percentage: widget.discountPercentage!),
                ),

              // ── Zoom hint ────────────────────────────────────────
              Positioned.directional(
                textDirection: textDirection,
                bottom: 12,
                start: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.zoom_in_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          Localizations.localeOf(context).languageCode == 'ar'
                              ? 'تكبير'
                              : 'Zoom',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                ),
              ),

              // ── Dot Indicators ───────────────────────────────────
              if (widget.images.length > 1)
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentImageIndexNotifier,
                    builder: (context, currentIndex, _) => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(widget.images.length, (i) {
                        final isActive = i == currentIndex;
                        return AnimatedContainer(
                          duration: context.durations.fast,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: isActive ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // ── Thumbnails ────────────────────────────────────────────
        if (widget.images.length > 1) ...[
          const SizedBox(height: 14),
          ValueListenableBuilder<int>(
            valueListenable: _currentImageIndexNotifier,
            builder: (context, currentImageIndex, _) => SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.images.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final isSelected = currentImageIndex == index;

                  return _ThumbnailItem(
                    key: ValueKey('thumb_${index}_${widget.images[index]}'),
                    imageUrl: widget.images[index],
                    isSelected: isSelected,
                    cacheSize: thumbCacheSize,
                    onTap: () => _animateToImage(index),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CarouselImageItem extends StatefulWidget {
  const _CarouselImageItem({
    required this.imageUrl,
    required this.heroTag,
    required this.cacheHeight,
    required this.onTap,
    super.key,
  });

  final String imageUrl;
  final String heroTag;
  final int cacheHeight;
  final VoidCallback onTap;

  @override
  State<_CarouselImageItem> createState() => _CarouselImageItemState();
}

class _CarouselImageItemState extends State<_CarouselImageItem>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return GestureDetector(
      onTap: widget.onTap,
      child: ColoredBox(
        color: context.colors.surface,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Hero(
              tag: widget.heroTag,
              child: AppImage(
                image: widget.imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                cacheHeight: widget.cacheHeight,
                fadeInDuration: Duration.zero,
                fadeOutDuration: Duration.zero,
                useOldImageOnUrlChange: true,
                errorWidget: (context, url, error) => Icon(
                  Icons.image_not_supported_outlined,
                  color: context.colors.textMuted,
                  size: 48,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThumbnailItem extends StatelessWidget {
  const _ThumbnailItem({
    required this.imageUrl,
    required this.isSelected,
    required this.cacheSize,
    required this.onTap,
    super.key,
  });

  final String imageUrl;
  final bool isSelected;
  final int cacheSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: context.durations.fast,
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: context.radius.smBorder,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: context.colors.accent.withValues(alpha: 0.25),
                  blurRadius: 8,
                  spreadRadius: 1,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: context.radius.smBorder,
        border: Border.all(
          color: isSelected ? context.colors.accent : context.colors.border,
          width: isSelected ? 2.5 : 1,
        ),
      ),
      child: AppImage(
        image: imageUrl,
        width: 58,
        height: 58,
        fit: BoxFit.contain,
        cacheWidth: cacheSize,
        cacheHeight: cacheSize,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        useOldImageOnUrlChange: true,
        borderRadius: context.radius.xsBorder,
      ),
    ),
  );
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.percentage});

  final int percentage;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: context.colors.accent,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: context.colors.accent.withValues(alpha: 0.45),
          blurRadius: 10,
          spreadRadius: 1,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.local_offer_rounded, size: 12, color: Colors.white),
        const SizedBox(width: 4),
        Text(
          '-$percentage%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ],
    ),
  );
}

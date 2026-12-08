import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';
import 'package:mousa_store/core/widgets/app_image.dart';

/// Full-bleed editorial background slide for [OnboardingPage].
///
/// Renders the slide image with a dual-zone dark scrim so both the top
/// brand/skip bar and the bottom editorial content remain crisp and legible.
class OnboardingItem extends StatelessWidget {
  const OnboardingItem({
    required this.image,
    super.key,
  });

  final String image;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodeHeight = (screenHeight * dpr).round().clamp(720, 2400);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Pass only cacheHeight (never both cacheWidth & cacheHeight) so Flutter
        // preserves the photo's natural aspect ratio while bounding decoded RAM.
        AppImage.asset(
          image,
          width: double.infinity,
          height: double.infinity,
          enableAutoCache: false,
          cacheHeight: decodeHeight,
        ),
      // Top scrim for status bar, brand mark, and Skip pill contrast
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColorTokens.darkBackground.withValues(alpha: 0.58),
              AppColorTokens.darkBackground.withValues(alpha: 0.12),
              Colors.transparent,
            ],
            stops: const [0.0, 0.22, 0.42],
          ),
        ),
      ),
      // Bottom cinema scrim blending seamlessly into dark graphite
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              AppColorTokens.darkBackground.withValues(alpha: 0.35),
              AppColorTokens.darkBackground.withValues(alpha: 0.86),
              AppColorTokens.darkBackground.withValues(alpha: 0.97),
            ],
            stops: const [0.32, 0.54, 0.76, 1.0],
          ),
        ),
      ),
    ],
  );
  }
}

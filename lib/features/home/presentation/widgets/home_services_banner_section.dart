import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_image.dart';

class HomeServicesBannerSection extends StatelessWidget {
  const HomeServicesBannerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bannerImage = isDark
        ? context.l10n.services_banner_image_dark
        : context.l10n.services_banner_image_light;

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final w = MediaQuery.sizeOf(context).width;

    return Padding(
      padding: EdgeInsets.only(top: context.spacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: context.colors.border.withValues(alpha: 0.6),
          ),
        ),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: AppImage(
            image: bannerImage,
            cacheWidth: (w * dpr).round(),
            cacheHeight: ((w * 9 / 16) * dpr).round(),
          ),
        ),
      ),
    );
  }
}

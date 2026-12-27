import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';
import 'package:mousa_store/core/widgets/app_shimmer.dart';

class AppSkeletonCard extends StatelessWidget {
  const AppSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: context.radius.mdBorder,
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: context.colors.surfaceStrong,
                borderRadius: context.radius.smBorder,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            width: 60,
            decoration: BoxDecoration(
              color: context.colors.surfaceStrong,
              borderRadius: context.radius.xsBorder,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 16,
            width: 120,
            decoration: BoxDecoration(
              color: context.colors.surfaceStrong,
              borderRadius: context.radius.xsBorder,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 16,
            width: 80,
            decoration: BoxDecoration(
              color: context.colors.surfaceStrong,
              borderRadius: context.radius.xsBorder,
            ),
          ),
        ],
      ),
    ),
  );
}

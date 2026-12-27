import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProductDetailsLoadingSkeleton extends StatelessWidget {
  const ProductDetailsLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => AppSkeletonizer(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(
            aspectRatio: 1,
            child: Bone(
              width: double.infinity,
              height: double.infinity,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Product Title Placeholder Spanning Two Lines Here',
                  style: context.typography.h2,
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('420.00 EGP', style: context.typography.price),
                    Text('4.8 (24 reviews)', style: context.typography.caption),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List<Widget>.generate(
                    4,
                    (_) => Bone(
                      width: 64,
                      height: 34,
                      borderRadius: context.radius.smBorder,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Divider(height: 1, color: context.colors.divider),
                const SizedBox(height: 16),
                Text('Description', style: context.typography.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'This is a sample product description placeholder text spanning multiple lines to match the final layout.',
                  style: context.typography.body,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                Divider(height: 1, color: context.colors.divider),
                const SizedBox(height: 16),
                Text('Customer Reviews', style: context.typography.titleMedium),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: context.radius.mdBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Bone.circle(size: 32),
                            const SizedBox(width: 10),
                            Text(
                              'Reviewer Name',
                              style: context.typography.label,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Great quality product, very comfortable and fast delivery.',
                          style: context.typography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class ProductBottomBarSkeleton extends StatelessWidget {
  const ProductBottomBarSkeleton({super.key});

  @override
  Widget build(BuildContext context) => AppSkeletonizer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total', style: context.typography.caption),
                  Text('420 EGP', style: context.typography.price),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Bone(
                  width: double.infinity,
                  height: 48,
                  borderRadius: context.radius.smBorder,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

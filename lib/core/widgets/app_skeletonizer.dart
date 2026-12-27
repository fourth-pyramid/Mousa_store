import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:skeletonizer/skeletonizer.dart';

PaintingEffect _resolveSkeletonEffect(BuildContext context) {
  final baseColor = context.colors.surfaceStrong;
  final highlightColor = context.colors.surface;

  if (MediaQuery.disableAnimationsOf(context)) {
    return SolidColorEffect(color: baseColor);
  }

  return ShimmerEffect(
    baseColor: baseColor,
    highlightColor: highlightColor,
    duration: const Duration(milliseconds: 1400),
  );
}

class AppSkeletonizer extends StatelessWidget {
  const AppSkeletonizer({
    required this.child,
    this.enabled = true,
    this.ignoreContainers = false,
    this.justifyMultiLineText = true,
    super.key,
  });

  final Widget child;
  final bool enabled;
  final bool ignoreContainers;
  final bool justifyMultiLineText;

  @override
  Widget build(BuildContext context) => Skeletonizer(
    enabled: enabled,
    effect: _resolveSkeletonEffect(context),
    ignoreContainers: ignoreContainers,
    justifyMultiLineText: justifyMultiLineText,
    ignorePointers: enabled,
    child: child,
  );
}

class AppSkeletonizerSliver extends StatelessWidget {
  const AppSkeletonizerSliver({
    required this.sliver,
    this.enabled = true,
    this.ignoreContainers = false,
    super.key,
  });

  final Widget sliver;
  final bool enabled;
  final bool ignoreContainers;

  @override
  Widget build(BuildContext context) => Skeletonizer.sliver(
    enabled: enabled,
    effect: _resolveSkeletonEffect(context),
    ignoreContainers: ignoreContainers,
    ignorePointers: enabled,
    child: sliver,
  );
}

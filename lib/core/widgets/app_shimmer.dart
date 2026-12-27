import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';

/// A pure Flutter SDK shimmer effect widget that animates a gradient over its child.
/// Respects reduced motion preferences (`MediaQuery.disableAnimationsOf(context)`).
class AppShimmer extends StatefulWidget {
  const AppShimmer({
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1500),
    super.key,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  static const int _quantizedSteps = 30;
  late AnimationController _controller;
  final ValueNotifier<int> _stepNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addListener(_onTick)
      ..repeat();
  }

  void _onTick() {
    final step = (_controller.value * _quantizedSteps).floor();
    if (step != _stepNotifier.value) {
      _stepNotifier.value = step;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _stepNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    final baseColor = widget.baseColor ?? context.colors.surfaceStrong;
    final highlightColor = widget.highlightColor ?? context.colors.surface;

    return RepaintBoundary(
      child: ValueListenableBuilder<int>(
        valueListenable: _stepNotifier,
        builder: (context, step, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final progress = step / _quantizedSteps;
            return LinearGradient(
              begin: const Alignment(-2.0, -0.3),
              end: const Alignment(2.0, 0.3),
              stops: const [0.0, 0.45, 0.55, 1.0],
              colors: [baseColor, highlightColor, highlightColor, baseColor],
              transform: _SlidingGradientTransform(slidePercent: progress),
            ).createShader(bounds);
          },
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(
        bounds.width * (slidePercent * 2 - 1),
        0.0,
        0.0,
      );
}

/// A generic placeholder rectangle for building custom skeletons.
class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.color,
    super.key,
  });

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.colors.surfaceStrong;
    final effectiveRadius = shape == BoxShape.circle
        ? null
        : (borderRadius ?? context.radius.xsBorder);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: effectiveColor,
        shape: shape,
        borderRadius: effectiveRadius,
      ),
    );
  }
}

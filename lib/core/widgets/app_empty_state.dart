import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';

// ponytail: reusable animated empty state widget with floating glow and smooth entrance
class AppEmptyState extends StatefulWidget {
  const AppEmptyState({
    required this.title,
    super.key,
    this.description,
    this.actionLabel,
    this.onActionTap,
    this.secondaryActionLabel,
    this.onSecondaryActionTap,
    this.icon,
    this.iconWidget,
    this.iconColor,
    this.badgeColor,
    this.padding,
  });

  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryActionTap;
  final IconData? icon;
  final Widget? iconWidget;
  final Color? iconColor;
  final Color? badgeColor;
  final EdgeInsetsGeometry? padding;

  @override
  State<AppEmptyState> createState() => _AppEmptyStateState();
}

class _AppEmptyStateState extends State<AppEmptyState>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _entranceController;

  late final Animation<Offset> _floatAnimation;
  late final Animation<double> _outerPulseScaleAnimation;
  late final Animation<double> _innerPulseScaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    unawaited(_pulseController.repeat(reverse: true));

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    final pulseCurve = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    _floatAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -0.08),
    ).animate(pulseCurve);

    _outerPulseScaleAnimation = Tween<double>(
      begin: 0.96 * 1.25,
      end: 1.04 * 1.25,
    ).animate(pulseCurve);

    _innerPulseScaleAnimation = Tween<double>(
      begin: 0.96 * 1.1,
      end: 1.04 * 1.1,
    ).animate(pulseCurve);

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );

    unawaited(_entranceController.forward());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.iconColor ?? context.colors.primary;

    return Padding(
      padding: widget.padding ?? EdgeInsets.all(context.spacing.xl),
      child: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                RepaintBoundary(
                  child: SlideTransition(
                    position: _floatAnimation,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer glowing ring
                        ScaleTransition(
                          scale: _outerPulseScaleAnimation,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primaryColor.withValues(alpha: 0.06),
                            ),
                          ),
                        ),
                        // Inner glowing ring
                        ScaleTransition(
                          scale: _innerPulseScaleAnimation,
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primaryColor.withValues(alpha: 0.12),
                            ),
                          ),
                        ),
                        // Center badge
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.badgeColor ?? context.colors.surface,
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withValues(alpha: 0.18),
                                blurRadius: 18,
                                spreadRadius: 2,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child:
                                widget.iconWidget ??
                                Icon(
                                  widget.icon ?? Icons.inbox_outlined,
                                  size: 34,
                                  color: primaryColor,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.title.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: context.typography.h3.copyWith(
                    color: context.colors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.description != null &&
                    widget.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.description!,
                    textAlign: TextAlign.center,
                    style: context.typography.bodySmall.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
                if (widget.actionLabel != null &&
                    widget.onActionTap != null) ...[
                  const SizedBox(height: 24),
                  AppButton(
                    text: widget.actionLabel!,
                    onPressed: widget.onActionTap,
                    isFullWidth: false,
                  ),
                ],
                if (widget.secondaryActionLabel != null &&
                    widget.onSecondaryActionTap != null) ...[
                  const SizedBox(height: 12),
                  AppButton(
                    text: widget.secondaryActionLabel!,
                    onPressed: widget.onSecondaryActionTap,
                    variant: AppButtonVariant.outline,
                    isFullWidth: false,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    required this.orderNumber,
    required this.orderDate,
    required this.statusLabel,
    required this.statusColor,
    required this.statusIcon,
    required this.stepKey,
    this.isSkeleton = false,
    this.onTap,
    super.key,
  });

  final String orderNumber;
  final String orderDate;
  final String statusLabel;
  final Color statusColor;
  final IconData statusIcon;
  final OrderStepKey stepKey;
  final bool isSkeleton;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final cleanNumber = orderNumber.replaceFirst(RegExp('^#+'), '');
    final subtitle = OrderStatusHelper.stepSubtitleL10n(
      stepKey,
      context.l10n,
    );

    return Semantics(
      button: onTap != null && !isSkeleton,
      label:
          '${context.l10n.order_number_text} $cleanNumber, $statusLabel, $orderDate',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: context.radius.mdBorder,
          border: Border.all(color: context.colors.border),
          boxShadow: isDark ? context.shadows.cardDark : context.shadows.subtle,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: context.radius.mdBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isSkeleton ? null : onTap,
            child: Padding(
              padding: EdgeInsets.all(context.spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  '#$cleanNumber',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.typography.titleMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: context.colors.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (!isSkeleton)
                              _CopyOrderButton(cleanNumber: cleanNumber),
                          ],
                        ),
                      ),
                      SizedBox(width: context.spacing.xs),
                      _OrderStatusPill(
                        label: statusLabel,
                        color: statusColor,
                        icon: statusIcon,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  SizedBox(height: context.spacing.xxs),
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.calendar_today_outlined,
                          size: context.sizes.iconSm,
                          color: context.colors.textSecondary,
                        ),
                      ),
                      SizedBox(width: context.spacing.xxs + 2),
                      Expanded(
                        child: Text(
                          orderDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.spacing.sm),
                  _OrderMiniProgressBar(
                    stepKey: stepKey,
                    statusColor: statusColor,
                  ),
                  SizedBox(height: context.spacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.caption.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(width: context.spacing.xs),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.order_details_text,
                            style: context.typography.caption.copyWith(
                              color: context.colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          ExcludeSemantics(
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyOrderButton extends StatelessWidget {
  const _CopyOrderButton({required this.cleanNumber});

  final String cleanNumber;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.copy_order_number_text,
    constraints: BoxConstraints(
      minWidth: context.sizes.minTouchTarget,
      minHeight: context.sizes.minTouchTarget,
    ),
    padding: EdgeInsets.zero,
    visualDensity: VisualDensity.compact,
    icon: Icon(
      Icons.copy_rounded,
      size: 16,
      color: context.colors.textSecondary,
    ),
    onPressed: () async {
      unawaited(HapticFeedback.lightImpact());
      await Clipboard.setData(ClipboardData(text: cleanNumber));
      if (context.mounted) {
        CustomSnackBar.show(
          context,
          context.l10n.order_number_copied_text,
        );
      }
    },
  );
}

class _OrderStatusPill extends StatelessWidget {
  const _OrderStatusPill({
    required this.label,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  final String label;
  final Color color;
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: isDark ? 0.18 : 0.10),
      borderRadius: context.radius.pillBorder,
      border: Border.all(
        color: color.withValues(alpha: isDark ? 0.36 : 0.24),
      ),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.sm,
        vertical: context.spacing.xxs + 1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 14, color: color),
          ),
          SizedBox(width: context.spacing.xxs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.typography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _OrderMiniProgressBar extends StatelessWidget {
  const _OrderMiniProgressBar({
    required this.stepKey,
    required this.statusColor,
  });

  final OrderStepKey stepKey;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    final totalSteps = OrderStatusHelper.normalFlowSteps.length;
    final isCancelled = stepKey == OrderStepKey.cancelled;
    final completedSteps = isCancelled
        ? 0
        : OrderStatusHelper.completedStepsCount(stepKey.name);

    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < totalSteps; i++) ...[
            Expanded(
              child: SizedBox(
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isCancelled
                        ? statusColor.withValues(alpha: 0.65)
                        : (i < completedSteps
                              ? statusColor
                              : context.colors.border),
                    borderRadius: context.radius.pillBorder,
                  ),
                ),
              ),
            ),
            if (i < totalSteps - 1) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

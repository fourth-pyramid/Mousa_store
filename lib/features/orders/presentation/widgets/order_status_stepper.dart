import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';

enum OrderStepVisualState { completed, current, upcoming, cancelled }

class OrderStepData {
  const OrderStepData({
    required this.key,
    required this.visualState,
    this.isCurrent = false,
    this.isMutedCompleted = false,
    this.customLabel,
  });

  final OrderStepKey key;
  final OrderStepVisualState visualState;
  final bool isCurrent;
  final bool isMutedCompleted;
  final String? customLabel;
}

class OrderStatusStepper extends StatelessWidget {
  const OrderStatusStepper({
    required this.status,
    this.paymentStatus,
    super.key,
  });

  final String status;
  final String? paymentStatus;

  static List<OrderStepData> resolveSteps({
    required String status,
    String? paymentStatus,
  }) {
    final resolved = OrderStatusHelper.resolveStepKey(status);

    if (resolved == OrderStepKey.cancelled) {
      final isPaid = (paymentStatus ?? '').trim().toLowerCase() == 'paid';
      return <OrderStepData>[
        const OrderStepData(
          key: OrderStepKey.pending,
          visualState: OrderStepVisualState.completed,
          isMutedCompleted: true,
        ),
        if (isPaid)
          const OrderStepData(
            key: OrderStepKey.paid,
            visualState: OrderStepVisualState.completed,
            isMutedCompleted: true,
          ),
        OrderStepData(
          key: OrderStepKey.cancelled,
          visualState: OrderStepVisualState.cancelled,
          isCurrent: true,
          customLabel: status,
        ),
      ];
    }

    final activeIndex = OrderStatusHelper.normalFlowSteps.indexOf(resolved);
    return List<OrderStepData>.generate(
      OrderStatusHelper.normalFlowSteps.length,
      (index) {
        final step = OrderStatusHelper.normalFlowSteps[index];
        if (index < activeIndex) {
          return OrderStepData(
            key: step,
            visualState: OrderStepVisualState.completed,
          );
        }
        if (index == activeIndex) {
          return OrderStepData(
            key: step,
            visualState: resolved == OrderStepKey.completed
                ? OrderStepVisualState.completed
                : OrderStepVisualState.current,
            isCurrent: true,
          );
        }
        return OrderStepData(
          key: step,
          visualState: OrderStepVisualState.upcoming,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final steps = resolveSteps(
      status: status,
      paymentStatus: paymentStatus,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: context.radius.mdBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: _HorizontalStepItem(
                  key: Key('order_step_${steps[i].key.name}'),
                  step: steps[i],
                  isFirst: i == 0,
                  nextStep: i < steps.length - 1 ? steps[i + 1] : null,
                  isAr: isAr,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalStepItem extends StatelessWidget {
  const _HorizontalStepItem({
    required this.step,
    required this.isFirst,
    required this.nextStep,
    required this.isAr,
    super.key,
  });

  final OrderStepData step;
  final bool isFirst;
  final OrderStepData? nextStep;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final stepLabel = OrderStatusHelper.label(
      step.customLabel ?? step.key.name,
      isAr: isAr,
    );
    final stateDescription = _resolveStateDescription(context);
    final isLast = nextStep == null;
    final showTransitionDot =
        step.isCurrent &&
        step.visualState == OrderStepVisualState.current &&
        nextStep?.visualState == OrderStepVisualState.upcoming;

    return Semantics(
      container: true,
      label: '$stepLabel — $stateDescription',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  child: isFirst
                      ? const SizedBox.shrink()
                      : _ConnectorSegment(
                          color: _segmentColorForTarget(context, step),
                          height: _segmentHeightForTarget(step),
                        ),
                ),
                _HorizontalStepNode(step: step),
                Expanded(
                  child: isLast
                      ? const SizedBox.shrink()
                      : _ConnectorSegment(
                          color: _segmentColorForTarget(context, nextStep!),
                          height: _segmentHeightForTarget(nextStep!),
                          showStartDot: showTransitionDot,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              stepLabel,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.typography.caption.copyWith(
                fontSize: 12,
                fontWeight: _labelFontWeight(),
                color: _labelColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _segmentColorForTarget(BuildContext context, OrderStepData target) {
    if (target.visualState == OrderStepVisualState.cancelled) {
      return context.colors.error.withValues(alpha: 0.65);
    }
    if ((target.visualState == OrderStepVisualState.completed &&
            !target.isMutedCompleted) ||
        target.visualState == OrderStepVisualState.current) {
      return context.colors.primary;
    }
    return context.colors.border;
  }

  double _segmentHeightForTarget(OrderStepData target) {
    if (target.visualState == OrderStepVisualState.cancelled) {
      return 2.5;
    }
    if ((target.visualState == OrderStepVisualState.completed &&
            !target.isMutedCompleted) ||
        target.visualState == OrderStepVisualState.current) {
      return 3.0;
    }
    return 2.0;
  }

  FontWeight _labelFontWeight() {
    if (step.visualState == OrderStepVisualState.cancelled || step.isCurrent) {
      return FontWeight.w700;
    }
    if (step.visualState == OrderStepVisualState.completed &&
        !step.isMutedCompleted) {
      return FontWeight.w600;
    }
    return FontWeight.w500;
  }

  Color _labelColor(BuildContext context) {
    if (step.visualState == OrderStepVisualState.cancelled) {
      return context.colors.error;
    }
    if (step.isCurrent ||
        (step.visualState == OrderStepVisualState.completed &&
            !step.isMutedCompleted)) {
      return context.colors.textPrimary;
    }
    return context.colors.textMuted;
  }

  String _resolveStateDescription(BuildContext context) {
    switch (step.visualState) {
      case OrderStepVisualState.completed:
        return context.l10n.order_step_completed_text;
      case OrderStepVisualState.current:
        return context.l10n.order_step_current_text;
      case OrderStepVisualState.cancelled:
        return context.l10n.order_step_cancelled_text;
      case OrderStepVisualState.upcoming:
        return context.l10n.order_step_upcoming_text;
    }
  }
}

class _ConnectorSegment extends StatelessWidget {
  const _ConnectorSegment({
    required this.color,
    required this.height,
    this.showStartDot = false,
  });

  final Color color;
  final double height;
  final bool showStartDot;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (showStartDot)
        SizedBox(
          width: 4,
          height: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.primary,
            ),
          ),
        ),
      Expanded(
        child: SizedBox(
          height: height,
          child: ColoredBox(color: color),
        ),
      ),
    ],
  );
}

class _HorizontalStepNode extends StatelessWidget {
  const _HorizontalStepNode({required this.step});

  final OrderStepData step;

  @override
  Widget build(BuildContext context) {
    final isUpcomingOrMuted =
        step.visualState == OrderStepVisualState.upcoming ||
        step.isMutedCompleted;
    final isCancelled = step.visualState == OrderStepVisualState.cancelled;
    final iconData = isCancelled
        ? Icons.cancel_outlined
        : OrderStatusHelper.icon(step.key.name);

    if (isUpcomingOrMuted) {
      return SizedBox(
        width: 42,
        height: 42,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colors.surfaceStrong,
          ),
          child: Center(
            child: ExcludeSemantics(
              child: Icon(
                iconData,
                size: 20,
                color: context.colors.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    final circleColor = isCancelled
        ? context.colors.error
        : context.colors.primary;
    final iconColor = isCancelled
        ? context.colors.onError
        : context.colors.onPrimary;

    final innerCircle = SizedBox(
      width: 42,
      height: 42,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: circleColor,
        ),
        child: Center(
          child: ExcludeSemantics(
            child: Icon(iconData, size: 20, color: iconColor),
          ),
        ),
      ),
    );

    if (step.isCurrent) {
      return SizedBox(
        width: 48,
        height: 48,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCancelled
                ? context.colors.error.withValues(alpha: 0.16)
                : context.colors.primary.withValues(alpha: 0.14),
          ),
          child: Center(child: innerCircle),
        ),
      );
    }

    return innerCircle;
  }
}

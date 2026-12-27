import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

enum OrderStepKey { pending, paid, processing, completed, cancelled }

enum OrderStatusFilter { all, active, completed, cancelled }

class OrderStatusHelper {
  const OrderStatusHelper._();

  static const List<OrderStepKey> normalFlowSteps = <OrderStepKey>[
    OrderStepKey.pending,
    OrderStepKey.paid,
    OrderStepKey.processing,
    OrderStepKey.completed,
  ];

  static OrderStepKey resolveStepKey(String status) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
      case 'unpaid':
        return OrderStepKey.pending;
      case 'paid':
      case 'confirmed':
        return OrderStepKey.paid;
      case 'processing':
      case 'shipped':
        return OrderStepKey.processing;
      case 'completed':
      case 'delivered':
        return OrderStepKey.completed;
      case 'cancelled':
      case 'canceled':
      case 'failed':
      case 'refunded':
        return OrderStepKey.cancelled;
      default:
        return OrderStepKey.pending;
    }
  }

  static String labelL10n(String status, AppLocalizations l10n) =>
      switch (status.trim().toLowerCase()) {
        'pending' => l10n.order_status_pending_text,
        'paid' => l10n.order_status_paid_text,
        'unpaid' => l10n.order_status_unpaid_text,
        'confirmed' => l10n.order_status_confirmed_text,
        'processing' => l10n.order_status_processing_text,
        'shipped' => l10n.order_status_shipped_text,
        'delivered' => l10n.order_status_delivered_text,
        'completed' => l10n.order_status_completed_text,
        'cancelled' || 'canceled' => l10n.order_status_cancelled_text,
        'failed' => l10n.order_status_failed_text,
        'refunded' => l10n.order_status_refunded_text,
        _ => status,
      };

  static String label(String status, {required bool isAr}) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return isAr ? 'قيد الانتظار' : 'Pending';
      case 'paid':
        return isAr ? 'مدفوع' : 'Paid';
      case 'unpaid':
        return isAr ? 'غير مدفوع' : 'Unpaid';
      case 'confirmed':
        return isAr ? 'تم التأكيد' : 'Confirmed';
      case 'processing':
        return isAr ? 'قيد التجهيز' : 'Processing';
      case 'shipped':
        return isAr ? 'تم الشحن' : 'Shipped';
      case 'delivered':
        return isAr ? 'تم التوصيل' : 'Delivered';
      case 'completed':
        return isAr ? 'مكتمل' : 'Completed';
      case 'cancelled':
      case 'canceled':
        return isAr ? 'ملغي' : 'Cancelled';
      case 'failed':
        return isAr ? 'فشل الدفع' : 'Payment Failed';
      case 'refunded':
        return isAr ? 'مسترجع' : 'Refunded';
      default:
        return status;
    }
  }

  static Color color(String status, BuildContext context) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return context.colors.pending;
      case 'paid':
      case 'delivered':
      case 'completed':
        return context.colors.success;
      case 'unpaid':
        return context.colors.warning;
      case 'confirmed':
      case 'processing':
      case 'shipped':
        return context.colors.info;
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return context.colors.error;
      case 'refunded':
        return context.colors.secondary;
      default:
        return context.colors.textMuted;
    }
  }

  static Color onColor(String status, BuildContext context) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
      case 'unpaid':
        return context.colors.onWarning;
      case 'paid':
      case 'delivered':
      case 'completed':
        return context.colors.onSuccess;
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return context.colors.onError;
      case 'confirmed':
      case 'processing':
      case 'shipped':
        return context.colors.onError;
      case 'refunded':
        return context.colors.onSecondary;
      default:
        return context.colors.onError;
    }
  }

  static IconData icon(String status) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
      case 'unpaid':
        return Icons.schedule_rounded;
      case 'paid':
      case 'confirmed':
        return Icons.payments_rounded;
      case 'processing':
      case 'shipped':
        return Icons.inventory_2_rounded;
      case 'completed':
      case 'delivered':
        return Icons.check_circle_outline_rounded;
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return Icons.cancel_outlined;
      case 'refunded':
        return Icons.replay_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  static bool matchesFilter(String status, OrderStatusFilter filter) {
    if (filter == OrderStatusFilter.all) return true;
    final step = resolveStepKey(status);
    return switch (filter) {
      OrderStatusFilter.all => true,
      OrderStatusFilter.active =>
        step == OrderStepKey.pending ||
            step == OrderStepKey.paid ||
            step == OrderStepKey.processing,
      OrderStatusFilter.completed => step == OrderStepKey.completed,
      OrderStatusFilter.cancelled => step == OrderStepKey.cancelled,
    };
  }

  static int completedStepsCount(String status) =>
      switch (resolveStepKey(status)) {
        OrderStepKey.pending => 1,
        OrderStepKey.paid => 2,
        OrderStepKey.processing => 3,
        OrderStepKey.completed => 4,
        OrderStepKey.cancelled => 0,
      };

  static String stepSubtitleL10n(OrderStepKey step, AppLocalizations l10n) =>
      switch (step) {
        OrderStepKey.pending => l10n.order_step_pending_subtitle,
        OrderStepKey.paid => l10n.order_step_paid_subtitle,
        OrderStepKey.processing => l10n.order_step_processing_subtitle,
        OrderStepKey.completed => l10n.order_step_completed_subtitle,
        OrderStepKey.cancelled => l10n.order_step_cancelled_subtitle,
      };

  static String stepSubtitle(OrderStepKey step, {required bool isAr}) {
    switch (step) {
      case OrderStepKey.pending:
        return isAr
            ? 'تم استلام طلبك وبانتظار التأكيد'
            : 'Order received and awaiting confirmation';
      case OrderStepKey.paid:
        return isAr
            ? 'تم تأكيد عملية الدفع بنجاح'
            : 'Payment confirmed successfully';
      case OrderStepKey.processing:
        return isAr
            ? 'جاري تجهيز وتغليف طلبك'
            : 'Preparing and packing your order';
      case OrderStepKey.completed:
        return isAr
            ? 'تم تسليم الطلب بنجاح'
            : 'Order delivered and completed';
      case OrderStepKey.cancelled:
        return isAr ? 'تم إلغاء هذا الطلب' : 'This order has been cancelled';
    }
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_chip.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';

class OrderStatusFilterBar extends StatelessWidget {
  const OrderStatusFilterBar({
    required this.selectedFilter,
    required this.totalCount,
    required this.activeCount,
    required this.completedCount,
    required this.cancelledCount,
    required this.onFilterSelected,
    super.key,
  });

  final OrderStatusFilter selectedFilter;
  final int totalCount;
  final int activeCount;
  final int completedCount;
  final int cancelledCount;
  final ValueChanged<OrderStatusFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <_FilterChipItem>[
      _FilterChipItem(
        filter: OrderStatusFilter.all,
        label: l10n.all_tab_text,
        count: totalCount,
      ),
      _FilterChipItem(
        filter: OrderStatusFilter.active,
        label: l10n.orders_filter_active_text,
        count: activeCount,
      ),
      _FilterChipItem(
        filter: OrderStatusFilter.completed,
        label: l10n.orders_filter_completed_text,
        count: completedCount,
      ),
      _FilterChipItem(
        filter: OrderStatusFilter.cancelled,
        label: l10n.orders_filter_cancelled_text,
        count: cancelledCount,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: context.spacing.md),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Semantics(
              selected: selectedFilter == items[i].filter,
              button: true,
              child: AppChip(
                key: Key('orders_filter_${items[i].filter.name}'),
                label: items[i].label,
                badge: '${items[i].count}',
                isSelected: selectedFilter == items[i].filter,
                onTap: () => onFilterSelected(items[i].filter),
              ),
            ),
            if (i < items.length - 1) SizedBox(width: context.spacing.xs),
          ],
        ],
      ),
    );
  }
}

class _FilterChipItem {
  const _FilterChipItem({
    required this.filter,
    required this.label,
    required this.count,
  });

  final OrderStatusFilter filter;
  final String label;
  final int count;
}

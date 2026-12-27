import 'dart:async';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';

class OrderSectionHeader extends StatelessWidget {
  const OrderSectionHeader({
    required this.icon,
    required this.title,
    this.count,
    super.key,
  });

  final IconData icon;
  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ExcludeSemantics(
        child: Icon(icon, size: 20, color: context.colors.textPrimary),
      ),
      SizedBox(width: context.spacing.xs),
      Expanded(
        child: Text(
          title,
          style: context.typography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      if (count != null)
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surfaceStrong,
            borderRadius: context.radius.pillBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: Text(
              '$count',
              style: context.typography.caption.copyWith(
                color: context.colors.textPrimary,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
    ],
  );
}

class OrderHeaderCard extends StatelessWidget {
  static final _dateFormats = <String, DateFormat>{};
  static DateFormat _dateFormat(String locale) =>
      _dateFormats.putIfAbsent(locale, () => DateFormat('yyyy-MM-dd', locale));

  const OrderHeaderCard({
    required this.order,
    required this.cleanOrderNumber,
    required this.totalQuantity,
    super.key,
  });

  final OrderDetail order;
  final String cleanOrderNumber;
  final int totalQuantity;

  @override
  Widget build(BuildContext context) {
    final formattedDate = _dateFormat(
      Localizations.localeOf(context).toString(),
    ).format(order.createdAt);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: context.radius.mdBorder,
      ),
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.order_number_text,
              style: context.typography.bodySmall.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        '#$cleanOrderNumber',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('copy_order_number_button'),
                  tooltip: context.l10n.copy_order_number_text,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: context.colors.textSecondary,
                  ),
                  onPressed: () async {
                    unawaited(HapticFeedback.lightImpact());
                    await Clipboard.setData(
                      ClipboardData(text: cleanOrderNumber),
                    );
                    if (context.mounted) {
                      CustomSnackBar.show(
                        context,
                        context.l10n.order_number_copied_text,
                      );
                    }
                  },
                ),
              ],
            ),
            const Divider(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _MetaChip(
                  icon: Icons.calendar_today_outlined,
                  label: '${context.l10n.order_date_text}: $formattedDate',
                ),
                _MetaChip(
                  icon: Icons.shopping_bag_outlined,
                  label: context.l10n.items_count_label(totalQuantity),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: Icon(icon, size: 15, color: context.colors.textSecondary),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          label,
          style: context.typography.bodySmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ),
    ],
  );
}

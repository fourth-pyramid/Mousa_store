import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';

class AppPrice extends StatelessWidget {
  const AppPrice({
    required this.price,
    super.key,
    this.originalPrice,
    this.currency = 'EGP',
    this.isLarge = false,
  });

  final num price;
  final num? originalPrice;
  final String currency;
  final bool isLarge;

  static final NumberFormat _formatter = NumberFormat('#,##0');

  @override
  Widget build(BuildContext context) {
    final textPrimary = context.colors.textPrimary;
    final textMuted = context.colors.textSecondary;

    final original = originalPrice;
    final hasDiscount = original != null && original > price;
    const tabular = [FontFeature.tabularFigures()];

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '$currency ${_formatter.format(price)}',
          style: isLarge
              ? context.typography.titleLarge.copyWith(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                  fontFeatures: tabular,
                )
              : context.typography.body.copyWith(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                  fontFeatures: tabular,
                ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 8),
          Text(
            '$currency ${_formatter.format(original)}',
            style:
                (isLarge
                        ? context.typography.body
                        : context.typography.bodySmall)
                    .copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: textMuted,
                      fontFeatures: tabular,
                    ),
          ),
        ],
      ],
    );
  }
}

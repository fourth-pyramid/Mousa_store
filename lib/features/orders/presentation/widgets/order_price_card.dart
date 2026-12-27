import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_header_card.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

class OrderPriceCard extends StatelessWidget {
  const OrderPriceCard({
    required this.subtotal,
    required this.shipping,
    required this.discount,
    required this.tax,
    required this.localizations,
    this.couponCode,
    this.apiTotal,
    super.key,
  });

  final double subtotal;
  final double shipping;
  final double discount;
  final double tax;
  final String? couponCode;
  final double? apiTotal;
  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) => DecoratedBox(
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
          OrderSectionHeader(
            icon: Icons.receipt_outlined,
            title: localizations.price_summary_text,
          ),
          SizedBox(height: context.spacing.md),
          _OrderPriceSection(
            subtotal: subtotal,
            shipping: shipping,
            discount: discount,
            tax: tax,
            couponCode: couponCode,
            apiTotal: apiTotal,
            localizations: localizations,
          ),
        ],
      ),
    ),
  );
}

class _OrderPriceSection extends StatelessWidget {
  const _OrderPriceSection({
    required this.subtotal,
    required this.shipping,
    required this.discount,
    required this.tax,
    required this.localizations,
    this.couponCode,
    this.apiTotal,
  });

  final double subtotal;
  final double shipping;
  final double discount;
  final double tax;
  final String? couponCode;
  final double? apiTotal;
  final AppLocalizations localizations;

  String _fmt(double v) => v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);

  @override
  Widget build(BuildContext context) {
    final computedTotal =
        (subtotal - discount).clamp(0.0, double.infinity) + shipping + tax;
    final total = (apiTotal != null && apiTotal! > 0)
        ? apiTotal!
        : computedTotal;
    final hasCoupon = couponCode != null && couponCode!.trim().isNotEmpty;

    return Column(
      children: [
        _OrderPriceItem(
          label: localizations.subtotal_text,
          value: _fmt(subtotal),
          localizations: localizations,
        ),
        if (discount > 0)
          _OrderPriceItem(
            label: context.l10n.discount_text,
            value: '-${_fmt(discount)}',
            localizations: localizations,
            valueColor: context.colors.success,
          ),
        if (hasCoupon)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.coupon_code_text,
                  style: context.typography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surfaceStrong,
                      borderRadius: context.radius.xsBorder,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: Text(
                        couponCode!,
                        style: context.typography.caption.copyWith(
                          color: context.colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        _OrderPriceItem(
          label: localizations.shipping_text,
          value: _fmt(shipping),
          localizations: localizations,
        ),
        if (tax > 0)
          _OrderPriceItem(
            label: context.l10n.tax_text,
            value: _fmt(tax),
            localizations: localizations,
          ),
        const Divider(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                localizations.total_text,
                style: context.typography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_fmt(total)} ${localizations.currency_text}',
              style: context.typography.price.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OrderPriceItem extends StatelessWidget {
  const _OrderPriceItem({
    required this.label,
    required this.value,
    required this.localizations,
    this.valueColor,
  });

  final String label;
  final String value;
  final AppLocalizations localizations;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: context.typography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$value ${localizations.currency_text}',
          style: context.typography.body.copyWith(
            fontWeight: FontWeight.w500,
            color: valueColor ?? context.colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

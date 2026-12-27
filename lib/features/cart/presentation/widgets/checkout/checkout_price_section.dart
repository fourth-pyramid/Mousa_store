import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';

class CheckoutPriceSection extends StatelessWidget {
  const CheckoutPriceSection({
    required this.fallbackTotalPrice,
    required this.fallbackItems,
    super.key,
  });

  final String fallbackTotalPrice;
  final List<CartItem> fallbackItems;

  String _formatAmount(double value) =>
      value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 20,
              color: context.colors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              context.l10n.prices_text,
              style: context.typography.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: context.radius.mdBorder,
            border: Border.all(color: context.colors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<CartBloc, CartState>(
              builder: (context, cartState) {
                final liveItems =
                    (cartState.cart != null && cartState.cart!.items.isNotEmpty)
                    ? cartState.cart!.items
                    : fallbackItems;

                final subtotalBeforeDiscount = liveItems.isNotEmpty
                    ? liveItems.fold<double>(
                        0.0,
                        (sum, item) => sum + item.subtotalBeforeDiscount,
                      )
                    : (double.tryParse(fallbackTotalPrice) ?? 0.0);

                final offersDiscount = liveItems.fold<double>(
                  0.0,
                  (sum, item) => sum + item.offerDiscountAmount,
                );

                return BlocBuilder<CheckoutBloc, CheckoutState>(
                  builder: (context, state) {
                    final shipping = state.selectedShipping?.shipping ?? 0.0;
                    final tax = state.taxAmount;
                    final couponDiscount =
                        state.appliedCoupon?.discountAmount ?? 0.0;
                    final baseAfterDiscounts =
                        (subtotalBeforeDiscount -
                                offersDiscount -
                                couponDiscount)
                            .clamp(0.0, double.infinity);
                    final finalTotal = baseAfterDiscounts + shipping + tax;
                    final estimatedDays = state.selectedShipping?.estimatedDays;

                    return Column(
                      children: [
                        _CheckoutPriceRow(
                          label: context.l10n.price_before_shipping_text,
                          value:
                              '${_formatAmount(subtotalBeforeDiscount)} ${context.l10n.egp_text}',
                        ),
                        if (offersDiscount > 0) ...[
                          const SizedBox(height: 8),
                          _CheckoutPriceRow(
                            label: context.l10n.offers_discount_text,
                            value:
                                '-${_formatAmount(offersDiscount)} ${context.l10n.egp_text}',
                            valueColor: context.colors.success,
                          ),
                        ],
                        if (couponDiscount > 0) ...[
                          const SizedBox(height: 8),
                          _CheckoutPriceRow(
                            label: context.l10n.coupon_discount_text,
                            value:
                                '-${_formatAmount(couponDiscount)} ${context.l10n.egp_text}',
                            valueColor: context.colors.success,
                          ),
                        ],
                        const SizedBox(height: 10),
                        _CheckoutPriceRow(
                          label: context.l10n.shipping_fee_text,
                          isLoading:
                              state.shippingFeeStatus == RequestStatus.loading,
                          value:
                              '${_formatAmount(shipping)} ${context.l10n.egp_text}',
                        ),
                        if (estimatedDays != null &&
                            estimatedDays.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _CheckoutPriceRow(
                            label: isAr
                                ? 'مدة التوصيل المتوقعة'
                                : 'Estimated Delivery',
                            value: isAr
                                ? '$estimatedDays أيام عمل'
                                : '$estimatedDays business days',
                          ),
                        ],
                        if (tax > 0) ...[
                          const SizedBox(height: 8),
                          _CheckoutPriceRow(
                            label: state.taxRate > 0
                                ? (isAr
                                      ? 'الضريبة (${_formatAmount(state.taxRate)}%)'
                                      : 'Tax (${_formatAmount(state.taxRate)}%)')
                                : context.l10n.tax_text,
                            value:
                                '${_formatAmount(tax)} ${context.l10n.egp_text}',
                          ),
                        ],
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(
                            height: 1,
                            color: context.colors.border,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              context.l10n.total_price_text,
                              style: context.typography.titleMedium,
                            ),
                            Text(
                              '${_formatAmount(finalTotal)} ${context.l10n.egp_text}',
                              style: context.typography.titleMedium.copyWith(
                                color: context.colors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckoutPriceRow extends StatelessWidget {
  const _CheckoutPriceRow({
    required this.label,
    required this.value,
    this.isLoading = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isLoading;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: context.typography.body),
      if (isLoading)
        const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      else
        Text(
          value,
          style: context.typography.body.copyWith(color: valueColor),
        ),
    ],
  );
}

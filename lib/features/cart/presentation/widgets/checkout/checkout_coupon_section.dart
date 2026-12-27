import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';

class CheckoutCouponSection extends StatelessWidget {
  const CheckoutCouponSection({
    required this.controller,
    required this.onApply,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (prev, curr) =>
          prev.couponStatus != curr.couponStatus ||
          prev.appliedCoupon != curr.appliedCoupon ||
          prev.couponErrorMessage != curr.couponErrorMessage,
      builder: (context, state) {
        final isLoading = state.couponStatus == RequestStatus.loading;
        final applied = state.appliedCoupon;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 20,
                  color: context.colors.textPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  context.l10n.promo_code_text,
                  style: context.typography.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomFormField(
                    controller: controller,
                    hint: context.l10n.enter_coupon_code_text,
                    textDirection: TextDirection.ltr,
                    prefixIcon: Icon(
                      Icons.confirmation_number_outlined,
                      size: 20,
                      color: context.colors.textSecondary,
                    ),
                    validator: (_) => null,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : (applied != null
                              ? () {
                                  controller.clear();
                                  context.read<CheckoutBloc>().add(
                                    const CheckoutEvent.couponRemoved(),
                                  );
                                }
                              : onApply),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: applied != null
                          ? context.colors.error
                          : context.colors.primary,
                      foregroundColor: context.colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: context.radius.smBorder,
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            applied != null
                                ? context.l10n.remove_text
                                : context.l10n.apply_text,
                          ),
                  ),
                ),
              ],
            ),
            if (state.couponErrorMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                state.couponErrorMessage!,
                style: context.typography.bodySmall.copyWith(
                  color: context.colors.error,
                ),
              ),
            ],
            if (applied != null) ...[
              const SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.success.withValues(alpha: 0.1),
                  borderRadius: context.radius.smBorder,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: context.colors.success,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'تم تطبيق الكود ${applied.code} (خصم ${applied.discountAmount.toStringAsFixed(2)} ${context.l10n.egp_text})'
                              : 'Applied ${applied.code} (-${applied.discountAmount.toStringAsFixed(2)} ${context.l10n.egp_text})',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

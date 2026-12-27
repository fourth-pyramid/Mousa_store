// ignore_for_file: deprecated_member_use // Compatibility with custom Radio styling

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CheckoutPaymentMethodSection extends StatelessWidget {
  const CheckoutPaymentMethodSection({super.key});

  IconData _methodIcon(String code) => switch (code.toLowerCase()) {
    'cash' => Icons.payments_outlined,
    'credit_card' => Icons.credit_card_rounded,
    'vodafone_cash' => Icons.phone_android_rounded,
    'fawry' => Icons.receipt_long_rounded,
    'valu' || 'sympl' => Icons.calendar_month_rounded,
    _ => Icons.payment_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (prev, curr) =>
          prev.paymentMethodsStatus != curr.paymentMethodsStatus ||
          prev.paymentMethods != curr.paymentMethods ||
          prev.selectedPaymentMethod != curr.selectedPaymentMethod,
      builder: (context, state) {
        final methods = state.paymentMethods;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.payment_outlined,
                  size: 20,
                  color: context.colors.textPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  context.l10n.payment_method_text,
                  style: context.typography.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (state.paymentMethodsStatus == RequestStatus.loading &&
                methods.isEmpty)
              AppSkeletonizer(
                child: Column(
                  children: List<Widget>.generate(
                    2,
                    (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: context.radius.mdBorder,
                          border: Border.all(color: context.colors.border),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              const Bone.circle(size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Payment Method',
                                      style: context.typography.body,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Method description text',
                                      style: context.typography.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else if (methods.isEmpty)
              Text(
                context.l10n.cash_on_delivery_text,
                style: context.typography.body,
              )
            else
              ...methods.map((method) {
                final isSelected = state.selectedPaymentMethod == method.code;
                final description = method.localizedDescription(lang);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => context.read<CheckoutBloc>().add(
                      CheckoutEvent.paymentMethodSelected(method.code),
                    ),
                    borderRadius: context.radius.mdBorder,
                    child: AnimatedContainer(
                      duration: context.durations.fast,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.colors.surfaceStrong
                            : context.colors.surface,
                        borderRadius: context.radius.mdBorder,
                        border: Border.all(
                          color: isSelected
                              ? context.colors.primary
                              : context.colors.border,
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Radio<String>(
                            value: method.code,
                            groupValue: state.selectedPaymentMethod,
                            onChanged: (val) {
                              if (val != null) {
                                context.read<CheckoutBloc>().add(
                                  CheckoutEvent.paymentMethodSelected(val),
                                );
                              }
                            },
                            activeColor: context.colors.primary,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            _methodIcon(method.code),
                            size: 20,
                            color: isSelected
                                ? context.colors.primary
                                : context.colors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  method.localizedName(lang),
                                  style: context.typography.body.copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                ),
                                if (description != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    description,
                                    style: context.typography.caption.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

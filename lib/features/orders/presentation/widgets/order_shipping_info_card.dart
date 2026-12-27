import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/presentation/utils/order_status_helper.dart';
import 'package:mousa_store/features/orders/presentation/widgets/order_header_card.dart';

class OrderShippingInfoCard extends StatelessWidget {
  const OrderShippingInfoCard({required this.order, super.key});

  final OrderDetail order;

  @override
  Widget build(BuildContext context) {
    final phone = order.userPhone.startsWith('+20')
        ? order.userPhone.replaceFirst('+2', '')
        : order.userPhone;
    final hasPaymentStatus =
        order.paymentStatus != null && order.paymentStatus!.isNotEmpty;
    final hasPaymentMethod =
        order.paymentMethod != null && order.paymentMethod!.isNotEmpty;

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
            OrderSectionHeader(
              icon: Icons.local_shipping_outlined,
              title: context.l10n.shipping_address_text,
            ),
            SizedBox(height: context.spacing.md),
            _OrderInfoTile(
              icon: Icons.person_outline_rounded,
              label: context.l10n.recipient_name_text,
              value: order.userName,
            ),
            const SizedBox(height: 12),
            _OrderInfoTile(
              icon: Icons.location_on_outlined,
              label: context.l10n.address_text,
              value: order.userAddress,
            ),
            const SizedBox(height: 12),
            _OrderInfoTile(
              icon: Icons.phone_outlined,
              label: context.l10n.phone_text,
              value: phone,
              ltr: true,
            ),
            if (hasPaymentStatus) ...[
              const SizedBox(height: 12),
              _OrderInfoTile(
                icon: Icons.credit_card_outlined,
                label: context.l10n.payment_status_text,
                value: OrderStatusHelper.labelL10n(
                  order.paymentStatus!,
                  context.l10n,
                ),
              ),
            ],
            if (hasPaymentMethod) ...[
              const SizedBox(height: 12),
              _OrderInfoTile(
                icon: Icons.account_balance_wallet_outlined,
                label: context.l10n.payment_method_text,
                value: order.paymentMethod!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderInfoTile extends StatelessWidget {
  const _OrderInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 32,
        height: 32,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surfaceStrong,
            borderRadius: context.radius.xsBorder,
          ),
          child: Center(
            child: ExcludeSemantics(
              child: Icon(
                icon,
                size: 17,
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
      SizedBox(width: context.spacing.sm),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: context.typography.caption.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            if (ltr)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    value,
                    style: context.typography.body.copyWith(
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              )
            else
              Text(
                value,
                style: context.typography.body.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

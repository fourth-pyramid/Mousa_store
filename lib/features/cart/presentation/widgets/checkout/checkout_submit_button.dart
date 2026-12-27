import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/core/widgets/custom_loading_indicator.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';

class CheckoutSubmitButton extends StatelessWidget {
  const CheckoutSubmitButton({
    required this.onOrderSucceeded,
    required this.onSubmit,
    super.key,
  });

  final Future<void> Function() onOrderSucceeded;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CheckoutBloc, CheckoutState>(
        listenWhen: (prev, curr) => prev.checkoutStatus != curr.checkoutStatus,
        listener: (context, state) {
          if (state.checkoutStatus == RequestStatus.success) {
            ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
            unawaited(onOrderSucceeded());
            unawaited(context.read<CartBloc>().getCart(silent: true));

            final payRes = state.payOrderResult;
            final paymentUrl = payRes?.paymentUrl;
            if (paymentUrl != null && paymentUrl.isNotEmpty) {
              context.go(AppRoutes.paymentWebView, extra: paymentUrl);
            } else {
              context.go(
                AppRoutes.orderConfirmation,
                extra: OrderConfirmationArgs(
                  referenceCode: payRes?.referenceCode ?? '',
                  orderId: state.checkoutResult?.orderId,
                  orderNumber: state.checkoutResult?.orderNumber,
                  provider: payRes?.provider,
                  message: state.message,
                ),
              );
            }
          } else if (state.checkoutStatus == RequestStatus.failure) {
            CustomSnackBar.show(
              context,
              state.errorMessage ?? context.l10n.error_occurred_text,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.checkoutStatus == RequestStatus.loading;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                bottom: 12,
                top: 6,
              ),
              child: CustomButton(
                text: isLoading
                    ? const CustomLoadingIndicator()
                    : Text(context.l10n.confirm_order_button_text),
                onPressed: isLoading ? null : onSubmit,
              ),
            ),
          );
        },
      );
}

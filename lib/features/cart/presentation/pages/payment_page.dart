import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebViewPage extends StatefulWidget {
  const PaymentWebViewPage({required this.paymentUrl, super.key});

  final String paymentUrl;

  @override
  State<PaymentWebViewPage> createState() => _PaymentWebViewPageState();
}

class _PaymentWebViewPageState extends State<PaymentWebViewPage> {
  late final WebViewController _controller;
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _hasErrorNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(
      _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            _hasErrorNotifier.value = false;
            _isLoadingNotifier.value = true;
          },
          onPageFinished: (_) => _isLoadingNotifier.value = false,
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) {
              _isLoadingNotifier.value = false;
              _hasErrorNotifier.value = true;
            }
          },
        ),
      ),
    );
    unawaited(_controller.loadRequest(Uri.parse(widget.paymentUrl)));
  }

  void _retry() {
    _hasErrorNotifier.value = false;
    _isLoadingNotifier.value = true;
    unawaited(_controller.loadRequest(Uri.parse(widget.paymentUrl)));
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    _hasErrorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.checkout_text)),
    body: Stack(
      children: [
        WebViewWidget(controller: _controller),
        ValueListenableBuilder<bool>(
          valueListenable: _hasErrorNotifier,
          builder: (context, hasError, _) => hasError
              ? Positioned.fill(
                  child: ColoredBox(
                    color: context.colors.background,
                    child: AppErrorState(onRetry: _retry),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _isLoadingNotifier,
          builder: (context, isLoading, _) => isLoading
              ? Positioned.fill(
                  child: ColoredBox(
                    color: context.colors.background,
                    child: const _PaymentWebViewSkeleton(),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );
}

class OrderConfirmationView extends StatelessWidget {
  const OrderConfirmationView({
    this.referenceCode = '',
    this.orderId,
    this.orderNumber,
    this.provider,
    this.message,
    super.key,
  });

  final String referenceCode;
  final int? orderId;
  final String? orderNumber;
  final String? provider;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final isGuest =
        !getIt.isRegistered<AuthService>() || !getIt<AuthService>().isLoggedIn;
    final cleanOrderNumber = (orderNumber ?? '').replaceFirst(
      RegExp('^#+'),
      '',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.order_confirmation_text),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Icon(
                Icons.check_circle_outline_rounded,
                size: 76,
                color: context.colors.success,
              ),
              const SizedBox(height: 16),
              Text(
                message ??
                    (isAr
                        ? 'تم استلام طلبك بنجاح!'
                        : 'Your order has been placed successfully!'),
                style: context.typography.h2.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (cleanOrderNumber.isNotEmpty) ...[
                const SizedBox(height: 20),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: context.radius.mdBorder,
                    border: Border.all(
                      color: context.colors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          isAr
                              ? 'احتفظ برقم طلبك لمتابعته بسهولة'
                              : 'Keep your order number to track it easily',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: SelectableText(
                            '#$cleanOrderNumber',
                            style: context.typography.h2.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: cleanOrderNumber),
                            );
                            if (context.mounted) {
                              CustomSnackBar.show(
                                context,
                                isAr
                                    ? 'تم نسخ رقم الطلب'
                                    : 'Order number copied',
                              );
                            }
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: Text(
                            context.l10n.copy_order_number_text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (referenceCode.isNotEmpty) ...[
                const SizedBox(height: 16),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: context.radius.mdBorder,
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        if (provider != null && provider!.isNotEmpty) ...[
                          Text(
                            provider!,
                            style: context.typography.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          isAr
                              ? 'الرمز المرجعي للدفع'
                              : 'Payment Reference Code',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: SelectableText(
                            referenceCode,
                            style: context.typography.h2.copyWith(
                              color: context.colors.accent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: referenceCode),
                            );
                            if (context.mounted) {
                              CustomSnackBar.show(
                                context,
                                isAr
                                    ? 'تم نسخ الرمز المرجعي'
                                    : 'Reference code copied',
                              );
                            }
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: Text(context.l10n.copy_code_text),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (isGuest) ...[
                const SizedBox(height: 16),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.06),
                    borderRadius: context.radius.mdBorder,
                    border: Border.all(
                      color: context.colors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Text(
                          isAr
                              ? 'أنشئ حساباً لحفظ عناوينك ومتابعة طلباتك أسرع'
                              : 'Create an account to save your addresses and track your orders faster',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: () {
                            unawaited(
                              context.push(
                                AppRoutes.auth,
                                extra: const AuthArgs(startWithLogin: false),
                              ),
                            );
                          },
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                          label: Text(
                            context.l10n.create_account_text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              if (orderId != null && orderId! > 0) ...[
                CustomButton(
                  text: Text(context.l10n.track_order_text),
                  onPressed: () {
                    context.go(AppRoutes.orderDetailsPath(orderId!));
                  },
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.home),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: BorderSide(color: context.colors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: context.radius.mdBorder,
                  ),
                ),
                child: Text(context.l10n.continue_shopping_text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef PaymentReferenceView = OrderConfirmationView;

class _PaymentWebViewSkeleton extends StatelessWidget {
  const _PaymentWebViewSkeleton();

  @override
  Widget build(BuildContext context) => AppSkeletonizer(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: context.radius.mdBorder,
              border: Border.all(color: context.colors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Amount', style: context.typography.body),
                  Text('1250 EGP', style: context.typography.price),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Card Number', style: context.typography.label),
          const SizedBox(height: 8),
          Bone(
            width: double.infinity,
            height: 50,
            borderRadius: context.radius.smBorder,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Expiry Date', style: context.typography.label),
                    const SizedBox(height: 8),
                    Bone(
                      width: double.infinity,
                      height: 50,
                      borderRadius: context.radius.smBorder,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CVV', style: context.typography.label),
                    const SizedBox(height: 8),
                    Bone(
                      width: double.infinity,
                      height: 50,
                      borderRadius: context.radius.smBorder,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Bone(
            width: double.infinity,
            height: 50,
            borderRadius: context.radius.smBorder,
          ),
        ],
      ),
    ),
  );
}

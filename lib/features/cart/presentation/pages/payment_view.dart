import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/core/widgets/custom_loading_indicator.dart';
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

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(
      _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => _isLoadingNotifier.value = true,
          onPageFinished: (_) => _isLoadingNotifier.value = false,
        ),
      ),
    );
    unawaited(_controller.loadRequest(Uri.parse(widget.paymentUrl)));
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.checkout_text)),
    body: Stack(
      children: [
        WebViewWidget(controller: _controller),
        ValueListenableBuilder<bool>(
          valueListenable: _isLoadingNotifier,
          builder: (context, isLoading, _) => isLoading
              ? const Center(child: CustomLoadingIndicator())
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );
}

class PaymentReferenceView extends StatelessWidget {
  const PaymentReferenceView({
    required this.referenceCode,
    this.orderNumber,
    this.provider,
    this.message,
    super.key,
  });

  final String referenceCode;
  final String? orderNumber;
  final String? provider;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.checkout_text)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                size: 72,
                color: context.colors.success,
              ),
              const SizedBox(height: 16),
              Text(
                message ?? context.l10n.success_text,
                style: context.typography.h2.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (orderNumber != null && orderNumber!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${context.l10n.order_number_text}: $orderNumber',
                  style: context.typography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
              if (provider != null && provider!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  provider!,
                  style: context.typography.bodySmall.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
              if (referenceCode.isNotEmpty) ...[
                const SizedBox(height: 24),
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
                        Text(
                          isAr ? 'الرمز المرجعي للدفع' : 'Payment Reference Code',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          referenceCode,
                          style: context.typography.h2.copyWith(
                            color: context.colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: referenceCode),
                            );
                            if (context.mounted) {
                              CustomSnackBar.show(
                                context,
                                isAr ? 'تم نسخ الرمز المرجعي' : 'Reference code copied',
                              );
                            }
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: Text(isAr ? 'نسخ الرمز' : 'Copy Code'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              CustomButton(
                text: Text(context.l10n.continue_shopping_text),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

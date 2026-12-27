import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';

void showLoginDialog(BuildContext context) {
  final router = GoRouter.of(context);
  unawaited(
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          dialogContext.l10n.login_alert_title,
          style: dialogContext.typography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: dialogContext.colors.primary,
          ),
        ),
        content: Text(
          dialogContext.l10n.login_alert_message,
          style: dialogContext.typography.body,
        ),
        actions: [
          AppButton(
            text: dialogContext.l10n.cancel_text,
            variant: AppButtonVariant.ghost,
            isFullWidth: false,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          AppButton(
            text: dialogContext.l10n.login_button,
            isFullWidth: false,
            onPressed: () {
              Navigator.pop(dialogContext);
              unawaited(router.push(AppRoutes.auth));
            },
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: dialogContext.radius.mdBorder,
        ),
      ),
    ),
  );
}

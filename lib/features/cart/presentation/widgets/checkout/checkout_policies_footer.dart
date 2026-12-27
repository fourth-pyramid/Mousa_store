import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';

class CheckoutPoliciesFooter extends StatelessWidget {
  const CheckoutPoliciesFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final links = <(String slug, String label)>[
      ('privacy-policy', context.l10n.privacy_policy_text),
      ('return-policy', context.l10n.return_policy_text),
      ('terms-and-conditions', context.l10n.terms_and_conditions_text),
      ('shipping-policy', context.l10n.shipping_policy_text),
      ('consumer-protection', context.l10n.consumer_protection_text),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: links
          .map(
            (entry) => InkWell(
              onTap: () {
                unawaited(
                  context.push(
                    AppRoutes.policyPath(entry.$1),
                    extra: PolicyArgs(
                      slug: entry.$1,
                      fallbackTitle: entry.$2,
                    ),
                  ),
                );
              },
              child: Text(
                entry.$2,
                style: context.typography.caption.copyWith(
                  color: context.colors.textSecondary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

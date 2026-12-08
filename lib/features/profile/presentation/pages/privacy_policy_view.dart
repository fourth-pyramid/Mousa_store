import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/policies/presentation/pages/policy_page_view.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) => PolicyPageView(
    slug: 'privacy-policy',
    fallbackTitle: context.l10n.privacy_policy_text,
  );
}

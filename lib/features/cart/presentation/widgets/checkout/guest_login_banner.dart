import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';

class GuestLoginBanner extends StatelessWidget {
  const GuestLoginBanner({required this.onLoginTap, super.key});

  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.06),
        borderRadius: context.radius.mdBorder,
        border: Border.all(
          color: context.colors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.person_outline_rounded,
              color: context.colors.primary,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isAr
                    ? 'لديك حساب بالفعل؟ سجّل الدخول لاستخدام عناوينك المحفوظة.'
                    : 'Already have an account? Sign in to use saved addresses.',
                style: context.typography.bodySmall.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: onLoginTap,
              child: Text(
                context.l10n.auth_login,
                style: context.typography.bodySmall.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

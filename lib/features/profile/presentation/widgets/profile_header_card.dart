import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/auth/data/models/user.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    required this.isLoggedIn,
    required this.onEditTap,
    required this.onLoginTap,
    required this.onSignUpTap,
    this.user,
    super.key,
  });

  final bool isLoggedIn;
  final User? user;
  final VoidCallback onEditTap;
  final VoidCallback onLoginTap;
  final VoidCallback onSignUpTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: context.radius.mdBorder,
        border: Border.all(color: context.colors.border),
        boxShadow: isDark ? context.shadows.cardDark : context.shadows.subtle,
      ),
      child: isLoggedIn
          ? _LoggedInProfileContent(user: user, onEditTap: onEditTap)
          : _GuestProfileContent(
              onLoginTap: onLoginTap,
              onSignUpTap: onSignUpTap,
            ),
    );
  }
}

class _LoggedInProfileContent extends StatelessWidget {
  const _LoggedInProfileContent({
    required this.user,
    required this.onEditTap,
  });

  final User? user;
  final VoidCallback onEditTap;

  String _initials(User? u) {
    if (u == null) return '';
    final first = u.firstName.trim();
    final last = u.lastName.trim();
    final buf = StringBuffer();
    if (first.isNotEmpty) buf.write(first.characters.first);
    if (last.isNotEmpty) buf.write(last.characters.first);
    return buf.toString().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final fullName = user == null
        ? context.l10n.welcome_text
        : '${user!.firstName} ${user!.lastName}'.trim();
    final displayName = fullName.isEmpty ? context.l10n.welcome_text : fullName;
    final secondary = user == null
        ? ''
        : (user!.email.trim().isNotEmpty
              ? user!.email.trim()
              : user!.phone.trim());
    final initials = _initials(user);

    return Material(
      color: Colors.transparent,
      borderRadius: context.radius.mdBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEditTap,
        child: Padding(
          padding: EdgeInsets.all(context.spacing.md),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colors.primary,
                  ),
                  child: Center(
                    child: initials.isEmpty
                        ? ExcludeSemantics(
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 28,
                              color: context.colors.onPrimary,
                            ),
                          )
                        : Text(
                            initials,
                            style: context.typography.titleLarge.copyWith(
                              color: context.colors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(width: context.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.typography.titleLarge.copyWith(
                              color: context.colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (user?.isVerified ?? false) ...[
                          SizedBox(width: context.spacing.xxs + 2),
                          ExcludeSemantics(
                            child: Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: context.colors.success,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (secondary.isNotEmpty) ...[
                      SizedBox(height: context.spacing.xxs),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          secondary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: context.l10n.edit_profile_text,
                constraints: BoxConstraints(
                  minWidth: context.sizes.minTouchTarget,
                  minHeight: context.sizes.minTouchTarget,
                ),
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: context.colors.textSecondary,
                ),
                onPressed: onEditTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestProfileContent extends StatelessWidget {
  const _GuestProfileContent({
    required this.onLoginTap,
    required this.onSignUpTap,
  });

  final VoidCallback onLoginTap;
  final VoidCallback onSignUpTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.all(context.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 52,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colors.surfaceStrong,
                  ),
                  child: Center(
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 26,
                        color: context.colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.guest_profile_title_text,
                      style: context.typography.titleMedium.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: context.spacing.xxs),
                    Text(
                      l10n.guest_profile_subtitle_text,
                      style: context.typography.bodySmall.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: context.spacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: l10n.auth_login,
                  variant: AppButtonVariant.accent,
                  onPressed: onLoginTap,
                ),
              ),
              SizedBox(width: context.spacing.sm),
              Expanded(
                child: AppButton(
                  text: l10n.create_account_text,
                  variant: AppButtonVariant.outline,
                  onPressed: onSignUpTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

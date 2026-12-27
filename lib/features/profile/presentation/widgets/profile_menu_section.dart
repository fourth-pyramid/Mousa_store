import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';

class ProfileMenuItem {
  const ProfileMenuItem({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.trailingText,
    this.iconColor,
    this.titleColor,
    this.itemKey,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final String? subtitle;
  final String? trailingText;
  final Color? iconColor;
  final Color? titleColor;
  final Key? itemKey;
}

class ProfileMenuSection extends StatelessWidget {
  const ProfileMenuSection({
    required this.title,
    required this.items,
    super.key,
  });

  final String title;
  final List<ProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: context.spacing.xxs,
            bottom: context.spacing.xs + 2,
          ),
          child: Text(
            title,
            style: context.typography.labelMedium.copyWith(
              color: context.colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: context.radius.mdBorder,
            border: Border.all(color: context.colors.border),
            boxShadow: isDark
                ? context.shadows.cardDark
                : context.shadows.subtle,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: context.radius.mdBorder,
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _ProfileMenuRow(item: items[i]),
                  if (i < items.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 64,
                      color: context.colors.divider,
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({required this.item});

  final ProfileMenuItem item;

  @override
  Widget build(BuildContext context) {
    final iconColor = item.iconColor ?? context.colors.textPrimary;
    final titleColor = item.titleColor ?? context.colors.textPrimary;

    return Semantics(
      button: true,
      label: item.trailingText != null
          ? '${item.title}, ${item.trailingText}'
          : item.title,
      child: InkWell(
        key: item.itemKey,
        onTap: item.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.spacing.md,
              vertical: context.spacing.sm,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surfaceStrong,
                      borderRadius: context.radius.xsBorder,
                    ),
                    child: Center(
                      child: ExcludeSemantics(
                        child: Icon(item.icon, size: 19, color: iconColor),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: context.spacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.body.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.subtitle != null &&
                          item.subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.caption.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (item.trailingText != null &&
                    item.trailingText!.isNotEmpty) ...[
                  SizedBox(width: context.spacing.xs),
                  Text(
                    item.trailingText!,
                    style: context.typography.labelMedium.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
                SizedBox(width: context.spacing.xxs),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileLogoutCard extends StatelessWidget {
  const ProfileLogoutCard({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final errorColor = context.colors.error;

    return Semantics(
      button: true,
      label: context.l10n.logout_text,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: errorColor.withValues(alpha: isDark ? 0.14 : 0.06),
          borderRadius: context.radius.mdBorder,
          border: Border.all(color: errorColor.withValues(alpha: 0.3)),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: context.radius.mdBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.spacing.md,
                  vertical: context.spacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.logout_rounded,
                        size: 20,
                        color: errorColor,
                      ),
                    ),
                    SizedBox(width: context.spacing.xs),
                    Text(
                      context.l10n.logout_text,
                      style: context.typography.body.copyWith(
                        color: errorColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

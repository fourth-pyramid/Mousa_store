import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';

class ProfileQuickActions extends StatelessWidget {
  const ProfileQuickActions({
    required this.onOrdersTap,
    required this.onFavoritesTap,
    required this.onAddressesTap,
    super.key,
  });

  final VoidCallback onOrdersTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onAddressesTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            key: const Key('profile_quick_orders'),
            icon: Icons.receipt_long_outlined,
            label: l10n.orders_text,
            onTap: onOrdersTap,
          ),
        ),
        SizedBox(width: context.spacing.sm),
        Expanded(
          child: _QuickActionCard(
            key: const Key('profile_quick_favorites'),
            icon: Icons.favorite_border_rounded,
            label: l10n.favorites_tab,
            onTap: onFavoritesTap,
          ),
        ),
        SizedBox(width: context.spacing.sm),
        Expanded(
          child: _QuickActionCard(
            key: const Key('profile_quick_addresses'),
            icon: Icons.location_on_outlined,
            label: l10n.addresses_text,
            onTap: onAddressesTap,
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: context.radius.mdBorder,
          border: Border.all(color: context.colors.border),
          boxShadow: isDark ? context.shadows.cardDark : context.shadows.subtle,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: context.radius.mdBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.spacing.xs,
                vertical: context.spacing.sm + 2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colors.surfaceStrong,
                      ),
                      child: Center(
                        child: ExcludeSemantics(
                          child: Icon(
                            icon,
                            size: 18,
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: context.spacing.xs),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.typography.labelMedium.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

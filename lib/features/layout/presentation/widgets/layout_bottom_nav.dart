import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/layout/presentation/widgets/layout_tab.dart';

/// Floating pill bottom navigation bar for phone layouts.
class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({
    required this.currentTab,
    required this.onTabSelected,
    super.key,
  });

  final LayoutTab currentTab;
  final ValueChanged<LayoutTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.spacing.md,
          0,
          context.spacing.md,
          context.spacing.sm,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: context.sizes.navBarHeight,
              maxWidth: AppBreakpoints.maxSheetWidth,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark
                    ? context.colors.surface
                    : context.colors.background,
                borderRadius: context.radius.lgBorder,
                boxShadow: isDark
                    ? context.shadows.cardDark
                    : context.shadows.subtle,
                border: Border.all(
                  color: context.colors.border.withValues(
                    alpha: isDark ? 0.65 : 0.5,
                  ),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: context.radius.lgBorder,
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: LayoutTab.values
                        .map(
                          (tab) => _NavItem(
                            tab: tab,
                            isSelected: currentTab == tab,
                            onTap: () => onTabSelected(tab),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final LayoutTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = tab.label(context);
    final activeColor = context.colors.accent;
    final inactiveColor = context.colors.textSecondary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : context.durations.fast;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: context.radius.mdBorder,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: context.sizes.minTouchTarget,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                RepaintBoundary(
                  child: AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: (child, animation) => reduceMotion
                        ? child
                        : ScaleTransition(
                            scale: animation,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          ),
                    child: Icon(
                      isSelected ? tab.activeIcon : tab.icon,
                      key: ValueKey(isSelected),
                      color: isSelected ? activeColor : inactiveColor,
                      size: context.sizes.navIconSize,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: duration,
                  style: context.typography.caption.copyWith(
                    color: isSelected ? activeColor : inactiveColor,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12,
                    height: 1.15,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: duration,
                  width: isSelected ? 18 : 0,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: context.radius.pillBorder,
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

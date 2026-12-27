import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';

enum LayoutTab {
  home,
  favorites,
  orders,
  profile;

  static LayoutTab fromIndex(int index) => LayoutTab.values[index];

  IconData get icon => switch (this) {
    LayoutTab.home => Icons.home_outlined,
    LayoutTab.favorites => Icons.favorite_border_rounded,
    LayoutTab.orders => Icons.receipt_long_outlined,
    LayoutTab.profile => Icons.person_outline_rounded,
  };

  IconData get activeIcon => switch (this) {
    LayoutTab.home => Icons.home_rounded,
    LayoutTab.favorites => Icons.favorite_rounded,
    LayoutTab.orders => Icons.receipt_long_rounded,
    LayoutTab.profile => Icons.person_rounded,
  };

  String label(BuildContext context) => switch (this) {
    LayoutTab.home => context.l10n.home_tab,
    LayoutTab.favorites => context.l10n.favorites_tab,
    LayoutTab.orders => context.l10n.orders_text,
    LayoutTab.profile => context.l10n.profile_tab,
  };
}

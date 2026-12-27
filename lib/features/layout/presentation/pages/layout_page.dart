import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/layout/presentation/widgets/layout_bottom_nav.dart';
import 'package:mousa_store/features/layout/presentation/widgets/layout_tab.dart';
import 'package:mousa_store/features/notification/data/datasources/push_notification_service.dart';

export 'package:mousa_store/features/layout/presentation/widgets/layout_tab.dart';

typedef LayoutView = LayoutPage;

class LayoutPage extends StatefulWidget {
  const LayoutPage({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends State<LayoutPage> {
  DateTime? _lastBackPressTime;
  Timer? _permissionTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (getIt.isRegistered<CartBloc>()) {
        getIt<CartBloc>().add(const CartFetchRequested(silent: true));
      }
      _permissionTimer = Timer(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        unawaited(
          PushNotificationService.waitForInitialization().then(
            (_) => PushNotificationService.requestPermissionsIfNeeded(),
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _permissionTimer?.cancel();
    _permissionTimer = null;
    super.dispose();
  }

  void _onSelectTab(LayoutTab tab) {
    widget.navigationShell.goBranch(
      tab.index,
      initialLocation: tab.index == widget.navigationShell.currentIndex,
    );
  }

  void _showExitToast(String message) {
    CustomSnackBar.show(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = LayoutTab.fromIndex(widget.navigationShell.currentIndex);

    final content = PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (currentTab != LayoutTab.home) {
          _onSelectTab(LayoutTab.home);
          return;
        }

        final now = DateTime.now();
        if (_lastBackPressTime == null ||
            now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
          _lastBackPressTime = now;
          _showExitToast(context.l10n.press_again_to_exit_text);
          return;
        }

        unawaited(SystemNavigator.pop());
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final useRail =
                constraints.maxWidth >= AppBreakpoints.phoneMaxWidth;
            if (useRail) {
              final extendedRail =
                  constraints.maxWidth >= AppBreakpoints.tabletMaxWidth;
              return Row(
                children: [
                  SafeArea(
                    child: NavigationRail(
                      extended: extendedRail,
                      backgroundColor: context.colors.surface,
                      selectedIndex: currentTab.index,
                      onDestinationSelected: (index) {
                        _onSelectTab(LayoutTab.fromIndex(index));
                      },
                      selectedIconTheme: IconThemeData(
                        color: context.colors.accent,
                      ),
                      unselectedIconTheme: IconThemeData(
                        color: context.colors.textSecondary,
                      ),
                      selectedLabelTextStyle: context.typography.caption
                          .copyWith(
                            color: context.colors.accent,
                            fontWeight: FontWeight.w700,
                          ),
                      unselectedLabelTextStyle: context.typography.caption
                          .copyWith(color: context.colors.textSecondary),
                      labelType: extendedRail
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      destinations: LayoutTab.values
                          .map(
                            (tab) => NavigationRailDestination(
                              icon: Icon(tab.icon),
                              selectedIcon: Icon(tab.activeIcon),
                              label: Text(tab.label(context)),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: context.colors.border,
                  ),
                  Expanded(child: widget.navigationShell),
                ],
              );
            }

            return Stack(
              children: [
                widget.navigationShell,
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: FloatingBottomNav(
                    currentTab: currentTab,
                    onTabSelected: _onSelectTab,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

    if (getIt.isRegistered<CartBloc>()) {
      return BlocProvider.value(value: getIt<CartBloc>(), child: content);
    }
    return content;
  }
}

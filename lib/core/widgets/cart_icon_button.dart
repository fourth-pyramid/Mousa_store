import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';

/// AppBar shopping bag button displaying a live item-count badge from [CartBloc].
class CartIconButton extends StatelessWidget {
  const CartIconButton({this.onTap, super.key});

  final VoidCallback? onTap;

  void _defaultOpenCart(BuildContext context) {
    if (!getIt.isRegistered<CartBloc>()) return;
    unawaited(context.push(AppRoutes.cartPage));
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<CartBloc>()) {
      return IconButton(
        icon: Icon(
          Icons.shopping_bag_outlined,
          color: context.colors.textPrimary,
        ),
        onPressed: onTap,
      );
    }

    return BlocSelector<CartBloc, CartState, int>(
      bloc: getIt<CartBloc>(),
      selector: (state) => state.cartCount,
      builder: (context, count) => IconButton(
        onPressed: onTap ?? () => _defaultOpenCart(context),
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              count > 0
                  ? Icons.shopping_bag_rounded
                  : Icons.shopping_bag_outlined,
              color: count > 0
                  ? context.colors.accent
                  : context.colors.textPrimary,
            ),
            if (count > 0)
              PositionedDirectional(
                top: -5,
                end: -7,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.colors.surface,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

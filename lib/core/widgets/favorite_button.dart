import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/utils/show_login_dialog.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    required this.productId,
    required this.product,
    this.size,
    this.activeColor,
    this.inactiveColor,
    this.backgroundColor,
    super.key,
  });

  final int productId;
  final Product product;
  final double? size;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? backgroundColor;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _isPulsing = false;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<FavoriteBloc, FavoriteState, bool>(
        bloc: getIt<FavoriteBloc>(),
        selector: (state) => state.isFavorite(widget.productId),
        builder: (context, isFavorite) {
          final heartColor = isFavorite
              ? (widget.activeColor ?? context.colors.accent)
              : (widget.inactiveColor ?? context.colors.textSecondary);

          final buttonSize = widget.size ?? 32;
          final iconSize = (buttonSize * 0.54).clamp(14.0, 22.0);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (getIt<AuthService>().isLoggedIn) {
                setState(() => _isPulsing = true);
                getIt<FavoriteBloc>().add(
                  FavoriteToggled(
                    productId: widget.productId,
                    product: widget.product,
                  ),
                );

                CustomSnackBar.show(
                  context,
                  !isFavorite
                      ? context.l10n.product_added_to_favorites_text
                      : context.l10n.product_removed_from_favorites_text,
                );
              } else {
                showLoginDialog(context);
              }
            },
            child: AnimatedScale(
              scale: _isPulsing ? 1.25 : 1.0,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              onEnd: () {
                if (_isPulsing && mounted) {
                  setState(() => _isPulsing = false);
                }
              },
              child: Container(
                width: buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  color:
                      widget.backgroundColor ??
                      Colors.white.withValues(alpha: 0.94),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.06),
                    width: 0.8,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: iconSize,
                  color: heartColor,
                ),
              ),
            ),
          );
        },
      );
}

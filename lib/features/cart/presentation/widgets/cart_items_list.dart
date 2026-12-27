import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/cart/presentation/widgets/cart_item.dart';

class CartItemsList extends StatelessWidget {
  const CartItemsList({required this.items, super.key});
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        sliver: SliverList.separated(
          separatorBuilder: (context, index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Divider(
              height: 1,
              thickness: 1,
              color: context.colors.divider,
            ),
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Dismissible(
              key: Key(item.id.toString()),
              direction: DismissDirection.endToStart,
              background: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
                child: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsetsDirectional.only(end: 15),
                  decoration: BoxDecoration(
                    color: context.colors.error,
                    borderRadius: context.radius.mdBorder,
                  ),
                  child: Icon(
                    Icons.delete,
                    color: context.colors.onError,
                    size: 32,
                  ),
                ),
              ),
              confirmDismiss: (direction) async =>
                  await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(context.l10n.delete_confirmation_title),
                      content: Text(
                        '${context.l10n.delete_confirmation_message_text} (${item.name}) ${context.l10n.from_cart_text}؟',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      actions: [
                        AppButton(
                          text: context.l10n.close_text,
                          variant: AppButtonVariant.ghost,
                          isFullWidth: false,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                        AppButton(
                          text: context.l10n.delete_text,
                          isFullWidth: false,
                          backgroundColor: context.colors.error,
                          textColor: context.colors.onError,
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                      ],
                    ),
                  ) ??
                  false,
              onDismissed: (direction) {
                unawaited(
                  context.read<CartBloc>().removeItem(
                    cartItemId: item.propertyId ?? item.id,
                  ),
                );
                CustomSnackBar.show(
                  context,
                  '${context.l10n.removed_text} ${item.name} ${context.l10n.from_cart_text}',
                );
              },
              child: CartItemWidget(
                name: item.name,
                specs: item.desc,
                image: item.imagePath,
                price: double.tryParse(item.price) ?? 0.0,
                quantity: item.quantity,
                cartItemId: item.propertyId ?? item.id,
                stock: item.stock ?? 999999,
                offers: item.offers,
                attributes: item.itemAttributes,
              ),
            );
          },
        ),
      ),
    ],
  );
}

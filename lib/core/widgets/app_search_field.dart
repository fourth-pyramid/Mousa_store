import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.hint,
    this.readOnly = false,
    this.autofocus = false,
    this.onClear,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final String? hint;
  final bool readOnly;
  final bool autofocus;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final effectiveHint = hint ?? context.l10n.search_text;

    Widget? buildSuffix() {
      final ctrl = controller;
      if (ctrl == null) return null;
      return ValueListenableBuilder<TextEditingValue>(
        valueListenable: ctrl,
        builder: (context, value, _) {
          if (value.text.isEmpty) return const SizedBox.shrink();
          return IconButton(
            tooltip: context.l10n.clear_all_text,
            constraints: BoxConstraints(
              minWidth: context.sizes.minTouchTarget,
              minHeight: context.sizes.minTouchTarget,
            ),
            onPressed: () {
              ctrl.clear();
              onClear?.call();
            },
            icon: Icon(
              Icons.cancel_rounded,
              color: context.colors.textMuted,
              size: context.sizes.iconMd,
            ),
          );
        },
      );
    }

    return Container(
      height: context.sizes.searchBarHeight,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: context.radius.searchBorder,
        boxShadow: isDark ? context.shadows.cardDark : context.shadows.subtle,
        border: Border.all(color: context.colors.border),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onTap: onTap,
        readOnly: readOnly,
        autofocus: autofocus,
        textInputAction: TextInputAction.search,
        style: context.typography.body.copyWith(
          color: context.colors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: effectiveHint,
          hintStyle: context.typography.body.copyWith(
            color: context.colors.textMuted,
          ),
          filled: false,
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 8),
            child: ExcludeSemantics(
              child: Icon(
                Icons.search_rounded,
                color: context.colors.textSecondary,
                size: context.sizes.iconLg,
              ),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 42,
            minHeight: 42,
          ),
          suffixIcon: buildSuffix(),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 48,
            minHeight: 48,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}

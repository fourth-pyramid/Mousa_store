import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';

class FilterBottomActions extends StatelessWidget {
  const FilterBottomActions({
    required this.activeFilterCount,
    required this.onApply,
    required this.onReset,
    super.key,
  });

  final int activeFilterCount;
  final VoidCallback onApply;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border(top: BorderSide(color: context.colors.border)),
      boxShadow: [
        BoxShadow(
          color: context.colors.textPrimary.withValues(alpha: 0.04),
          offset: const Offset(0, -4),
          blurRadius: 12,
        ),
      ],
    ),
    padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          // Reset action button
          AppButton(
            text: context.l10n.clear_all_text,
            variant: AppButtonVariant.ghost,
            isFullWidth: false,
            height: 48,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            onPressed: activeFilterCount > 0 ? onReset : null,
          ),
          const SizedBox(width: 12),

          // Apply button
          Expanded(
            child: AppButton(
              height: 48,
              text: activeFilterCount > 0
                  ? '${context.l10n.apply_text} ($activeFilterCount)'
                  : context.l10n.apply_text,
              onPressed: onApply,
            ),
          ),
        ],
      ),
    ),
  );
}

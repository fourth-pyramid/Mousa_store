import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_bottom_sheet.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/category_items/domain/entities/product_filter.dart';
import 'package:mousa_store/features/category_items/presentation/bloc/category_items_bloc.dart';

class SortWidget extends StatelessWidget {
  const SortWidget({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<CategoryItemsBloc, CategoryItemsState>(
    builder: (context, state) {
      final isNotDefaultSort = state.activeSort != ProductSort.nameAZ;

      return Expanded(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                final bloc = context.read<CategoryItemsBloc>();
                unawaited(
                  AppBottomSheet.show<void>(
                    context: context,
                    child: Builder(
                      builder: (context) {
                        final activeSort = bloc.state.activeSort;
                        final selectedOptionNotifier = ValueNotifier<int>(
                          activeSort?.index ?? 1,
                        );
                        final options = <String>[
                          context.l10n.most_popular_text,
                          context.l10n.a_to_z_text,
                          context.l10n.z_to_a_text,
                          context.l10n.low_to_high_text,
                          context.l10n.high_to_low_text,
                          context.l10n.latest_text,
                          context.l10n.featured_discounts_text,
                        ];

                        return ValueListenableBuilder<int>(
                          valueListenable: selectedOptionNotifier,
                          builder: (context, selectedOption, _) => Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  context.l10n.sort_by_text,
                                  style: context.typography.titleLarge,
                                ),
                              ),
                              RadioGroup<int>(
                                groupValue: selectedOption,
                                onChanged: (value) =>
                                    selectedOptionNotifier.value = value!,
                                child: Column(
                                  children: List.generate(
                                    options.length,
                                    (index) => RadioListTile<int>(
                                      value: index,
                                      title: Text(
                                        options[index],
                                        style: context.typography.body,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                child: CustomButton(
                                  text: Text(context.l10n.apply_text),
                                  onPressed: () {
                                    final sort =
                                        ProductSort.values[selectedOption];
                                    bloc.applySort(sort);
                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppImage.asset(
                      'assets/icons/sort_vertical.png',
                      width: 20,
                      height: 20,
                      color: context.colors.textPrimary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      context.l10n.sort_by_text,
                      style: context.typography.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            if (isNotDefaultSort)
              PositionedDirectional(
                top: -4,
                end: 0,
                child: IconButton(
                  onPressed: () => context.read<CategoryItemsBloc>().applySort(
                    ProductSort.nameAZ,
                  ),
                  icon: Icon(
                    Icons.close,
                    color: context.colors.error,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
          ],
        ),
      );
    },
  );
}

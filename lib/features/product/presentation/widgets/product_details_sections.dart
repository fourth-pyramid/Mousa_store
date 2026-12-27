import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';
import 'package:mousa_store/features/product/presentation/bloc/product_details_bloc.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_accordion.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_attribute_section.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_reviews_section.dart';

class ProductDescriptionSection extends StatelessWidget {
  const ProductDescriptionSection({required this.product, super.key});

  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    if (product.desc.isEmpty) {
      return const SizedBox.shrink();
    }

    return ProductAccordion(
      title: context.l10n.product_description_text,
      icon: Icons.description_outlined,
      child: Text(
        product.desc,
        style: context.typography.body.copyWith(
          color: context.colors.textSecondary,
          height: 1.6,
        ),
      ),
    );
  }
}

class ProductAttributesSection extends StatelessWidget {
  const ProductAttributesSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        buildWhen: (previous, current) =>
            previous.product != current.product ||
            previous.selectedAttributes != current.selectedAttributes,
        builder: (context, detailsState) {
          final product = detailsState.product;
          if (product.properties?.values.isEmpty ?? true) {
            return const SizedBox.shrink();
          }

          final entries = product.properties!.values.entries.toList()
            ..sort((a, b) {
              final aKey = a.key.trim().toLowerCase();
              final bKey = b.key.trim().toLowerCase();
              final isAColor = aKey == 'color' || aKey == 'اللون';
              final isBColor = bKey == 'color' || bKey == 'اللون';

              if (isAColor && !isBColor) return -1;
              if (!isAColor && isBColor) return 1;
              return 0;
            });

          return ProductAccordion(
            title: context.l10n.product_properties_text,
            icon: Icons.tune_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: entries.map((entry) {
                final attributeKey = entry.key;
                final values = entry.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        attributeKey,
                        style: context.typography.body.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ProductAttributeSection(
                      values: values,
                      availableValues: detailsState.getAvailableValues(
                        attributeKey,
                      ),
                      selectedValue:
                          detailsState.selectedAttributes[attributeKey],
                      onValueSelected: (value) =>
                          context.read<ProductDetailsBloc>().add(
                            ProductDetailsEvent.attributeChanged(
                              key: attributeKey,
                              value: value,
                            ),
                          ),
                    ),
                    const SizedBox(height: 8),
                  ],
                );
              }).toList(),
            ),
          );
        },
      );
}

class ProductDetailsErrorPlaceholder extends StatelessWidget {
  const ProductDetailsErrorPlaceholder({required this.errorMessage, super.key});

  final String? errorMessage;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, size: 80, color: context.colors.error),
        const SizedBox(height: 16),
        Text(context.l10n.error_occurred_text, style: context.typography.h2),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            errorMessage ?? context.l10n.product_load_failed_text,
            style: context.typography.body,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          label: Text(context.l10n.back_text),
        ),
      ],
    ),
  );
}

class ProductReviewsHeader extends StatelessWidget {
  const ProductReviewsHeader({required this.product, super.key});

  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    if (product.reviews == null || product.reviews!.isEmpty) {
      return const SizedBox.shrink();
    }

    final reviewsTitle = context.l10n.product_reviews_text;
    final viewAllText = context.l10n.view_all_text;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.star_outline_rounded,
                size: 20,
                color: context.colors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                reviewsTitle,
                style: context.typography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          InkWell(
            onTap: () async {
              Focus.maybeOf(context)?.requestFocus();
              FocusManager.instance.primaryFocus?.unfocus();
              await showModalBottomSheet<void>(
                context: context,
                useRootNavigator: true,
                isScrollControlled: true,
                backgroundColor: context.colors.background,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) => AllReviewsSheet(product: product),
              );
              if (context.mounted) {
                Focus.maybeOf(context)?.requestFocus();
                FocusManager.instance.primaryFocus?.unfocus();
              }
            },
            child: Text(
              viewAllText,
              style: context.typography.body.copyWith(
                color: context.colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductReviewsBlock extends StatelessWidget {
  const ProductReviewsBlock({required this.product, super.key});

  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    if (product.reviews == null || product.reviews!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ProductReviewsSection(product: product),
    );
  }
}

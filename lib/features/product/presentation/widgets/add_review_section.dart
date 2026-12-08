import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/show_login_dialog.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/features/product/presentation/bloc/review_bloc.dart';

class AddReviewSection extends StatefulWidget {
  const AddReviewSection({required this.productId, super.key});

  final int productId;

  @override
  State<AddReviewSection> createState() => _AddReviewSectionState();
}

class _AddReviewSectionState extends State<AddReviewSection> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode(skipTraversal: true);
  final ValueNotifier<double> _rateNotifier = ValueNotifier<double>(0);

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    _rateNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.add_your_review_text,
          style: context.typography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),

        ValueListenableBuilder<double>(
          valueListenable: _rateNotifier,
          builder: (context, rate, _) => _StarsInput(
            initialRate: rate,
            onRateChanged: (newRate) {
              _rateNotifier.value = newRate;
            },
          ),
        ),
        const SizedBox(height: 8),

        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: CustomFormField(
                controller: _commentController,
                focusNode: _commentFocusNode,
                hint: context.l10n.write_comment_hint_text,
                minLines: 2,
                maxLines: 4,
              ),
            ),
            const SizedBox(width: 8),

            ListenableBuilder(
              listenable: Listenable.merge([_rateNotifier, _commentController]),
              builder: (context, _) {
                final hasRating = _rateNotifier.value > 0;
                final hasComment = _commentController.text.trim().isNotEmpty;
                final canSubmit = hasRating && hasComment;

                return BlocBuilder<ReviewBloc, ReviewState>(
                  builder: (context, state) {
                    final isLoading = state.status == ReviewStatus.loading;
                    return AppButton(
                      width: 52,
                      height: 52,
                      isFullWidth: false,
                      variant: AppButtonVariant.accent,
                      onPressed: (isLoading || !canSubmit)
                          ? null
                          : () {
                              if (getIt<AuthService>().isLoggedIn) {
                                context.read<ReviewBloc>().add(
                                  ReviewSubmitted(
                                    productId: widget.productId,
                                    rate: _rateNotifier.value,
                                    comment: _commentController.text.trim(),
                                  ),
                                );
                                _commentController.clear();
                                _commentFocusNode.unfocus();
                                _rateNotifier.value = 0;
                              } else {
                                showLoginDialog(context);
                              }
                            },
                      isLoading: isLoading,
                      text: '',
                      icon: const Icon(Icons.send),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ],
    ),
  );
}

class _StarsInput extends StatelessWidget {
  const _StarsInput({required this.initialRate, required this.onRateChanged});

  final double initialRate;
  final void Function(double) onRateChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(5, (index) {
      final filled = index < initialRate;
      return IconButton(
        onPressed: () => onRateChanged(index + 1.0),
        icon: Icon(
          filled ? Icons.star : Icons.star_border,
          color: context.colors.secondary,
        ),
      );
    }),
  );
}

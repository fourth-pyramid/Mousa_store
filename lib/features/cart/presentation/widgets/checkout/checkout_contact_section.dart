import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_form_state.dart';

class CheckoutContactSection extends StatelessWidget {
  const CheckoutContactSection({
    required this.fullNameController,
    required this.phoneController,
    required this.emailController,
    required this.formStateNotifier,
    required this.validateName,
    required this.validatePhone,
    super.key,
  });

  final TextEditingController fullNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final ValueNotifier<CheckoutFormState> formStateNotifier;
  final String? Function(String?) validateName;
  final String? Function(String?) validatePhone;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.person_outline,
              size: 20,
              color: context.colors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              context.l10n.enter_full_name_text,
              style: context.typography.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomFormField(
          controller: fullNameController,
          hint: context.l10n.enter_full_name_text,
          prefixIcon: Icon(
            Icons.person_outline,
            size: 20,
            color: context.colors.textSecondary,
          ),
          validator: validateName,
        ),
        const SizedBox(height: 12),
        CustomFormField(
          controller: phoneController,
          hint: context.l10n.phone_number_text,
          textDirection: TextDirection.ltr,
          prefixIcon: Icon(
            Icons.phone_outlined,
            size: 20,
            color: context.colors.textSecondary,
          ),
          validator: validatePhone,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 12),
        CustomFormField(
          controller: emailController,
          hint: context.l10n.email_optional_text,
          textDirection: TextDirection.ltr,
          prefixIcon: Icon(
            Icons.email_outlined,
            size: 20,
            color: context.colors.textSecondary,
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (val) {
            final trimmed = val?.trim() ?? '';
            if (trimmed.isEmpty) return null;
            if (!trimmed.contains('@') || !trimmed.contains('.')) {
              return context.l10n.email_validation_error;
            }
            return null;
          },
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder<CheckoutFormState>(
          valueListenable: formStateNotifier,
          builder: (context, formState, _) => CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: formState.marketingOptIn,
            onChanged: (val) {
              formStateNotifier.value = formState.copyWith(
                marketingOptIn: val ?? false,
              );
            },
            title: Text(
              isAr
                  ? 'اشترك في العروض والتحديثات عبر البريد'
                  : 'Receive offers and updates via email',
              style: context.typography.bodySmall,
            ),
          ),
        ),
      ],
    );
  }
}
